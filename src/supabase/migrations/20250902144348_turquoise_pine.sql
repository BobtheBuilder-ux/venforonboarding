/*
  # Vendor Quote Management Schema

  1. New Tables
    - `vendor_quotes`
      - `id` (uuid, primary key)
      - `company` (text, required) - Company name
      - `contact` (text, required) - Contact person name
      - `email` (text, required) - Email address
      - `phone` (text) - Phone number
      - `website` (text) - Website/social media links
      - `country` (text, required) - Country of origin/production
      - `business_type` (text[]) - Array of business types
      - `business_type_other` (text) - Other business type specification
      - `product_name` (text, required) - Product name(s)
      - `product_category` (text[]) - Array of product categories
      - `product_category_other` (text) - Other product category specification
      - `target_market` (text[]) - Array of target markets
      - `capacity` (integer) - Production capacity per month
      - `lead_time` (text) - Lead time in days/weeks
      - `certifications` (text) - Product certifications
      - `selected_models` (text[]) - Array of selected pricing models
      - `selected_tiers` (text[]) - Array of selected store tiers
      - `preferred_locations` (text[]) - Array of preferred locations
      - `compliance_ready` (text) - Export compliance readiness (Yes/No)
      - `samples_available` (text) - Sample availability (Yes/No)
      - `monthly_budget` (integer) - Expected monthly budget
      - `comments` (text) - Additional comments/questions
      - `signature` (text, required) - Digital signature
      - `quote_date` (date, required) - Quote submission date
      - `status` (text) - Quote status (pending, reviewed, approved, rejected)
      - `created_at` (timestamptz) - Record creation timestamp
      - `updated_at` (timestamptz) - Record update timestamp

    - `quote_pricing_calculations`
      - `id` (uuid, primary key)
      - `quote_id` (uuid, foreign key) - Reference to vendor_quotes
      - `monthly_min` (integer) - Minimum monthly fee
      - `monthly_max` (integer) - Maximum monthly fee
      - `onetime_min` (integer) - Minimum one-time fee
      - `onetime_max` (integer) - Maximum one-time fee
      - `commission_min` (decimal) - Minimum commission rate
      - `commission_max` (decimal) - Maximum commission rate
      - `has_commission` (boolean) - Whether commission applies
      - `created_at` (timestamptz) - Record creation timestamp

  2. Security
    - Enable RLS on both tables
    - Add policies for authenticated users to manage their own quotes
    - Add policy for admin users to view all quotes

  3. Indexes
    - Add indexes on commonly queried fields for performance
    - Add composite indexes for filtering and sorting

  4. Functions
    - Add trigger function to automatically update `updated_at` timestamp
*/

-- Create vendor_quotes table
CREATE TABLE IF NOT EXISTS vendor_quotes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company text NOT NULL,
  contact text NOT NULL,
  email text NOT NULL,
  phone text,
  website text,
  country text NOT NULL,
  business_type text[] DEFAULT '{}',
  business_type_other text,
  product_name text NOT NULL,
  product_category text[] DEFAULT '{}',
  product_category_other text,
  target_market text[] DEFAULT '{}',
  capacity integer DEFAULT 0,
  lead_time text,
  certifications text,
  selected_models text[] DEFAULT '{}',
  selected_tiers text[] DEFAULT '{}',
  preferred_locations text[] DEFAULT '{}',
  compliance_ready text,
  samples_available text,
  monthly_budget integer DEFAULT 0,
  comments text,
  signature text NOT NULL,
  quote_date date NOT NULL DEFAULT CURRENT_DATE,
  status text DEFAULT 'pending' CHECK (status IN ('pending', 'reviewed', 'approved', 'rejected', 'follow_up')),
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Create quote_pricing_calculations table
CREATE TABLE IF NOT EXISTS quote_pricing_calculations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  quote_id uuid NOT NULL REFERENCES vendor_quotes(id) ON DELETE CASCADE,
  monthly_min integer DEFAULT 0,
  monthly_max integer DEFAULT 0,
  onetime_min integer DEFAULT 0,
  onetime_max integer DEFAULT 0,
  commission_min decimal(5,2) DEFAULT 0.00,
  commission_max decimal(5,2) DEFAULT 0.00,
  has_commission boolean DEFAULT false,
  created_at timestamptz DEFAULT now()
);

-- Create function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ language 'plpgsql';

