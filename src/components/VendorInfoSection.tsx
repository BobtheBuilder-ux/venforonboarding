import React from 'react';
import { Building2 } from 'lucide-react';
import { FormInput } from './FormInput';
import { CheckboxGroup } from './CheckboxGroup';
import { BUSINESS_TYPES } from '../data/constants';
import { VendorData } from '../types';

interface VendorInfoSectionProps {
  data: Partial<VendorData>;
  onChange: (field: keyof VendorData, value: any) => void;
}

export const VendorInfoSection: React.FC<VendorInfoSectionProps> = ({
  data,
  onChange
}) => {
  return (
    <div className="bg-white rounded-xl shadow-sm border border-gray-200 p-6">
      <div className="flex items-center gap-3 mb-6">
        <Building2 className="w-6 h-6 text-blue-600" />
        <h2 className="text-xl font-bold text-gray-800">Vendor Information</h2>
      </div>
      
      <div className="grid md:grid-cols-2 gap-6">
        <FormInput
          label="Company Name"
          value={data.company || ''}
          onChange={(value) => onChange('company', value)}
          required
        />
        
        <FormInput
          label="Contact Person"
          value={data.contact || ''}
          onChange={(value) => onChange('contact', value)}
          required
        />
        
        <FormInput
          label="Email Address"
          type="email"
          value={data.email || ''}
          onChange={(value) => onChange('email', value)}
          required
        />
        
        <FormInput
          label="Phone Number"
          value={data.phone || ''}
          onChange={(value) => onChange('phone', value)}
        />
        
        <FormInput
          label="Website / Social Media Links"
          value={data.website || ''}
          onChange={(value) => onChange('website', value)}
        />
        
        <FormInput
          label="Country of Origin / Production"
          value={data.country || ''}
          onChange={(value) => onChange('country', value)}
          required
        />
      </div>
      
      <div className="mt-6">
        <CheckboxGroup
          title="Business Type"
          options={BUSINESS_TYPES}
          selectedValues={data.businessType || []}
          onChange={(values) => onChange('businessType', values)}
          otherValue={data.businessTypeOther || ''}
          onOtherChange={(value) => onChange('businessTypeOther', value)}
          name="business_type"
        />
      </div>
    </div>
  );
};