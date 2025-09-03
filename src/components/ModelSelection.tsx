import React from 'react';
import { PRICING_MODELS } from '../data/constants';

interface ModelSelectionProps {
  selectedModels: string[];
  onChange: (models: string[]) => void;
}

export const ModelSelection: React.FC<ModelSelectionProps> = ({
  selectedModels,
  onChange
}) => {
  const handleModelChange = (modelValue: string, checked: boolean) => {
    if (checked) {
      onChange([...selectedModels, modelValue]);
    } else {
      onChange(selectedModels.filter(m => m !== modelValue));
    }
  };

  return (
    <div className="space-y-4">
      <label className="block text-sm font-semibold text-gray-700 mb-4">
        Select the model(s) you are interested in:
      </label>
      
      <div className="grid gap-4">
        {PRICING_MODELS.map((model) => (
          <div
            key={model.value}
            className={`border-2 rounded-lg p-4 transition-all duration-200 cursor-pointer hover:shadow-md ${
              selectedModels.includes(model.value)
                ? 'border-blue-500 bg-blue-50'
                : 'border-gray-200 bg-white hover:border-gray-300'
            }`}
          >
            <label className="flex items-start gap-3 cursor-pointer">
              <input
                type="checkbox"
                checked={selectedModels.includes(model.value)}
                onChange={(e) => handleModelChange(model.value, e.target.checked)}
                className="mt-1 h-4 w-4 text-blue-600 border-gray-300 rounded focus:ring-blue-500"
              />
              <div className="flex-1">
                <div className="font-medium text-gray-900">{model.name}</div>
                <div className="text-sm text-gray-600 mt-1">{model.description}</div>
                <div className="text-sm text-blue-600 mt-2 font-medium flex items-center gap-1">
                  <span className="bg-blue-100 text-blue-800 px-2 py-1 rounded-full text-xs">
                    Model {model.id}
                  </span>
                  {model.id === 3 && (
                    <span className="text-purple-600">Commission Only</span>
                  )}
                  {model.id === 4 && (
                    <span className="text-green-600">Hybrid Model</span>
                  )}
                </div>
              </div>
            </label>
          </div>
        ))}
      </div>
    </div>
  );
};