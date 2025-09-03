import React from 'react';
import { TrendingUp } from 'lucide-react';
import { ModelSelection } from './ModelSelection';
import { TierSelection } from './TierSelection';
import { PricingDisplay } from './PricingDisplay';
import { calculatePricing } from '../utils/pricing';
import { VendorData } from '../types';

interface MarketingSectionProps {
  data: Partial<VendorData>;
  onChange: (field: keyof VendorData, value: any) => void;
}

export const MarketingSection: React.FC<MarketingSectionProps> = ({
  data,
  onChange
}) => {
  const pricing = calculatePricing(data.models || [], data.tiers || []);

  return (
    <div className="bg-white rounded-xl shadow-sm border border-gray-200 p-6">
      <div className="flex items-center gap-3 mb-6">
        <TrendingUp className="w-6 h-6 text-purple-600" />
        <h2 className="text-xl font-bold text-gray-800">Marketing & Representation Model</h2>
      </div>
      
      <div className="space-y-8">
        <ModelSelection
          selectedModels={data.models || []}
          onChange={(models) => onChange('models', models)}
        />
        
        <TierSelection
          selectedTiers={data.tiers || []}
          onChange={(tiers) => onChange('tiers', tiers)}
        />
        
        <PricingDisplay
          monthlyMin={pricing.monthlyMin}
          monthlyMax={pricing.monthlyMax}
          oneTimeMin={pricing.oneTimeMin}
          oneTimeMax={pricing.oneTimeMax}
          commissionMin={pricing.commissionMin}
          commissionMax={pricing.commissionMax}
          hasCommission={pricing.hasCommission}
        />
      </div>
    </div>
  );
};