import re
from django.core import mail
from django.test import override_settings
from rest_framework.test import APITestCase
from .models import User, EmailCode


@override_settings(EMAIL_BACKEND="django.core.mail.backends.locmem.EmailBackend")
class AuthTests(APITestCase):
    def setUp(self):
        self.payload = {
            "email": "student@example.com",
            "password": "Sutro-strong-97!",
            "name": "Student",
            "level": "HSC",
        }

    def code(self):
        return re.search(r"code is (\d{6})", mail.outbox[-1].body)[1]

    def register(self):
        r = self.client.post("/api/v1/auth/register/", self.payload)
        self.assertEqual(r.status_code, 201)
        return self.code()

    def verify(self):
        c = self.register()
        r = self.client.post(
            "/api/v1/auth/verify/", {"email": self.payload["email"], "code": c}
        )
        self.assertEqual(r.status_code, 200)
        return r.json()

    def test_verified_login_and_revoked_after_password_change(self):
        session = self.verify()
        u = User.objects.get(email=self.payload["email"])
        self.assertTrue(u.email_verified)
        self.client.credentials(HTTP_AUTHORIZATION="Bearer " + session["access"])
        self.assertEqual(self.client.get("/api/v1/auth/me/").status_code, 200)
        u.set_password("Another-strong-88!")
        u.save()
        self.assertEqual(self.client.get("/api/v1/auth/me/").status_code, 401)

    def test_unverified_login_and_code_reuse_blocked(self):
        c = self.register()
        self.assertEqual(
            self.client.post("/api/v1/auth/login/", self.payload).status_code, 403
        )
        data = {"email": self.payload["email"], "code": c}
        self.assertEqual(
            self.client.post("/api/v1/auth/verify/", data).status_code, 200
        )
        self.assertEqual(
            self.client.post("/api/v1/auth/verify/", data).status_code, 400
        )

    def test_incorrect_code_attempts_persist(self):
        c = self.register()
        wrong = "000000" if c != "000000" else "111111"
        for _ in range(5):
            self.client.post(
                "/api/v1/auth/verify/", {"email": self.payload["email"], "code": wrong}
            )
        self.assertEqual(EmailCode.objects.get().attempts, 5)
        self.assertEqual(
            self.client.post(
                "/api/v1/auth/verify/", {"email": self.payload["email"], "code": c}
            ).status_code,
            400,
        )

    def test_password_reset_and_old_token_invalidation(self):
        s = self.verify()
        self.client.post(
            "/api/v1/auth/request-code/",
            {"email": self.payload["email"], "purpose": "reset"},
        )
        code = self.code()
        new = "Revised-strong-72!"
        r = self.client.post(
            "/api/v1/auth/reset-password/",
            {"email": self.payload["email"], "code": code, "password": new},
        )
        self.assertEqual(r.status_code, 200)
        self.assertEqual(
            self.client.post(
                "/api/v1/auth/login/", dict(self.payload, password=new)
            ).status_code,
            200,
        )
        self.client.credentials(HTTP_AUTHORIZATION="Bearer " + s["access"])
        self.assertEqual(self.client.get("/api/v1/auth/me/").status_code, 401)

    def test_weak_password_and_case_normalization(self):
        self.assertEqual(
            self.client.post(
                "/api/v1/auth/register/", dict(self.payload, password="123")
            ).status_code,
            400,
        )
        self.register()
        self.assertEqual(
            self.client.post(
                "/api/v1/auth/register/",
                dict(self.payload, email="STUDENT@example.com"),
            ).status_code,
            400,
        )
