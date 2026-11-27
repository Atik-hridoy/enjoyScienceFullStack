from django.conf import settings
from django.db import models


class Backup(models.Model):
    user = models.OneToOneField(settings.AUTH_USER_MODEL, on_delete=models.CASCADE)
    snapshot = models.JSONField(default=dict)
    updated_at = models.DateTimeField(auto_now=True)
