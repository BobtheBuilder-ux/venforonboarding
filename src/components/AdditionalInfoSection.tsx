import React from 'react';
import { FileText } from 'lucide-react';
import { FormInput } from './FormInput';
import { RadioGroup } from './RadioGroup';
import { LocationSelect } from './LocationSelect';
import { VendorData } from '../types';

interface AdditionalInfoSectionProps {
  data: Partial<VendorData>;
  onChange: (field: keyof VendorData, value: any) => void;
}

export const AdditionalInfoSection: React.FC<AdditionalInfoSectionProps> = ({
  data,
  onChange
}) => {
  return (
    <div className="bg-white rounded-xl shadow-sm border border-gray-200 p-6">
      <div className="flex items-center gap-3 mb-6">
        <FileText className="w-6 h-6 text-orange-600" />
        <h2 className="text-xl font-bold text-gray-800">Additional Information</h2>
      </div>
      
      <div className="space-y-6">
        <LocationSelect
          selectedLocations={data.locations || []}
          onChange={(locations) => onChange('locations', locations)}
        />
        
        <RadioGroup
          title="Ready for export compliance & labeling?"
          options={['Yes', 'No']}
          selectedValue={data.compliance || ''}
          onChange={(value) => onChange('compliance', value)}
          name="compliance"
        />
        
        <RadioGroup
          title="Can you provide product samples?"
          options={['Yes', 'No']}
          selectedValue={data.samples || ''}
          onChange={(value) => onChange('samples', value)}
          name="samples"
        />
        
        <FormInput
          label="Expected monthly budget for marketing/representation"
          type="number"
          value={data.budget || ''}
          onChange={(value) => onChange('budget', parseInt(value) || 0)}
        />
        
        <FormInput
          label="Comments / Questions / Special Requests"
          type="textarea"
          value={data.comments || ''}
          onChange={(value) => onChange('comments', value)}
          rows={4}
        />
      </div>
    </div>
  );
};