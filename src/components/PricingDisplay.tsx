import React from 'react';
import { DollarSign, TrendingUp, Percent } from 'lucide-react';

interface PricingDisplayProps {
  monthlyMin: number;
  monthlyMax: number;
  oneTimeMin: number;
  oneTimeMax: number;
  commissionMin: number;
  commissionMax: number;
  hasCommission: boolean;
}

export const PricingDisplay: React.FC<PricingDisplayProps> = ({
  monthlyMin,
  monthlyMax,
  oneTimeMin,
  oneTimeMax,
  commissionMin,
  commissionMax,
  hasCommission
}) => {
  const formatRange = (min: number, max: number) => {
    if (min === 0 && max === 0) return '$0';
    if (min === max) return `$${min.toLocaleString()}`;
    return `$${min.toLocaleString()} - $${max.toLocaleString()}`;
  };

  return (
    <div className="bg-gradient-to-r from-blue-50 to-indigo-50 border-2 border-blue-200 rounded-xl p-6 mt-6">
      <div className="flex items-center gap-2 mb-4">
        <DollarSign className="w-6 h-6 text-blue-600" />
        <h3 className="text-lg font-bold text-gray-800">Estimated Pricing</h3>
      </div>
      
      <div className="mb-4 p-3 bg-yellow-50 border border-yellow-200 rounded-lg">
        <p className="text-sm text-yellow-800 font-medium">
          ⚠️ Disclaimer: This pricing is for modeling purposes only and does not represent actual costs. 
          Final pricing may vary based on specific requirements and negotiations.
        </p>
      </div>
      
      <div className="grid md:grid-cols-3 gap-4">
        <div className="bg-white rounded-lg p-4 border border-blue-100">
          <div className="text-sm text-gray-600 mb-1">Monthly Fee</div>
          <div className="text-2xl font-bold text-blue-600">
            {formatRange(monthlyMin, monthlyMax)}
          </div>
        </div>
        
        <div className="bg-white rounded-lg p-4 border border-blue-100">
          <div className="text-sm text-gray-600 mb-1">One-Time Fee</div>
          <div className="text-2xl font-bold text-green-600">
            {formatRange(oneTimeMin, oneTimeMax)}
          </div>
        </div>
        
        {hasCommission && (
          <div className="bg-white rounded-lg p-4 border border-blue-100">
            <div className="text-sm text-gray-600 mb-1">Commission Rate</div>
            <div className="text-2xl font-bold text-purple-600">
              {commissionMin === commissionMax 
                ? `${commissionMin}%` 
                : `${commissionMin}% - ${commissionMax}%`
              }
            </div>
          </div>
        )}
      </div>
      
      {(monthlyMin > 0 || oneTimeMin > 0 || hasCommission) && (
        <div className="flex items-center gap-2 mt-4 text-sm text-gray-600 bg-white rounded-lg p-3 border border-blue-100">
          <TrendingUp className="w-4 h-4 text-blue-500" />
          <span>
            Pricing varies based on selected tiers and models. Commission rates are significantly reduced (2-5%).
            {hasCommission && ' Commission rates apply to performance-based models.'}
          </span>
        </div>
      )}
    </div>
  );
};