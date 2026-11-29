import uuid
from django.contrib.auth.models import AbstractUser, BaseUserManager
from django.db import models
from django.db.models.functions import Lower


def chicken_position():
    return [-9.86, .5454, 42.05]


class AccountManager(BaseUserManager):
    def create_user(self, email=None, password=None, **extra):
        if not email and not extra.get("username"):
            raise ValueError("An email or username is required.")
        user = self.model(email=email.strip().lower() if email else None, **extra)
        user.set_password(password)
        user.save(using=self._db)
        return user


    def get_by_natural_key(self, identifier):
        identifier = identifier.strip().lower()
        return self.get(**({"email": identifier} if "@" in identifier else {"username": identifier}))


class Account(AbstractUser):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    username = models.CharField(max_length=24, unique=True, null=True, blank=True)
    email = models.EmailField(unique=True, null=True, blank=True)
    USERNAME_FIELD = "email"
    REQUIRED_FIELDS = []
    objects = AccountManager()

    def get_username(self):
        return self.username or self.email or ""

    class Meta:
        constraints = [models.UniqueConstraint(Lower("email"), name="account_email_case_unique"),
                       models.UniqueConstraint(Lower("username"), name="account_username_case_unique")]


class Character(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    account = models.OneToOneField(Account, on_delete=models.CASCADE)
    name = models.CharField(max_length=24)
    appearance = models.JSONField()
    place = models.CharField(max_length=40, default="lourizan")
    position = models.JSONField(default=list)
    revision = models.PositiveBigIntegerField(default=0)
    generation = models.PositiveBigIntegerField(default=0)
    checkpoint_sequence = models.PositiveBigIntegerField(default=0)
    active_session = models.CharField(max_length=40, blank=True)
    saved_at = models.DateTimeField(auto_now=True)
    beer_started = models.BooleanField(default=False)
    beer_completed = models.BooleanField(default=False)
    coins = models.PositiveIntegerField(default=0)
    mount_owned = models.BooleanField(default=False)
    mounted = models.BooleanField(default=False)
    mount_place = models.CharField(max_length=40, default="street")
    mount_position = models.JSONField(default=chicken_position)


class CharacterItem(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    character = models.ForeignKey(Character, on_delete=models.CASCADE, related_name="items")
    spawn_key = models.CharField(max_length=40, default="jacobo_beer")
    kind = models.CharField(max_length=40, default="birra_dreamscape")
    holder = models.CharField(max_length=12, default="world")
    slot = models.PositiveSmallIntegerField(null=True)
    place = models.CharField(max_length=40, default="street")
    position = models.JSONField(default=list)
    yaw = models.PositiveSmallIntegerField(default=0)

    class Meta:
        constraints = [
            models.UniqueConstraint(fields=["character", "spawn_key"], name="character_item_spawn_unique"),
            models.UniqueConstraint(fields=["character", "slot"], condition=models.Q(holder="bag"), name="character_bag_slot_unique"),
            models.CheckConstraint(condition=(models.Q(holder="bag", slot__gte=0, slot__lt=8, slot__isnull=False)
                | models.Q(holder__in=["world", "consumed"], slot__isnull=True)), name="character_item_one_holder"),
        ]


class GameActionReceipt(models.Model):
    character = models.ForeignKey(Character, on_delete=models.CASCADE)
    command_id = models.UUIDField()
    generation = models.PositiveBigIntegerField()
    digest = models.CharField(max_length=64)
    result = models.JSONField(default=dict)

    class Meta:
        constraints = [models.UniqueConstraint(fields=["character", "command_id"], name="character_command_unique")]


class LoginBucket(models.Model):
    key = models.CharField(max_length=64, primary_key=True)
    window = models.BigIntegerField()
    attempts = models.PositiveIntegerField(default=0)


class GameTicket(models.Model):
    digest = models.CharField(max_length=64, primary_key=True)
    character = models.ForeignKey(Character, on_delete=models.CASCADE)
    session_key = models.CharField(max_length=40)
    expires_at = models.DateTimeField()


class Authority(models.Model):
    id = models.PositiveSmallIntegerField(primary_key=True, default=1)
    epoch = models.UUIDField(default=uuid.uuid4)
    expires_at = models.DateTimeField()