-- Create trigger to automatically update updated_at
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_trigger 
    WHERE tgname = 'update_vendor_quotes_updated_at'
  ) THEN
    CREATE TRIGGER update_vendor_quotes_updated_at
      BEFORE UPDATE ON vendor_quotes
      FOR EACH ROW
      EXECUTE FUNCTION update_updated_at_column();
  END IF;
END $$;

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_vendor_quotes_email ON vendor_quotes(email);
CREATE INDEX IF NOT EXISTS idx_vendor_quotes_company ON vendor_quotes(company);
CREATE INDEX IF NOT EXISTS idx_vendor_quotes_status ON vendor_quotes(status);
CREATE INDEX IF NOT EXISTS idx_vendor_quotes_created_at ON vendor_quotes(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_vendor_quotes_quote_date ON vendor_quotes(quote_date DESC);
CREATE INDEX IF NOT EXISTS idx_vendor_quotes_country ON vendor_quotes(country);
CREATE INDEX IF NOT EXISTS idx_quote_pricing_quote_id ON quote_pricing_calculations(quote_id);

-- Enable Row Level Security
ALTER TABLE vendor_quotes ENABLE ROW LEVEL SECURITY;
ALTER TABLE quote_pricing_calculations ENABLE ROW LEVEL SECURITY;

-- Create policies for vendor_quotes table
CREATE POLICY "Users can view their own quotes"
  ON vendor_quotes
  FOR SELECT
  TO authenticated
  USING (auth.uid()::text = id::text OR auth.jwt() ->> 'role' = 'admin');

CREATE POLICY "Users can insert their own quotes"
  ON vendor_quotes
  FOR INSERT
  TO authenticated
  WITH CHECK (true);

CREATE POLICY "Users can update their own quotes"
  ON vendor_quotes
  FOR UPDATE
  TO authenticated
  USING (auth.uid()::text = id::text OR auth.jwt() ->> 'role' = 'admin')
  WITH CHECK (auth.uid()::text = id::text OR auth.jwt() ->> 'role' = 'admin');

CREATE POLICY "Admins can delete quotes"
  ON vendor_quotes
  FOR DELETE
  TO authenticated
  USING (auth.jwt() ->> 'role' = 'admin');

-- Create policies for quote_pricing_calculations table
CREATE POLICY "Users can view pricing for their quotes"
  ON quote_pricing_calculations
  FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM vendor_quotes 
      WHERE vendor_quotes.id = quote_pricing_calculations.quote_id 
      AND (auth.uid()::text = vendor_quotes.id::text OR auth.jwt() ->> 'role' = 'admin')
    )
  );

CREATE POLICY "Users can insert pricing for their quotes"
  ON quote_pricing_calculations
  FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM vendor_quotes 
      WHERE vendor_quotes.id = quote_pricing_calculations.quote_id 
      AND (auth.uid()::text = vendor_quotes.id::text OR auth.jwt() ->> 'role' = 'admin')
    )
  );

CREATE POLICY "Users can update pricing for their quotes"
  ON quote_pricing_calculations
  FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM vendor_quotes 
      WHERE vendor_quotes.id = quote_pricing_calculations.quote_id 
      AND (auth.uid()::text = vendor_quotes.id::text OR auth.jwt() ->> 'role' = 'admin')
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM vendor_quotes 
      WHERE vendor_quotes.id = quote_pricing_calculations.quote_id 
      AND (auth.uid()::text = vendor_quotes.id::text OR auth.jwt() ->> 'role' = 'admin')
    )
  );

CREATE POLICY "Admins can delete pricing calculations"
  ON quote_pricing_calculations
  FOR DELETE
  TO authenticated
  USING (auth.jwt() ->> 'role' = 'admin');

-- Create a view for easy quote management with pricing
CREATE OR REPLACE VIEW vendor_quotes_with_pricing AS
SELECT 
  vq.*,
  qpc.monthly_min,
  qpc.monthly_max,
  qpc.onetime_min,
  qpc.onetime_max,
  qpc.commission_min,
  qpc.commission_max,
  qpc.has_commission
FROM vendor_quotes vq
LEFT JOIN quote_pricing_calculations qpc ON vq.id = qpc.quote_id;

-- Grant necessary permissions on the view
GRANT SELECT ON vendor_quotes_with_pricing TO authenticated;