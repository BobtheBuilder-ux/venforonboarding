import React from 'react';

interface RadioGroupProps {
  title: string;
  options: string[];
  selectedValue: string;
  onChange: (value: string) => void;
  name: string;
}

export const RadioGroup: React.FC<RadioGroupProps> = ({
  title,
  options,
  selectedValue,
  onChange,
  name
}) => {
  return (
    <div className="space-y-3">
      <label className="block text-sm font-semibold text-gray-700">{title}</label>
      <div className="flex gap-6">
        {options.map((option) => (
          <label key={option} className="flex items-center gap-2 cursor-pointer">
            <input
              type="radio"
              name={name}
              value={option}
              checked={selectedValue === option}
              onChange={(e) => onChange(e.target.value)}
              className="h-4 w-4 text-blue-600 border-gray-300 focus:ring-blue-500"
            />
            <span className="text-sm text-gray-700 hover:text-gray-900 transition-colors">
              {option}
            </span>
          </label>
        ))}
      </div>
    </div>
  );
};