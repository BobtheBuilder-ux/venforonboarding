import React from 'react';
import { LOCATIONS } from '../data/constants';

interface LocationSelectProps {
  selectedLocations: string[];
  onChange: (locations: string[]) => void;
}

export const LocationSelect: React.FC<LocationSelectProps> = ({
  selectedLocations,
  onChange
}) => {
  const handleLocationChange = (e: React.ChangeEvent<HTMLSelectElement>) => {
    const values = Array.from(e.target.selectedOptions, option => option.value);
    onChange(values);
  };

  return (
    <div className="space-y-2">
      <label className="block text-sm font-semibold text-gray-700">
        Preferred Locations in North America:
      </label>
      <select
        multiple
        value={selectedLocations}
        onChange={handleLocationChange}
        className="w-full h-32 px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-blue-500 transition-colors bg-white"
      >
        {Object.entries(LOCATIONS).map(([country, cities]) => (
          <optgroup key={country} label={country}>
            {cities.map((city) => (
              <option key={city} value={city} className="py-1">
                {city}
              </option>
            ))}
          </optgroup>
        ))}
      </select>
      <p className="text-xs text-gray-500">Hold Ctrl/Cmd to select multiple locations</p>
    </div>
  );
};