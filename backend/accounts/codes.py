import secrets
from datetime import timedelta
from django.contrib.auth.hashers import make_password, check_password
from django.core.mail import send_mail
from django.db import transaction
from django.utils import timezone
from rest_framework.exceptions import ValidationError, Throttled
from .models import EmailCode


def issue_code(user, purpose):
    old = EmailCode.objects.filter(user=user, purpose=purpose).first()
    if old and old.created_at > timezone.now() - timedelta(seconds=60):
        raise Throttled(detail="Wait one minute before requesting another code.")
    code = f"{secrets.randbelow(1000000):06d}"
    EmailCode.objects.update_or_create(
        user=user,
        purpose=purpose,
        defaults={
            "code_hash": make_password(code),
            "expires_at": timezone.now() + timedelta(minutes=10),
            "attempts": 0,
            "created_at": timezone.now(),
        },
    )
    send_mail(
        "Your Sutro code",
        f"Your code is {code}. It expires in 10 minutes. Do not share it.",
        None,
        [user.email],
    )


def consume_code(user, purpose, code):
    error = None
    with transaction.atomic():
        record = (
            EmailCode.objects.select_for_update()
            .filter(user=user, purpose=purpose)
            .first()
        )
        if not record or record.expires_at <= timezone.now() or record.attempts >= 5:
            error = "Code expired or unavailable. Request another code."
        elif not check_password(str(code), record.code_hash):
            record.attempts += 1
            record.save(update_fields=["attempts"])
            error = "Incorrect code."
        else:
            record.delete()
    if error:
        raise ValidationError({"code": error})
