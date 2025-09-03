import React from 'react';
import { FileCheck } from 'lucide-react';
import { FormInput } from './FormInput';
import { VendorData } from '../types';

interface AgreementSectionProps {
  data: Partial<VendorData>;
  onChange: (field: keyof VendorData, value: any) => void;
  onSubmit: () => void;
  isSubmitting: boolean;
}

export const AgreementSection: React.FC<AgreementSectionProps> = ({
  data,
  onChange,
  onSubmit,
  isSubmitting
}) => {
  const currentDate = new Date().toISOString().split('T')[0];

  return (
    <div className="bg-white rounded-xl shadow-sm border border-gray-200 p-6">
      <div className="flex items-center gap-3 mb-6">
        <FileCheck className="w-6 h-6 text-indigo-600" />
        <h2 className="text-xl font-bold text-gray-800">Agreement</h2>
      </div>
      
      <div className="space-y-6">
        <div className="bg-gray-50 rounded-lg p-4 border border-gray-200">
          <p className="text-sm text-gray-700 leading-relaxed">
            By submitting this form, the vendor agrees to provide accurate information. 
            Pricing is indicative and may vary based on specific requirements and negotiations.
          </p>
        </div>
        
        <div className="grid md:grid-cols-2 gap-6">
          <FormInput
            label="Digital Signature"
            value={data.signature || ''}
            onChange={(value) => onChange('signature', value)}
            placeholder="Type your full name as signature"
            required
          />
          
          <FormInput
            label="Date"
            type="date"
            value={data.date || currentDate}
            onChange={(value) => onChange('date', value)}
            required
          />
        </div>
        
        <button
          type="submit"
          onClick={onSubmit}
          disabled={isSubmitting}
          className="w-full bg-gradient-to-r from-blue-600 to-indigo-600 text-white font-semibold py-4 px-6 rounded-lg hover:from-blue-700 hover:to-indigo-700 focus:ring-4 focus:ring-blue-300 transition-all duration-200 disabled:opacity-50 disabled:cursor-not-allowed flex items-center justify-center gap-2"
        >
          {isSubmitting ? (
            <>
              <div className="animate-spin h-4 w-4 border-2 border-white border-t-transparent rounded-full"></div>
              Submitting...
            </>
          ) : (
            <>
              <FileCheck className="w-5 h-5" />
              Submit Quote Request
            </>
          )}
        </button>
      </div>
    </div>
  );
};