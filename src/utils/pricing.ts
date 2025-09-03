import { STORE_TIERS } from '../data/constants';

export const calculatePricing = (selectedModels: string[], selectedTiers: string[]) => {
  let monthlyMin = 0;
  let monthlyMax = 0;
  let oneTimeMin = 0;
  let oneTimeMax = 0;
  let commissionMin = 0;
  let commissionMax = 0;
  let hasCommission = false;

  if (selectedModels.length === 0 || selectedTiers.length === 0) {
    return {
      monthlyMin: 0,
      monthlyMax: 0,
      oneTimeMin: 0,
      oneTimeMax: 0,
      commissionMin: 0,
      commissionMax: 0,
      hasCommission: false
    };
  }

  selectedTiers.forEach(tierValue => {
    const tier = STORE_TIERS.find(t => t.value === tierValue);
    if (tier) {
      selectedModels.forEach(modelValue => {
        const modelId = parseInt(modelValue.replace('Model', ''));
        const pricing = tier.pricing[modelId];
        
        if (pricing) {
          monthlyMin += pricing.monthlyMin;
          monthlyMax += pricing.monthlyMax;
          oneTimeMin += pricing.oneTimeMin;
          oneTimeMax += pricing.oneTimeMax;
          
          if (modelValue === 'Model3' || modelValue === 'Model4') {
            hasCommission = true;
            if (commissionMin === 0 || pricing.commissionMin < commissionMin) {
              commissionMin = pricing.commissionMin;
            }
            if (pricing.commissionMax > commissionMax) {
              commissionMax = pricing.commissionMax;
            }
          }
        }
      });
    }
  });
  
  return {
    monthlyMin,
    monthlyMax,
    oneTimeMin,
    oneTimeMax,
    commissionMin,
    commissionMax,
    hasCommission
  };
};