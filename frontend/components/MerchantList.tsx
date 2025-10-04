'use client';

import { Merchant } from '@/types/merchant';
import { Loader2, Pencil, Trash2 } from 'lucide-react';

interface MerchantListProps {
  merchants: Merchant[];
  loading: boolean;
  onEdit?: (merchant: Merchant) => void;
  onDelete?: (id: number) => void;
}

export default function MerchantList({
  merchants,
  loading,
  onEdit,
  onDelete,
}: MerchantListProps) {
  const getStatusColor = (status: string) => {
    switch (status) {
      case 'Active':
        return 'bg-green-100 text-green-800';
      case 'Pending':
        return 'bg-yellow-100 text-yellow-800';
      case 'Suspended':
        return 'bg-red-100 text-red-800';
      default:
        return 'bg-gray-100 text-gray-800';
    }
  };

  const formatDate = (dateString?: string) => {
    if (!dateString) return 'N/A';
    return new Date(dateString).toLocaleDateString('en-US', {
      year: 'numeric',
      month: 'short',
      day: 'numeric',
    });
  };

  if (loading) {
    return (
      <div className="bg-white rounded-xl shadow-xl border border-slate-200 p-12">
        <div className="flex items-center justify-center">
          <Loader2 className="w-8 h-8 animate-spin text-blue-600" />
          <span className="ml-3 text-slate-600">Loading merchants...</span>
        </div>
      </div>
    );
  }

  if (merchants.length === 0) {
    return (
      <div className="bg-white rounded-xl shadow-xl border border-slate-200 p-12">
        <div className="text-center">
          <p className="text-slate-500 text-lg">
            No merchants found. Create your first merchant to get started!
          </p>
        </div>
      </div>
    );
  }

  return (
    <div className="bg-white rounded-xl shadow-xl border border-slate-200">
      <div className="p-6 border-b border-slate-200">
        <h2 className="text-2xl font-semibold text-slate-900">
          Registered Merchants ({merchants.length})
        </h2>
      </div>

      <div className="overflow-x-auto">
        <table className="w-full">
          <thead className="bg-slate-50">
            <tr>
              <th className="px-6 py-4 text-left text-sm font-semibold text-slate-700">
                Name
              </th>
              <th className="px-6 py-4 text-left text-sm font-semibold text-slate-700">
                Registration #
              </th>
              <th className="px-6 py-4 text-left text-sm font-semibold text-slate-700">
                Email
              </th>
              <th className="px-6 py-4 text-left text-sm font-semibold text-slate-700">
                Phone
              </th>
              <th className="px-6 py-4 text-left text-sm font-semibold text-slate-700">
                Status
              </th>
              <th className="px-6 py-4 text-left text-sm font-semibold text-slate-700">
                Created
              </th>
              {(onEdit || onDelete) && (
                <th className="px-6 py-4 text-left text-sm font-semibold text-slate-700">
                  Actions
                </th>
              )}
            </tr>
          </thead>
          <tbody className="divide-y divide-slate-200">
            {merchants.map((merchant) => (
              <tr
                key={merchant.id}
                className="hover:bg-slate-50 transition-colors"
              >
                <td className="px-6 py-4 text-sm font-medium text-slate-900">
                  {merchant.name}
                </td>
                <td className="px-6 py-4 text-sm text-slate-600 font-mono">
                  {merchant.business_registration_number}
                </td>
                <td className="px-6 py-4 text-sm text-slate-600">
                  {merchant.email}
                </td>
                <td className="px-6 py-4 text-sm text-slate-600">
                  {merchant.phone}
                </td>
                <td className="px-6 py-4">
                  <span
                    className={`px-3 py-1 rounded-full text-xs font-medium ${getStatusColor(
                      merchant.status
                    )}`}
                  >
                    {merchant.status}
                  </span>
                </td>
                <td className="px-6 py-4 text-sm text-slate-600">
                  {formatDate(merchant.created_at)}
                </td>
                {(onEdit || onDelete) && (
                  <td className="px-6 py-4">
                    <div className="flex gap-2">
                      {onEdit && (
                        <button
                          onClick={() => onEdit(merchant)}
                          className="p-2 text-blue-600 hover:bg-blue-50 rounded-lg transition-colors"
                          title="Edit merchant"
                        >
                          <Pencil className="w-4 h-4" />
                        </button>
                      )}
                      {onDelete && merchant.id && (
  <button
    onClick={() => {
      if (
        merchant.id &&
        confirm(
          `Are you sure you want to delete ${merchant.name}?`
        )
      ) {
        onDelete(merchant.id);  // ← Now TypeScript knows id is defined
      }
    }}
                          className="p-2 text-red-600 hover:bg-red-50 rounded-lg transition-colors"
                          title="Delete merchant"
                        >
                          <Trash2 className="w-4 h-4" />
                        </button>
                      )}
                    </div>
                  </td>
                )}
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}