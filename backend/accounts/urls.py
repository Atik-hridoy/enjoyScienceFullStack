from django.urls import path
from rest_framework_simplejwt.views import TokenRefreshView
from .views import (
    RegisterView,
    LoginView,
    VerifyView,
    RequestCodeView,
    ResetView,
    MeView,
    LogoutView,
)

urlpatterns = [
    path("register/", RegisterView.as_view()),
    path("login/", LoginView.as_view()),
    path("verify/", VerifyView.as_view()),
    path("request-code/", RequestCodeView.as_view()),
    path("reset-password/", ResetView.as_view()),
    path("refresh/", TokenRefreshView.as_view()),
    path("me/", MeView.as_view()),
    path("logout/", LogoutView.as_view()),
]
