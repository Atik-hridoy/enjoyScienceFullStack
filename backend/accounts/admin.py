from django.contrib import admin
from .models import User, EmailCode


@admin.register(User)
class UserAdmin(admin.ModelAdmin):
    list_display = ["email", "name", "level", "email_verified", "is_staff"]
    search_fields = ["email", "name"]
    exclude = ["password"]


admin.site.register(EmailCode)
