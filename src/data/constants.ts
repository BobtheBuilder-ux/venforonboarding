import { PricingModel, StoreTier } from '../types';

export const BUSINESS_TYPES = [
  'Manufacturer',
  'Distributor',
  'Brand Owner',
  'Other'
];

export const PRODUCT_CATEGORIES = [
  'Food & Beverage',
  'Skincare / Wellness',
  'Home & Lifestyle',
  'Apparel',
  'Other'
];

export const TARGET_MARKETS = [
  'Afro-Caribbean Stores',
  'Independent & Ethnic Grocery Stores',
  'Regional & Mid-Sized Supermarkets',
  'Specialty & Health Food Stores',
  'Big-Box & National Chains',
  'Convenience & Discount Stores'
];

export const PRICING_MODELS: PricingModel[] = [
  {
    name: 'Model 1 - Subscription Marketing & Representation',
    value: 'Model1',
    id: 1,
    description: 'Ongoing marketing support and brand representation'
  },
  {
    name: 'Model 2 - One-Time Market Introduction',
    value: 'Model2',
    id: 2,
    description: 'Single comprehensive market entry campaign'
  },
  {
    name: 'Model 3 - Commission-Based Sales Representation',
    value: 'Model3',
    id: 3,
    description: 'Pure performance-based compensation model'
  },
  {
    name: 'Model 4 - Hybrid Model (Subscription + Commission)',
    value: 'Model4',
    id: 4,
    description: 'Combined approach with reduced fees plus commission'
  },
  {
    name: 'Model 5 - Pay-to-Play (Retail/Distributor Access)',
    value: 'Model5',
    id: 5,
    description: 'Direct access to retail and distributor networks'
  }
];

