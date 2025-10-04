'use client';

import { useState, useEffect } from 'react';
import { Plus, X } from 'lucide-react';
import { merchantAPI } from '@/lib/api';
import { Merchant } from '@/types/merchant';
import Alert from '@/components/Alert';
import MerchantForm from '@/components/MerchantForm';
import MerchantList from '@/components/MerchantList';

export default function Home() {
  const [merchants, setMerchants] = useState<Merchant[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [success, setSuccess] = useState('');
  const [showForm, setShowForm] = useState(false);
  const [submitting, setSubmitting] = useState(false);
  const [editingMerchant, setEditingMerchant] = useState<Merchant | null>(null);

  // Fetch merchants on mount
  useEffect(() => {
    fetchMerchants();
  }, []);

  // Auto-clear messages after 5 seconds
  useEffect(() => {
    if (success) {
      const timer = setTimeout(() => setSuccess(''), 5000);
      return () => clearTimeout(timer);
    }
  }, [success]);

  useEffect(() => {
    if (error) {
      const timer = setTimeout(() => setError(''), 5000);
      return () => clearTimeout(timer);
    }
  }, [error]);

  const fetchMerchants = async () => {
    try {
      setLoading(true);
      setError('');
      const data = await merchantAPI.getAll();
      setMerchants(data);
    } catch (err: any) {
      setError(err.message || 'Failed to load merchants');
    } finally {
      setLoading(false);
    }
  };

  const handleCreate = async (data: Merchant) => {
    try {
      setSubmitting(true);
      setError('');
      await merchantAPI.create(data);
      setSuccess('Merchant created successfully!');
      setShowForm(false);
      await fetchMerchants();
    } catch (err: any) {
      setError(err.message || 'Failed to create merchant');
    } finally {
      setSubmitting(false);
    }
  };

  const handleUpdate = async (data: Merchant) => {
    if (!editingMerchant?.id) return;

    try {
      setSubmitting(true);
      setError('');
      await merchantAPI.update(editingMerchant.id, data);
      setSuccess('Merchant updated successfully!');
      setEditingMerchant(null);
      setShowForm(false);
      await fetchMerchants();
    } catch (err: any) {
      setError(err.message || 'Failed to update merchant');
    } finally {
      setSubmitting(false);
    }
  };

  const handleDelete = async (id: number) => {
    try {
      setError('');
      await merchantAPI.delete(id);
      setSuccess('Merchant deleted successfully!');
      await fetchMerchants();
    } catch (err: any) {
      setError(err.message || 'Failed to delete merchant');
    }
  };

  const handleEdit = (merchant: Merchant) => {
    setEditingMerchant(merchant);
    setShowForm(true);
  };

  const handleCancelForm = () => {
    setShowForm(false);
    setEditingMerchant(null);
  };

  return (
    <div className="min-h-screen bg-gradient-to-br from-slate-50 to-slate-100 p-8">
      <div className="max-w-7xl mx-auto">
        {/* Header */}
        <div className="mb-8">
          <h1 className="text-4xl font-bold text-slate-900 mb-2">
            Merchant Management System
          </h1>
          <p className="text-slate-600">
            Manage your merchant accounts and registrations
          </p>
        </div>

        {/* Success Alert */}
        {success && (
          <div className="mb-6">
            <Alert
              type="success"
              message={success}
              onClose={() => setSuccess('')}
            />
          </div>
        )}

        {/* Error Alert */}
        {error && (
          <div className="mb-6">
            <Alert type="error" message={error} onClose={() => setError('')} />
          </div>
        )}

        {/* Add Merchant Button */}
        {!showForm && (
          <div className="mb-6">
            <button
              onClick={() => setShowForm(true)}
              className="bg-blue-600 hover:bg-blue-700 text-white px-6 py-3 rounded-lg flex items-center gap-2 transition-colors shadow-lg hover:shadow-xl"
            >
              <Plus className="w-5 h-5" />
              Add New Merchant
            </button>
          </div>
        )}

        {/* Merchant Form */}
        {showForm && (
          <div className="mb-8">
            <MerchantForm
              onSubmit={editingMerchant ? handleUpdate : handleCreate}
              onCancel={handleCancelForm}
              initialData={editingMerchant || undefined}
              isLoading={submitting}
            />
          </div>
        )}

        {/* Merchant List */}
        <MerchantList
          merchants={merchants}
          loading={loading}
          onEdit={handleEdit}
          onDelete={handleDelete}
        />
      </div>
    </div>
  );
}