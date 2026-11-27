from django.urls import path
from .views import BackupView

urlpatterns = [path("", BackupView.as_view())]
