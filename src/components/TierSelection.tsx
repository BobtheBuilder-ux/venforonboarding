import React, { useState } from 'react';
import { ChevronDown, ChevronUp, Check } from 'lucide-react';
import { STORE_TIERS } from '../data/constants';

interface TierSelectionProps {
  selectedTiers: string[];
  onChange: (tiers: string[]) => void;
}

export const TierSelection: React.FC<TierSelectionProps> = ({
  selectedTiers,
  onChange
}) => {
  const [expandedTiers, setExpandedTiers] = useState<string[]>([]);

  const toggleTierExpansion = (tierValue: string) => {
    setExpandedTiers(prev => 
      prev.includes(tierValue) 
        ? prev.filter(t => t !== tierValue)
        : [...prev, tierValue]
    );
  };

  const toggleTierSelection = (tierValue: string) => {
    if (selectedTiers.includes(tierValue)) {
      onChange(selectedTiers.filter(t => t !== tierValue));
    } else {
      onChange([...selectedTiers, tierValue]);
    }
  };

  return (
    <div className="space-y-4">
      <label className="block text-sm font-semibold text-gray-700 mb-4">
        Select Store Tier(s):
      </label>
      
      <div className="space-y-3">
        {STORE_TIERS.map((tier) => {
          const isExpanded = expandedTiers.includes(tier.value);
          const isSelected = selectedTiers.includes(tier.value);
          
          return (
            <div
              key={tier.value}
              className={`border-2 rounded-lg transition-all duration-200 ${
                isSelected 
                  ? 'border-green-500 bg-green-50' 
                  : 'border-gray-200 bg-white hover:border-gray-300'
              }`}
            >
              {/* Tier Header */}
              <div className="p-4">
                <div className="flex items-center justify-between">
                  <div className="flex items-center gap-3">
                    <button
                      type="button"
                      onClick={() => toggleTierSelection(tier.value)}
                      className={`w-5 h-5 rounded border-2 flex items-center justify-center transition-colors ${
                        isSelected
                          ? 'bg-green-500 border-green-500 text-white'
                          : 'border-gray-300 hover:border-green-400'
                      }`}
                    >
                      {isSelected && <Check className="w-3 h-3" />}
                    </button>
                    <div>
                      <h3 className="font-semibold text-gray-800">{tier.name}</h3>
                      <p className="text-sm text-gray-600">{tier.description}</p>
                    </div>
                  </div>
                  <button
                    type="button"
                    onClick={() => toggleTierExpansion(tier.value)}
                    className="p-2 hover:bg-gray-100 rounded-lg transition-colors"
                  >
                    {isExpanded ? (
                      <ChevronUp className="w-5 h-5 text-gray-500" />
                    ) : (
                      <ChevronDown className="w-5 h-5 text-gray-500" />
                    )}
                  </button>
                </div>
                
                {/* Pricing Preview */}
                <div className="mt-3 text-sm text-gray-600">
                  <span className="font-medium">Pricing Range: </span>
                  ${tier.pricing[1].monthlyMin}-${tier.pricing[1].monthlyMax}/month, 
                  ${tier.pricing[1].oneTimeMin/1000}k-${tier.pricing[1].oneTimeMax/1000}k one-time, 
                  {tier.pricing[1].commissionMin}-{tier.pricing[1].commissionMax}% commission
                </div>
              </div>
              
              {/* Expanded Content */}
              {isExpanded && (
                <div className="border-t border-gray-200 p-4 bg-gray-50">
                  <h4 className="font-medium text-gray-800 mb-3">Included Services:</h4>
                  <ul className="space-y-2">
                    {tier.services.map((service, index) => (
                      <li key={index} className="flex items-start gap-2 text-sm text-gray-700">
                        <span className="w-1.5 h-1.5 bg-green-500 rounded-full mt-2 flex-shrink-0"></span>
                        {service}
                      </li>
                    ))}
                  </ul>
                </div>
              )}
            </div>
          );
        })}
      </div>
      
      {selectedTiers.length > 0 && (
        <div className="mt-4 p-4 bg-green-50 border border-green-200 rounded-lg">
          <h4 className="font-medium text-green-800 mb-2">Selected Tiers ({selectedTiers.length}):</h4>
          <div className="space-y-1">
            {selectedTiers.map(tierValue => {
              const tier = STORE_TIERS.find(t => t.value === tierValue);
              return tier ? (
                <div key={tierValue} className="text-sm text-green-700">
                  • {tier.name}
                </div>
              ) : null;
            })}
          </div>
        </div>
      )}
    </div>
  );
};