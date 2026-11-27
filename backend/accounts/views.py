from django.contrib.auth import authenticate, get_user_model, password_validation
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.permissions import AllowAny
from rest_framework.throttling import ScopedRateThrottle
from rest_framework.exceptions import AuthenticationFailed, ValidationError
from rest_framework_simplejwt.tokens import RefreshToken
from .serializers import RegisterSerializer, ProfileSerializer
from .codes import issue_code, consume_code

User = get_user_model()


def tokens(user):
    refresh = RefreshToken.for_user(user)
    return {
        "access": str(refresh.access_token),
        "refresh": str(refresh),
        "user": ProfileSerializer(user).data,
    }


def email_user(data):
    return User.objects.filter(email=str(data.get("email", "")).strip().lower()).first()


class PublicAuth(APIView):
    permission_classes = [AllowAny]
    authentication_classes = []
    throttle_classes = [ScopedRateThrottle]
    throttle_scope = "auth"


class RegisterView(PublicAuth):
    def post(self, request):
        s = RegisterSerializer(data=request.data)
        s.is_valid(raise_exception=True)
        user = User.objects.create_user(**s.validated_data)
        issue_code(user, "verify")
        return Response(
            {
                "message": "Check your email for a verification code.",
                "email": user.email,
            },
            status=201,
        )


class LoginView(PublicAuth):
    def post(self, request):
        user = authenticate(
            email=str(request.data.get("email", "")).lower().strip(),
            password=request.data.get("password", ""),
        )
        if not user:
            raise AuthenticationFailed("Email or password is incorrect.")
        if not user.email_verified:
            return Response(
                {
                    "message": "Verify your email first.",
                    "code": "verification_required",
                },
                status=403,
            )
        return Response(tokens(user))


class VerifyView(PublicAuth):
    def post(self, request):
        user = email_user(request.data)
        if not user:
            raise ValidationError("Code expired or unavailable.")
        consume_code(user, "verify", request.data.get("code", ""))
        user.email_verified = True
        user.save(update_fields=["email_verified"])
        return Response(tokens(user))


class RequestCodeView(PublicAuth):
    throttle_scope = "otp"

    def post(self, request):
        user = email_user(request.data)
        purpose = request.data.get("purpose", "reset")
        if purpose not in ["verify", "reset"]:
            raise ValidationError("Unknown code purpose.")
        if user and (purpose == "reset" or not user.email_verified):
            issue_code(user, purpose)
        return Response(
            {"message": "If the account is eligible, a code has been sent."}
        )


class ResetView(PublicAuth):
    def post(self, request):
        user = email_user(request.data)
        new = request.data.get("password", "")
        if not user:
            raise ValidationError("Code expired or unavailable.")
        password_validation.validate_password(new, user)
        consume_code(user, "reset", request.data.get("code", ""))
        user.set_password(new)
        user.save(update_fields=["password"])
        return Response(
            {"message": "Password updated. Sign in with your new password."}
        )


class MeView(APIView):
    def get(self, request):
        return Response(ProfileSerializer(request.user).data)

    def patch(self, request):
        s = ProfileSerializer(request.user, data=request.data, partial=True)
        s.is_valid(raise_exception=True)
        s.save()
        return Response(s.data)

    def delete(self, request):
        if not request.user.check_password(request.data.get("password", "")):
            raise ValidationError("Confirm your password.")
        request.user.delete()
        return Response(status=204)


class LogoutView(APIView):
    def post(self, request):
        try:
            token = RefreshToken(request.data.get("refresh", ""))
            if str(token["user_id"]) != str(request.user.id):
                raise ValueError()
            token.blacklist()
        except Exception:
            raise ValidationError("Invalid refresh token.")
        return Response(status=204)
