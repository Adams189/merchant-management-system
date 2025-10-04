from django.db import models
from django.core.validators import EmailValidator, RegexValidator

class Merchant(models.Model):
    STATUS_CHOICES = [
        ('Active', 'Active'),
        ('Pending', 'Pending'),
        ('Suspended', 'Suspended'),
    ]
    
    name = models.CharField(max_length=255)
    business_registration_number = models.CharField(
        max_length=50, 
        unique=True,
        validators=[RegexValidator(r'^[A-Z0-9-]+$', 'Only alphanumeric and hyphens allowed')]
    )
    email = models.EmailField(unique=True, validators=[EmailValidator()])
    phone = models.CharField(
        max_length=20,
        validators=[RegexValidator(r'^\+?1?\d{9,15}$', 'Enter a valid phone number')]
    )
    status = models.CharField(max_length=10, choices=STATUS_CHOICES, default='Pending')
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    
    class Meta:
        ordering = ['-created_at']
    
    def __str__(self):
        return self.name