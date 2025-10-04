from django.test import TestCase
from rest_framework.test import APITestCase, APIClient
from rest_framework import status
from .models import Merchant

class MerchantModelTest(TestCase):
    """Test Merchant model"""
    
    def setUp(self):
        self.merchant_data = {
            'name': 'Test Business',
            'business_registration_number': 'BR-12345',
            'email': 'test@business.com',
            'phone': '+1234567890',
            'status': 'Active'
        }
    
    def test_create_merchant(self):
        """Test creating a merchant"""
        merchant = Merchant.objects.create(**self.merchant_data)
        self.assertEqual(merchant.name, 'Test Business')
        self.assertEqual(merchant.status, 'Active')
        self.assertTrue(isinstance(merchant, Merchant))
    
    def test_merchant_string_representation(self):
        """Test merchant __str__ method"""
        merchant = Merchant.objects.create(**self.merchant_data)
        self.assertEqual(str(merchant), 'Test Business')
    
    def test_merchant_ordering(self):
        """Test merchants are ordered by created_at descending"""
        Merchant.objects.create(
            name='First',
            business_registration_number='BR-001',
            email='first@test.com',
            phone='+1111111111',
            status='Active'
        )
        Merchant.objects.create(
            name='Second',
            business_registration_number='BR-002',
            email='second@test.com',
            phone='+2222222222',
            status='Pending'
        )
        merchants = Merchant.objects.all()
        self.assertEqual(merchants[0].name, 'Second')


class MerchantAPITest(APITestCase):
    """Test Merchant API endpoints"""
    
    def setUp(self):
        self.client = APIClient()
        self.merchant_data = {
            'name': 'API Test Business',
            'business_registration_number': 'BR-API-001',
            'email': 'api@test.com',
            'phone': '+1234567890',
            'status': 'Active'
        }
        self.merchant = Merchant.objects.create(**self.merchant_data)
    
    def test_get_all_merchants(self):
        """Test retrieving all merchants"""
        response = self.client.get('/api/merchants/')
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(len(response.data), 1)
    
    def test_get_single_merchant(self):
        """Test retrieving a single merchant"""
        response = self.client.get(f'/api/merchants/{self.merchant.id}/')
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(response.data['name'], 'API Test Business')
    
    def test_create_merchant(self):
        """Test creating a merchant via API"""
        data = {
            'name': 'New Business',
            'business_registration_number': 'BR-NEW-001',
            'email': 'new@business.com',
            'phone': '+9876543210',
            'status': 'Pending'
        }
        response = self.client.post('/api/merchants/', data, format='json')
        self.assertEqual(response.status_code, status.HTTP_201_CREATED)
        self.assertEqual(Merchant.objects.count(), 2)
        self.assertEqual(response.data['name'], 'New Business')
    
    def test_create_merchant_with_duplicate_email(self):
        """Test creating merchant with duplicate email fails"""
        data = {
            'name': 'Duplicate Email Test',
            'business_registration_number': 'BR-DUP-001',
            'email': 'api@test.com',  # Already exists
            'phone': '+9876543210',
            'status': 'Active'
        }
        response = self.client.post('/api/merchants/', data, format='json')
        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)
    
    def test_update_merchant(self):
        """Test updating a merchant"""
        data = {
            'name': 'Updated Business Name',
            'business_registration_number': 'BR-API-001',
            'email': 'api@test.com',
            'phone': '+1234567890',
            'status': 'Suspended'
        }
        response = self.client.put(
            f'/api/merchants/{self.merchant.id}/',
            data,
            format='json'
        )
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(response.data['name'], 'Updated Business Name')
        self.assertEqual(response.data['status'], 'Suspended')
    
    def test_partial_update_merchant(self):
        """Test partially updating a merchant"""
        data = {'status': 'Suspended'}
        response = self.client.patch(
            f'/api/merchants/{self.merchant.id}/',
            data,
            format='json'
        )
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(response.data['status'], 'Suspended')
    
    def test_delete_merchant(self):
        """Test deleting a merchant"""
        response = self.client.delete(f'/api/merchants/{self.merchant.id}/')
        self.assertEqual(response.status_code, status.HTTP_204_NO_CONTENT)
        self.assertEqual(Merchant.objects.count(), 0)
    
    def test_invalid_email_format(self):
        """Test creating merchant with invalid email"""
        data = {
            'name': 'Invalid Email Test',
            'business_registration_number': 'BR-INV-001',
            'email': 'invalid-email',
            'phone': '+1234567890',
            'status': 'Active'
        }
        response = self.client.post('/api/merchants/', data, format='json')
        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)
    
    def test_invalid_phone_format(self):
        """Test creating merchant with invalid phone"""
        data = {
            'name': 'Invalid Phone Test',
            'business_registration_number': 'BR-INV-002',
            'email': 'test@invalid.com',
            'phone': 'abc123',
            'status': 'Active'
        }
        response = self.client.post('/api/merchants/', data, format='json')
        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)