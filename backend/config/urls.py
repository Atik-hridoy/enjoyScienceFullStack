from django.contrib import admin
from django.urls import include, path
from django.http import JsonResponse

urlpatterns = [
    path("health/", lambda r: JsonResponse({"status": "ok"})),
    path("admin/", admin.site.urls),
    path("api/v1/auth/", include("accounts.urls")),
    path("api/v1/", include("library.urls")),
    path("api/v1/backup/", include("backups.urls")),
]
admin.site.site_header = "সূত্র · Content Studio"
admin.site.site_title = "Sutro"
