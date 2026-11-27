from django.contrib.auth import get_user_model, password_validation
from rest_framework import serializers

User = get_user_model()


class ProfileSerializer(serializers.ModelSerializer):
    class Meta:
        model = User
        fields = ["id", "email", "name", "level", "email_verified"]
        read_only_fields = ["id", "email", "email_verified"]


class RegisterSerializer(serializers.Serializer):
    email = serializers.EmailField()
    name = serializers.CharField(max_length=100)
    password = serializers.CharField(write_only=True)
    level = serializers.ChoiceField(choices=["SSC", "HSC"], default="SSC")

    def validate_email(self, value):
        value = value.strip().lower()
        if User.objects.filter(email=value).exists():
            raise serializers.ValidationError(
                "An account with this email already exists."
            )
        return value

    def validate(self, data):
        user = User(email=data["email"], name=data["name"])
        password_validation.validate_password(data["password"], user)
        return data
