import React from 'react';
import { Package } from 'lucide-react';
import { FormInput } from './FormInput';
import { CheckboxGroup } from './CheckboxGroup';
import { PRODUCT_CATEGORIES, TARGET_MARKETS } from '../data/constants';
import { VendorData } from '../types';

interface ProductInfoSectionProps {
  data: Partial<VendorData>;
  onChange: (field: keyof VendorData, value: any) => void;
}

export const ProductInfoSection: React.FC<ProductInfoSectionProps> = ({
  data,
  onChange
}) => {
  return (
    <div className="bg-white rounded-xl shadow-sm border border-gray-200 p-6">
      <div className="flex items-center gap-3 mb-6">
        <Package className="w-6 h-6 text-green-600" />
        <h2 className="text-xl font-bold text-gray-800">Product Information</h2>
      </div>
      
      <div className="space-y-6">
        <FormInput
          label="Product Name(s)"
          value={data.productName || ''}
          onChange={(value) => onChange('productName', value)}
          required
        />
        
        <CheckboxGroup
          title="Product Category"
          options={PRODUCT_CATEGORIES}
          selectedValues={data.productCategory || []}
          onChange={(values) => onChange('productCategory', values)}
          otherValue={data.productCategoryOther || ''}
          onOtherChange={(value) => onChange('productCategoryOther', value)}
          name="product_category"
        />
        
        <CheckboxGroup
          title="Target Market(s)"
          options={TARGET_MARKETS}
          selectedValues={data.targetMarket || []}
          onChange={(values) => onChange('targetMarket', values)}
          name="target_market"
        />
        
        <div className="grid md:grid-cols-2 gap-6">
          <FormInput
            label="Current Production Capacity (units/month)"
            type="number"
            value={data.capacity || ''}
            onChange={(value) => onChange('capacity', parseInt(value) || 0)}
          />
          
          <FormInput
            label="Lead Time (days/weeks)"
            value={data.leadTime || ''}
            onChange={(value) => onChange('leadTime', value)}
          />
        </div>
        
        <FormInput
          label="Certifications (if any)"
          value={data.certifications || ''}
          onChange={(value) => onChange('certifications', value)}
          placeholder="Organic, Vegan, Gluten-Free, Kosher, etc."
        />
      </div>
    </div>
  );
};