export const STORE_TIERS: StoreTier[] = [
  {
    name: 'Tier 3b – Afro-Caribbean Stores',
    value: 'Tier3b',
    description: 'Specialized ethnic market focus',
    services: [
      'Bi-monthly vendor newsletter updates',
      'Store introduction & representation calls',
      'Monthly follow-up calls with buyers',
      'Local in-store product sampling (where applicable)',
      'Inclusion in Afro-Caribbean vendor directory',
      'Basic reporting (placement + sales feedback)'
    ],
    pricing: {
      1: { monthlyMin: 50, monthlyMax: 300, oneTimeMin: 1000, oneTimeMax: 2500, commissionMin: 2, commissionMax: 5 },
      2: { monthlyMin: 50, monthlyMax: 300, oneTimeMin: 1000, oneTimeMax: 2500, commissionMin: 2, commissionMax: 5 },
      3: { monthlyMin: 0, monthlyMax: 0, oneTimeMin: 0, oneTimeMax: 0, commissionMin: 2, commissionMax: 5 },
      4: { monthlyMin: 25, monthlyMax: 150, oneTimeMin: 500, oneTimeMax: 1250, commissionMin: 2, commissionMax: 5 },
      5: { monthlyMin: 50, monthlyMax: 300, oneTimeMin: 1000, oneTimeMax: 2500, commissionMin: 2, commissionMax: 5 }
    }
  },
  {
    name: 'Tier 3a – Independent & Ethnic Grocery Stores',
    value: 'Tier3a',
    description: 'Independent and ethnic retail channels',
    services: [
      'Monthly vendor newsletter & promo features',
      'Direct outreach & representation with store managers',
      'Quarterly follow-up calls',
      'Sampling events + cultural food fairs',
      'Shelf placement support',
      'Basic marketing collateral distribution',
      'Store-level sales reporting'
    ],
    pricing: {
      1: { monthlyMin: 100, monthlyMax: 500, oneTimeMin: 2500, oneTimeMax: 5000, commissionMin: 2, commissionMax: 5 },
      2: { monthlyMin: 100, monthlyMax: 500, oneTimeMin: 2500, oneTimeMax: 5000, commissionMin: 2, commissionMax: 5 },
      3: { monthlyMin: 0, monthlyMax: 0, oneTimeMin: 0, oneTimeMax: 0, commissionMin: 2, commissionMax: 5 },
      4: { monthlyMin: 50, monthlyMax: 250, oneTimeMin: 1250, oneTimeMax: 2500, commissionMin: 2, commissionMax: 5 },
      5: { monthlyMin: 100, monthlyMax: 500, oneTimeMin: 2500, oneTimeMax: 5000, commissionMin: 2, commissionMax: 5 }
    }
  },
  {
    name: 'Tier 2 – Regional & Mid-Sized Supermarkets',
    value: 'Tier2',
    description: 'Regional supermarket chains',
    services: [
      'Bi-weekly market updates & promo newsletters',
      'Buyer meeting coordination',
      'Regular follow-up calls & account management',
      'Product sampling programs across multiple stores',
      'Support with packaging/label compliance',
      'Regional product listing assistance',
      'Monthly performance reporting'
    ],
    pricing: {
      1: { monthlyMin: 250, monthlyMax: 1500, oneTimeMin: 5000, oneTimeMax: 10000, commissionMin: 2, commissionMax: 5 },
      2: { monthlyMin: 250, monthlyMax: 1500, oneTimeMin: 5000, oneTimeMax: 10000, commissionMin: 2, commissionMax: 5 },
      3: { monthlyMin: 0, monthlyMax: 0, oneTimeMin: 0, oneTimeMax: 0, commissionMin: 2, commissionMax: 5 },
      4: { monthlyMin: 125, monthlyMax: 750, oneTimeMin: 2500, oneTimeMax: 5000, commissionMin: 2, commissionMax: 5 },
      5: { monthlyMin: 250, monthlyMax: 1500, oneTimeMin: 5000, oneTimeMax: 10000, commissionMin: 2, commissionMax: 5 }
    }
  },
  {
    name: 'Tier 4 – Specialty & Health Food Stores',
    value: 'Tier4',
    description: 'Health and specialty food retailers',
    services: [
      'Monthly wellness/organic newsletter features',
      'Outreach to specialty buyers & distributors',
      'Sampling demos in-store or at health fairs',
      'Product education workshops for store staff',
      'Quarterly follow-ups',
      'Social media exposure through OSC\'s channels',
      'Customized performance & consumer feedback reporting'
    ],
    pricing: {
      1: { monthlyMin: 200, monthlyMax: 1200, oneTimeMin: 3000, oneTimeMax: 7500, commissionMin: 2, commissionMax: 5 },
      2: { monthlyMin: 200, monthlyMax: 1200, oneTimeMin: 3000, oneTimeMax: 7500, commissionMin: 2, commissionMax: 5 },
      3: { monthlyMin: 0, monthlyMax: 0, oneTimeMin: 0, oneTimeMax: 0, commissionMin: 2, commissionMax: 5 },
      4: { monthlyMin: 100, monthlyMax: 600, oneTimeMin: 1500, oneTimeMax: 3750, commissionMin: 2, commissionMax: 5 },
      5: { monthlyMin: 200, monthlyMax: 1200, oneTimeMin: 3000, oneTimeMax: 7500, commissionMin: 2, commissionMax: 5 }
    }
  },
  {
    name: 'Tier 1 – Big-Box & National Chains',
    value: 'Tier1',
    description: 'Major national retail chains',
    services: [
      'Dedicated account manager',
      'Weekly updates + strategic newsletters',
      'Direct access to national category buyers',
      'Large-scale sampling programs',
      'Trade show & buyer event representation',
      'Compliance & certification advisory',
      'Full reporting (sales, shelf performance, ROI)',
      'Joint marketing campaigns & co-branding'
    ],
    pricing: {
      1: { monthlyMin: 1000, monthlyMax: 5000, oneTimeMin: 10000, oneTimeMax: 25000, commissionMin: 2, commissionMax: 5 },
      2: { monthlyMin: 1000, monthlyMax: 5000, oneTimeMin: 10000, oneTimeMax: 25000, commissionMin: 2, commissionMax: 5 },
      3: { monthlyMin: 0, monthlyMax: 0, oneTimeMin: 0, oneTimeMax: 0, commissionMin: 2, commissionMax: 5 },
      4: { monthlyMin: 500, monthlyMax: 2500, oneTimeMin: 5000, oneTimeMax: 12500, commissionMin: 2, commissionMax: 5 },
      5: { monthlyMin: 1000, monthlyMax: 5000, oneTimeMin: 10000, oneTimeMax: 25000, commissionMin: 2, commissionMax: 5 }
    }
  },
  {
    name: 'Tier 5 – Convenience & Discount Stores',
    value: 'Tier5',
    description: 'Convenience and discount retail',
    services: [
      'Monthly promotional newsletter updates',
      'Cold-call outreach & buyer introductions',
      'Occasional sampling promotions',
      'Low-cost packaging/label advisory',
      'Quarterly follow-up calls',
      'Local flyer distribution partnerships',
      'Basic sales performance reports'
    ],
    pricing: {
      1: { monthlyMin: 150, monthlyMax: 800, oneTimeMin: 2000, oneTimeMax: 5000, commissionMin: 2, commissionMax: 5 },
      2: { monthlyMin: 150, monthlyMax: 800, oneTimeMin: 2000, oneTimeMax: 5000, commissionMin: 2, commissionMax: 5 },
      3: { monthlyMin: 0, monthlyMax: 0, oneTimeMin: 0, oneTimeMax: 0, commissionMin: 2, commissionMax: 5 },
      4: { monthlyMin: 75, monthlyMax: 400, oneTimeMin: 1000, oneTimeMax: 2500, commissionMin: 2, commissionMax: 5 },
      5: { monthlyMin: 150, monthlyMax: 800, oneTimeMin: 2000, oneTimeMax: 5000, commissionMin: 2, commissionMax: 5 }
    }
  }
];

export const LOCATIONS = {
  Canada: [
    'Toronto, Ontario',
    'Montreal, Quebec',
    'Calgary, Alberta',
    'Ottawa, Ontario',
    'Edmonton, Alberta',
    'Mississauga, Ontario',
    'Winnipeg, Manitoba',
    'Vancouver, British Columbia',
    'Brampton, Ontario',
    'Hamilton, Ontario',
    'Quebec City, Quebec',
    'Surrey, British Columbia',
    'Laval, Quebec',
    'Halifax, Nova Scotia',
    'London, Ontario',
    'Markham, Ontario',
    'Saskatoon, Saskatchewan'
  ],
  USA: [
    'New York City, New York',
    'Los Angeles, California',
    'Chicago, Illinois',
    'Houston, Texas',
    'Phoenix, Arizona',
    'Philadelphia, Pennsylvania',
    'San Antonio, Texas',
    'San Diego, California',
    'Dallas, Texas',
    'San Jose, California',
    'Austin, Texas',
    'Jacksonville, Florida',
    'Fort Worth, Texas',
    'Columbus, Ohio',
    'Charlotte, North Carolina',
    'Indianapolis, Indiana',
    'Seattle, Washington',
    'Denver, Colorado',
    'Washington, D.C.'
  ]
};