/*
  # Comprehensive Database Schema for OneShopCentrale Form
  
  This migration creates a normalized, comprehensive database schema that:
  1. Normalizes existing data into proper lookup tables
  2. Enhances vendor and application management
  3. Adds document management system
  4. Implements audit trails and status tracking
  5. Creates pricing model configuration tables
  6. Adds communication tracking
  7. Follows database normalization principles (3NF)
  8. Maintains compatibility with Supabase features
*/

-- =====================================================
-- 1. LOOKUP TABLES (Normalization)
-- =====================================================

-- Business Types lookup table
CREATE TABLE IF NOT EXISTS business_types (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL UNIQUE,
  description text,
  is_active boolean DEFAULT true,
  sort_order integer DEFAULT 0,
  created_at timestamptz DEFAULT now()
);

-- Product Categories lookup table
CREATE TABLE IF NOT EXISTS product_categories (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL UNIQUE,
  description text,
  is_active boolean DEFAULT true,
  sort_order integer DEFAULT 0,
  created_at timestamptz DEFAULT now()
);

-- Target Markets lookup table
CREATE TABLE IF NOT EXISTS target_markets (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL UNIQUE,
  description text,
  is_active boolean DEFAULT true,
  sort_order integer DEFAULT 0,
  created_at timestamptz DEFAULT now()
);

-- Countries lookup table
CREATE TABLE IF NOT EXISTS countries (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL UNIQUE,
  code text UNIQUE, -- ISO country code
  is_active boolean DEFAULT true,
  created_at timestamptz DEFAULT now()
);

-- Locations lookup table (cities within countries)
CREATE TABLE IF NOT EXISTS locations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  country_id uuid NOT NULL REFERENCES countries(id) ON DELETE CASCADE,
  city text NOT NULL,
  state_province text,
  is_active boolean DEFAULT true,
  created_at timestamptz DEFAULT now(),
  UNIQUE(country_id, city, state_province)
);

-- =====================================================
-- 2. PRICING MODEL CONFIGURATION TABLES
-- =====================================================

-- Pricing Models configuration
CREATE TABLE IF NOT EXISTS pricing_models (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  model_id integer NOT NULL UNIQUE,
  name text NOT NULL,
  value text NOT NULL UNIQUE,
  description text,
  is_active boolean DEFAULT true,
  sort_order integer DEFAULT 0,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Store Tiers configuration
CREATE TABLE IF NOT EXISTS store_tiers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL UNIQUE,
  value text NOT NULL UNIQUE,
  description text,
  services jsonb DEFAULT '[]'::jsonb,
  is_active boolean DEFAULT true,
  sort_order integer DEFAULT 0,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Pricing Configuration (junction table for models and tiers)
CREATE TABLE IF NOT EXISTS pricing_configurations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  pricing_model_id uuid NOT NULL REFERENCES pricing_models(id) ON DELETE CASCADE,
  store_tier_id uuid NOT NULL REFERENCES store_tiers(id) ON DELETE CASCADE,
  monthly_min integer DEFAULT 0,
  monthly_max integer DEFAULT 0,
  onetime_min integer DEFAULT 0,
  onetime_max integer DEFAULT 0,
  commission_min decimal(5,2) DEFAULT 0.00,
  commission_max decimal(5,2) DEFAULT 0.00,
  is_active boolean DEFAULT true,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now(),
  UNIQUE(pricing_model_id, store_tier_id)
);

-- =====================================================
-- 3. ENHANCED VENDOR MANAGEMENT TABLES
-- =====================================================

-- Vendors table (normalized from vendor_quotes)
CREATE TABLE IF NOT EXISTS vendors (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_name text NOT NULL,
  contact_person text NOT NULL,
  email text NOT NULL,
  phone text,
  website text,
  country_id uuid REFERENCES countries(id),
  business_type_other text,
  product_name text NOT NULL,
  product_category_other text,
  capacity integer DEFAULT 0,
  lead_time text,
  certifications text,
  compliance_ready boolean DEFAULT false,
  samples_available boolean DEFAULT false,
  monthly_budget integer DEFAULT 0,
  comments text,
  status text DEFAULT 'active' CHECK (status IN ('active', 'inactive', 'suspended', 'pending_approval')),
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Vendor Business Types (many-to-many relationship)
CREATE TABLE IF NOT EXISTS vendor_business_types (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  vendor_id uuid NOT NULL REFERENCES vendors(id) ON DELETE CASCADE,
  business_type_id uuid NOT NULL REFERENCES business_types(id) ON DELETE CASCADE,
  created_at timestamptz DEFAULT now(),
  UNIQUE(vendor_id, business_type_id)
);

-- Vendor Product Categories (many-to-many relationship)
CREATE TABLE IF NOT EXISTS vendor_product_categories (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  vendor_id uuid NOT NULL REFERENCES vendors(id) ON DELETE CASCADE,
  product_category_id uuid NOT NULL REFERENCES product_categories(id) ON DELETE CASCADE,
  created_at timestamptz DEFAULT now(),
  UNIQUE(vendor_id, product_category_id)
);

-- Vendor Target Markets (many-to-many relationship)
CREATE TABLE IF NOT EXISTS vendor_target_markets (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  vendor_id uuid NOT NULL REFERENCES vendors(id) ON DELETE CASCADE,
  target_market_id uuid NOT NULL REFERENCES target_markets(id) ON DELETE CASCADE,
  created_at timestamptz DEFAULT now(),
  UNIQUE(vendor_id, target_market_id)
);

-- Vendor Preferred Locations (many-to-many relationship)
CREATE TABLE IF NOT EXISTS vendor_preferred_locations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  vendor_id uuid NOT NULL REFERENCES vendors(id) ON DELETE CASCADE,
  location_id uuid NOT NULL REFERENCES locations(id) ON DELETE CASCADE,
  created_at timestamptz DEFAULT now(),
  UNIQUE(vendor_id, location_id)
);

-- =====================================================
-- 4. ENHANCED QUOTE MANAGEMENT
-- =====================================================

-- Enhanced Quotes table
CREATE TABLE IF NOT EXISTS quotes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  vendor_id uuid NOT NULL REFERENCES vendors(id) ON DELETE CASCADE,
  quote_number text UNIQUE, -- Auto-generated quote number
  signature text NOT NULL,
  quote_date date NOT NULL DEFAULT CURRENT_DATE,
  status text DEFAULT 'pending' CHECK (status IN ('pending', 'reviewed', 'approved', 'rejected', 'follow_up', 'expired')),
  expires_at timestamptz,
  reviewed_by uuid, -- Reference to admin user
  reviewed_at timestamptz,
  approval_notes text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Quote Pricing Models (many-to-many relationship)
CREATE TABLE IF NOT EXISTS quote_pricing_models (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  quote_id uuid NOT NULL REFERENCES quotes(id) ON DELETE CASCADE,
  pricing_model_id uuid NOT NULL REFERENCES pricing_models(id) ON DELETE CASCADE,
  created_at timestamptz DEFAULT now(),
  UNIQUE(quote_id, pricing_model_id)
);

-- Quote Store Tiers (many-to-many relationship)
CREATE TABLE IF NOT EXISTS quote_store_tiers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  quote_id uuid NOT NULL REFERENCES quotes(id) ON DELETE CASCADE,
  store_tier_id uuid NOT NULL REFERENCES store_tiers(id) ON DELETE CASCADE,
  created_at timestamptz DEFAULT now(),
  UNIQUE(quote_id, store_tier_id)
);

-- Quote Pricing Calculations (enhanced from existing table)
CREATE TABLE IF NOT EXISTS quote_pricing_calculations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  quote_id uuid NOT NULL REFERENCES quotes(id) ON DELETE CASCADE,
  pricing_model_id uuid NOT NULL REFERENCES pricing_models(id) ON DELETE CASCADE,
  store_tier_id uuid NOT NULL REFERENCES store_tiers(id) ON DELETE CASCADE,
  monthly_min integer DEFAULT 0,
  monthly_max integer DEFAULT 0,
  onetime_min integer DEFAULT 0,
  onetime_max integer DEFAULT 0,
  commission_min decimal(5,2) DEFAULT 0.00,
  commission_max decimal(5,2) DEFAULT 0.00,
  has_commission boolean DEFAULT false,
  calculated_at timestamptz DEFAULT now(),
  UNIQUE(quote_id, pricing_model_id, store_tier_id)
);

-- =====================================================
-- 5. DOCUMENT MANAGEMENT SYSTEM
-- =====================================================

-- Document Types lookup
CREATE TABLE IF NOT EXISTS document_types (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL UNIQUE,
  description text,
  is_required boolean DEFAULT false,
  allowed_extensions text[] DEFAULT '{}',
  max_file_size_mb integer DEFAULT 10,
  is_active boolean DEFAULT true,
  created_at timestamptz DEFAULT now()
);

-- Documents table
CREATE TABLE IF NOT EXISTS documents (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  vendor_id uuid REFERENCES vendors(id) ON DELETE CASCADE,
  quote_id uuid REFERENCES quotes(id) ON DELETE CASCADE,
  document_type_id uuid NOT NULL REFERENCES document_types(id),
  original_filename text NOT NULL,
  stored_filename text NOT NULL,
  file_path text NOT NULL,
  file_size_bytes bigint NOT NULL,
  mime_type text NOT NULL,
  checksum text, -- For file integrity verification
  upload_status text DEFAULT 'pending' CHECK (upload_status IN ('pending', 'uploaded', 'failed', 'deleted')),
  uploaded_by uuid, -- Reference to user who uploaded
  uploaded_at timestamptz DEFAULT now(),
  deleted_at timestamptz,
  created_at timestamptz DEFAULT now(),
  CONSTRAINT documents_vendor_or_quote_check CHECK (
    (vendor_id IS NOT NULL AND quote_id IS NULL) OR 
    (vendor_id IS NULL AND quote_id IS NOT NULL)
  )
);

-- =====================================================
-- 6. AUDIT TRAIL AND STATUS TRACKING
-- =====================================================

-- Status History for tracking changes
CREATE TABLE IF NOT EXISTS status_history (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  entity_type text NOT NULL CHECK (entity_type IN ('vendor', 'quote', 'document')),
  entity_id uuid NOT NULL,
  old_status text,
  new_status text NOT NULL,
  changed_by uuid, -- Reference to user who made the change
  change_reason text,
  metadata jsonb DEFAULT '{}'::jsonb,
  created_at timestamptz DEFAULT now()
);

-- Audit Log for tracking all changes
CREATE TABLE IF NOT EXISTS audit_log (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  table_name text NOT NULL,
  record_id uuid NOT NULL,
  operation text NOT NULL CHECK (operation IN ('INSERT', 'UPDATE', 'DELETE')),
  old_values jsonb,
  new_values jsonb,
  changed_by uuid,
  user_agent text,
  ip_address inet,
  created_at timestamptz DEFAULT now()
);

-- =====================================================
-- 7. COMMUNICATION AND NOTIFICATION TRACKING
-- =====================================================

-- Communication Types
CREATE TABLE IF NOT EXISTS communication_types (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL UNIQUE,
  description text,
  is_active boolean DEFAULT true,
  created_at timestamptz DEFAULT now()
);

-- Communications log
CREATE TABLE IF NOT EXISTS communications (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  vendor_id uuid REFERENCES vendors(id) ON DELETE CASCADE,
  quote_id uuid REFERENCES quotes(id) ON DELETE CASCADE,
  communication_type_id uuid NOT NULL REFERENCES communication_types(id),
  subject text,
  content text,
  direction text NOT NULL CHECK (direction IN ('inbound', 'outbound')),
  status text DEFAULT 'sent' CHECK (status IN ('draft', 'sent', 'delivered', 'read', 'failed')),
  sent_by uuid,
  sent_to text[], -- Array of email addresses
  sent_at timestamptz,
  metadata jsonb DEFAULT '{}'::jsonb,
  created_at timestamptz DEFAULT now()
);

-- Notifications
CREATE TABLE IF NOT EXISTS notifications (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL,
  title text NOT NULL,
  message text NOT NULL,
  type text DEFAULT 'info' CHECK (type IN ('info', 'success', 'warning', 'error')),
  entity_type text CHECK (entity_type IN ('vendor', 'quote', 'document', 'communication')),
  entity_id uuid,
  is_read boolean DEFAULT false,
  read_at timestamptz,
  expires_at timestamptz,
  metadata jsonb DEFAULT '{}'::jsonb,
  created_at timestamptz DEFAULT now()
);

-- =====================================================
-- 8. HELPER FUNCTIONS AND TRIGGERS
-- =====================================================

-- Function to generate quote numbers
CREATE OR REPLACE FUNCTION generate_quote_number()
RETURNS text AS $$
DECLARE
  year_part text;
  sequence_part text;
  quote_number text;
BEGIN
  year_part := EXTRACT(YEAR FROM CURRENT_DATE)::text;
  
  -- Get next sequence number for the year
  SELECT LPAD((COUNT(*) + 1)::text, 4, '0')
  INTO sequence_part
  FROM quotes
  WHERE EXTRACT(YEAR FROM created_at) = EXTRACT(YEAR FROM CURRENT_DATE);
  
  quote_number := 'QT-' || year_part || '-' || sequence_part;
  
  RETURN quote_number;
END;
$$ LANGUAGE plpgsql;

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Function to log status changes
CREATE OR REPLACE FUNCTION log_status_change()
RETURNS TRIGGER AS $$
BEGIN
  IF OLD.status IS DISTINCT FROM NEW.status THEN
    INSERT INTO status_history (entity_type, entity_id, old_status, new_status, changed_by)
    VALUES (
      TG_TABLE_NAME::text,
      NEW.id,
      OLD.status,
      NEW.status,
      auth.uid()
    );
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Function to create audit log entries
CREATE OR REPLACE FUNCTION create_audit_log()
RETURNS TRIGGER AS $$
BEGIN
  IF TG_OP = 'DELETE' THEN
    INSERT INTO audit_log (table_name, record_id, operation, old_values, changed_by)
    VALUES (TG_TABLE_NAME, OLD.id, TG_OP, to_jsonb(OLD), auth.uid());
    RETURN OLD;
  ELSIF TG_OP = 'UPDATE' THEN
    INSERT INTO audit_log (table_name, record_id, operation, old_values, new_values, changed_by)
    VALUES (TG_TABLE_NAME, NEW.id, TG_OP, to_jsonb(OLD), to_jsonb(NEW), auth.uid());
    RETURN NEW;
  ELSIF TG_OP = 'INSERT' THEN
    INSERT INTO audit_log (table_name, record_id, operation, new_values, changed_by)
    VALUES (TG_TABLE_NAME, NEW.id, TG_OP, to_jsonb(NEW), auth.uid());
    RETURN NEW;
  END IF;
  RETURN NULL;
END;
$$ LANGUAGE plpgsql;

-- =====================================================
-- 9. TRIGGERS
-- =====================================================

-- Updated_at triggers
CREATE TRIGGER update_vendors_updated_at
  BEFORE UPDATE ON vendors
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_quotes_updated_at
  BEFORE UPDATE ON quotes
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_pricing_models_updated_at
  BEFORE UPDATE ON pricing_models
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_store_tiers_updated_at
  BEFORE UPDATE ON store_tiers
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_pricing_configurations_updated_at
  BEFORE UPDATE ON pricing_configurations
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- Function to set quote number on insert
CREATE OR REPLACE FUNCTION set_quote_number()
RETURNS TRIGGER AS $$
BEGIN
  IF NEW.quote_number IS NULL THEN
    NEW.quote_number = generate_quote_number();
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Quote number generation trigger
CREATE TRIGGER generate_quote_number_trigger
  BEFORE INSERT ON quotes
  FOR EACH ROW
  EXECUTE FUNCTION set_quote_number();

-- Status change logging triggers
CREATE TRIGGER log_vendor_status_changes
  AFTER UPDATE ON vendors
  FOR EACH ROW
  EXECUTE FUNCTION log_status_change();

CREATE TRIGGER log_quote_status_changes
  AFTER UPDATE ON quotes
  FOR EACH ROW
  EXECUTE FUNCTION log_status_change();

-- Audit logging triggers
CREATE TRIGGER audit_vendors
  AFTER INSERT OR UPDATE OR DELETE ON vendors
  FOR EACH ROW
  EXECUTE FUNCTION create_audit_log();

CREATE TRIGGER audit_quotes
  AFTER INSERT OR UPDATE OR DELETE ON quotes
  FOR EACH ROW
  EXECUTE FUNCTION create_audit_log();

CREATE TRIGGER audit_documents
  AFTER INSERT OR UPDATE OR DELETE ON documents
  FOR EACH ROW
  EXECUTE FUNCTION create_audit_log();

-- =====================================================
-- 10. INDEXES FOR PERFORMANCE
-- =====================================================

-- Vendors indexes
CREATE INDEX IF NOT EXISTS idx_vendors_email ON vendors(email);
CREATE INDEX IF NOT EXISTS idx_vendors_company_name ON vendors(company_name);
CREATE INDEX IF NOT EXISTS idx_vendors_status ON vendors(status);
CREATE INDEX IF NOT EXISTS idx_vendors_country_id ON vendors(country_id);
CREATE INDEX IF NOT EXISTS idx_vendors_created_at ON vendors(created_at DESC);

-- Quotes indexes
CREATE INDEX IF NOT EXISTS idx_quotes_vendor_id ON quotes(vendor_id);
CREATE INDEX IF NOT EXISTS idx_quotes_quote_number ON quotes(quote_number);
CREATE INDEX IF NOT EXISTS idx_quotes_status ON quotes(status);
CREATE INDEX IF NOT EXISTS idx_quotes_quote_date ON quotes(quote_date DESC);
CREATE INDEX IF NOT EXISTS idx_quotes_created_at ON quotes(created_at DESC);

-- Documents indexes
CREATE INDEX IF NOT EXISTS idx_documents_vendor_id ON documents(vendor_id);
CREATE INDEX IF NOT EXISTS idx_documents_quote_id ON documents(quote_id);
CREATE INDEX IF NOT EXISTS idx_documents_document_type_id ON documents(document_type_id);
CREATE INDEX IF NOT EXISTS idx_documents_upload_status ON documents(upload_status);

-- Junction table indexes
CREATE INDEX IF NOT EXISTS idx_vendor_business_types_vendor_id ON vendor_business_types(vendor_id);
CREATE INDEX IF NOT EXISTS idx_vendor_product_categories_vendor_id ON vendor_product_categories(vendor_id);
CREATE INDEX IF NOT EXISTS idx_vendor_target_markets_vendor_id ON vendor_target_markets(vendor_id);
CREATE INDEX IF NOT EXISTS idx_vendor_preferred_locations_vendor_id ON vendor_preferred_locations(vendor_id);

-- Audit and status tracking indexes
CREATE INDEX IF NOT EXISTS idx_status_history_entity ON status_history(entity_type, entity_id);
CREATE INDEX IF NOT EXISTS idx_status_history_created_at ON status_history(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_audit_log_table_record ON audit_log(table_name, record_id);
CREATE INDEX IF NOT EXISTS idx_audit_log_created_at ON audit_log(created_at DESC);

-- Communication indexes
CREATE INDEX IF NOT EXISTS idx_communications_vendor_id ON communications(vendor_id);
CREATE INDEX IF NOT EXISTS idx_communications_quote_id ON communications(quote_id);
CREATE INDEX IF NOT EXISTS idx_notifications_user_id ON notifications(user_id);
CREATE INDEX IF NOT EXISTS idx_notifications_is_read ON notifications(is_read);

-- =====================================================
-- 11. ROW LEVEL SECURITY POLICIES
-- =====================================================

-- Enable RLS on all tables
ALTER TABLE business_types ENABLE ROW LEVEL SECURITY;
ALTER TABLE product_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE target_markets ENABLE ROW LEVEL SECURITY;
ALTER TABLE countries ENABLE ROW LEVEL SECURITY;
ALTER TABLE locations ENABLE ROW LEVEL SECURITY;
ALTER TABLE pricing_models ENABLE ROW LEVEL SECURITY;
ALTER TABLE store_tiers ENABLE ROW LEVEL SECURITY;
ALTER TABLE pricing_configurations ENABLE ROW LEVEL SECURITY;
ALTER TABLE vendors ENABLE ROW LEVEL SECURITY;
ALTER TABLE vendor_business_types ENABLE ROW LEVEL SECURITY;
ALTER TABLE vendor_product_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE vendor_target_markets ENABLE ROW LEVEL SECURITY;
ALTER TABLE vendor_preferred_locations ENABLE ROW LEVEL SECURITY;
ALTER TABLE quotes ENABLE ROW LEVEL SECURITY;
ALTER TABLE quote_pricing_models ENABLE ROW LEVEL SECURITY;
ALTER TABLE quote_store_tiers ENABLE ROW LEVEL SECURITY;
ALTER TABLE quote_pricing_calculations ENABLE ROW LEVEL SECURITY;
ALTER TABLE document_types ENABLE ROW LEVEL SECURITY;
ALTER TABLE documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE status_history ENABLE ROW LEVEL SECURITY;
ALTER TABLE audit_log ENABLE ROW LEVEL SECURITY;
ALTER TABLE communication_types ENABLE ROW LEVEL SECURITY;
ALTER TABLE communications ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;

-- Lookup tables - readable by all authenticated users
CREATE POLICY "Lookup tables readable by authenticated users" ON business_types FOR SELECT TO authenticated USING (true);
CREATE POLICY "Lookup tables readable by authenticated users" ON product_categories FOR SELECT TO authenticated USING (true);
CREATE POLICY "Lookup tables readable by authenticated users" ON target_markets FOR SELECT TO authenticated USING (true);
CREATE POLICY "Lookup tables readable by authenticated users" ON countries FOR SELECT TO authenticated USING (true);
CREATE POLICY "Lookup tables readable by authenticated users" ON locations FOR SELECT TO authenticated USING (true);
CREATE POLICY "Lookup tables readable by authenticated users" ON pricing_models FOR SELECT TO authenticated USING (true);
CREATE POLICY "Lookup tables readable by authenticated users" ON store_tiers FOR SELECT TO authenticated USING (true);
CREATE POLICY "Lookup tables readable by authenticated users" ON pricing_configurations FOR SELECT TO authenticated USING (true);
CREATE POLICY "Lookup tables readable by authenticated users" ON document_types FOR SELECT TO authenticated USING (true);
CREATE POLICY "Lookup tables readable by authenticated users" ON communication_types FOR SELECT TO authenticated USING (true);

-- Vendors policies
CREATE POLICY "Users can view their own vendor data" ON vendors FOR SELECT TO authenticated USING (auth.uid()::text = id::text OR auth.jwt() ->> 'role' = 'admin');
CREATE POLICY "Users can insert vendor data" ON vendors FOR INSERT TO authenticated WITH CHECK (true);
CREATE POLICY "Users can update their own vendor data" ON vendors FOR UPDATE TO authenticated USING (auth.uid()::text = id::text OR auth.jwt() ->> 'role' = 'admin');
CREATE POLICY "Admins can delete vendors" ON vendors FOR DELETE TO authenticated USING (auth.jwt() ->> 'role' = 'admin');

-- Quotes policies
CREATE POLICY "Users can view quotes for their vendors" ON quotes FOR SELECT TO authenticated USING (
  EXISTS (SELECT 1 FROM vendors WHERE vendors.id = quotes.vendor_id AND (auth.uid()::text = vendors.id::text OR auth.jwt() ->> 'role' = 'admin'))
);
CREATE POLICY "Users can insert quotes for their vendors" ON quotes FOR INSERT TO authenticated WITH CHECK (
  EXISTS (SELECT 1 FROM vendors WHERE vendors.id = quotes.vendor_id AND auth.uid()::text = vendors.id::text)
);
CREATE POLICY "Users can update quotes for their vendors" ON quotes FOR UPDATE TO authenticated USING (
  EXISTS (SELECT 1 FROM vendors WHERE vendors.id = quotes.vendor_id AND (auth.uid()::text = vendors.id::text OR auth.jwt() ->> 'role' = 'admin'))
);

-- Documents policies
CREATE POLICY "Users can view documents for their vendors/quotes" ON documents FOR SELECT TO authenticated USING (
  (vendor_id IS NOT NULL AND EXISTS (SELECT 1 FROM vendors WHERE vendors.id = documents.vendor_id AND (auth.uid()::text = vendors.id::text OR auth.jwt() ->> 'role' = 'admin'))) OR
  (quote_id IS NOT NULL AND EXISTS (SELECT 1 FROM quotes q JOIN vendors v ON v.id = q.vendor_id WHERE q.id = documents.quote_id AND (auth.uid()::text = v.id::text OR auth.jwt() ->> 'role' = 'admin')))
);

-- Notifications policies
CREATE POLICY "Users can view their own notifications" ON notifications FOR SELECT TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "Users can update their own notifications" ON notifications FOR UPDATE TO authenticated USING (auth.uid() = user_id);

-- Admin-only policies for audit and status tracking
CREATE POLICY "Admins can view status history" ON status_history FOR SELECT TO authenticated USING (auth.jwt() ->> 'role' = 'admin');
CREATE POLICY "Admins can view audit log" ON audit_log FOR SELECT TO authenticated USING (auth.jwt() ->> 'role' = 'admin');

-- =====================================================
-- 12. INITIAL DATA POPULATION
-- =====================================================

-- Insert business types
INSERT INTO business_types (name, sort_order) VALUES
('Manufacturer', 1),
('Distributor', 2),
('Brand Owner', 3),
('Other', 4)
ON CONFLICT (name) DO NOTHING;

-- Insert product categories
INSERT INTO product_categories (name, sort_order) VALUES
('Food & Beverage', 1),
('Skincare / Wellness', 2),
('Home & Lifestyle', 3),
('Apparel', 4),
('Other', 5)
ON CONFLICT (name) DO NOTHING;

-- Insert target markets
INSERT INTO target_markets (name, sort_order) VALUES
('Afro-Caribbean Stores', 1),
('Independent & Ethnic Grocery Stores', 2),
('Regional & Mid-Sized Supermarkets', 3),
('Specialty & Health Food Stores', 4),
('Big-Box & National Chains', 5),
('Convenience & Discount Stores', 6)
ON CONFLICT (name) DO NOTHING;

-- Insert countries
INSERT INTO countries (name, code) VALUES
('Canada', 'CA'),
('United States', 'US')
ON CONFLICT (name) DO NOTHING;

-- Insert pricing models
INSERT INTO pricing_models (model_id, name, value, description, sort_order) VALUES
(1, 'Model 1 - Subscription Marketing & Representation', 'Model1', 'Ongoing marketing support and brand representation', 1),
(2, 'Model 2 - One-Time Market Introduction', 'Model2', 'Single comprehensive market entry campaign', 2),
(3, 'Model 3 - Commission-Based Sales Representation', 'Model3', 'Pure performance-based compensation model', 3),
(4, 'Model 4 - Hybrid Model (Subscription + Commission)', 'Model4', 'Combined approach with reduced fees plus commission', 4),
(5, 'Model 5 - Pay-to-Play (Retail/Distributor Access)', 'Model5', 'Direct access to retail and distributor networks', 5)
ON CONFLICT (model_id) DO NOTHING;

-- Insert document types
INSERT INTO document_types (name, description, is_required, allowed_extensions, max_file_size_mb) VALUES
('Product Catalog', 'Product catalog or brochure', false, ARRAY['pdf', 'doc', 'docx'], 10),
('Certifications', 'Product certifications and compliance documents', false, ARRAY['pdf', 'jpg', 'jpeg', 'png'], 5),
('Business License', 'Business registration and licensing documents', true, ARRAY['pdf', 'jpg', 'jpeg', 'png'], 5),
('Product Images', 'High-quality product images', false, ARRAY['jpg', 'jpeg', 'png', 'webp'], 5),
('Insurance Certificate', 'Liability insurance documentation', false, ARRAY['pdf'], 5),
('Financial Statements', 'Company financial documentation', false, ARRAY['pdf', 'xls', 'xlsx'], 10)
ON CONFLICT (name) DO NOTHING;

-- Insert communication types
INSERT INTO communication_types (name, description) VALUES
('Email', 'Email communication'),
('Phone Call', 'Phone conversation'),
('Meeting', 'In-person or virtual meeting'),
('System Notification', 'Automated system notification')
ON CONFLICT (name) DO NOTHING;

-- =====================================================
-- 13. USEFUL VIEWS
-- =====================================================

-- Comprehensive vendor view with all related data
CREATE OR REPLACE VIEW vendor_details AS
SELECT 
  v.*,
  c.name as country_name,
  c.code as country_code,
  array_agg(DISTINCT bt.name) FILTER (WHERE bt.name IS NOT NULL) as business_types,
  array_agg(DISTINCT pc.name) FILTER (WHERE pc.name IS NOT NULL) as product_categories,
  array_agg(DISTINCT tm.name) FILTER (WHERE tm.name IS NOT NULL) as target_markets,
  array_agg(DISTINCT (l.city || CASE WHEN l.state_province IS NOT NULL THEN ', ' || l.state_province ELSE '' END)) FILTER (WHERE l.city IS NOT NULL) as preferred_locations
FROM vendors v
LEFT JOIN countries c ON v.country_id = c.id
LEFT JOIN vendor_business_types vbt ON v.id = vbt.vendor_id
LEFT JOIN business_types bt ON vbt.business_type_id = bt.id
LEFT JOIN vendor_product_categories vpc ON v.id = vpc.vendor_id
LEFT JOIN product_categories pc ON vpc.product_category_id = pc.id
LEFT JOIN vendor_target_markets vtm ON v.id = vtm.vendor_id
LEFT JOIN target_markets tm ON vtm.target_market_id = tm.id
LEFT JOIN vendor_preferred_locations vpl ON v.id = vpl.vendor_id
LEFT JOIN locations l ON vpl.location_id = l.id
GROUP BY v.id, c.name, c.code;

-- Quote summary view with pricing calculations
CREATE OR REPLACE VIEW quote_summary AS
SELECT 
  q.*,
  v.company_name,
  v.contact_person,
  v.email,
  array_agg(DISTINCT pm.name) FILTER (WHERE pm.name IS NOT NULL) as selected_pricing_models,
  array_agg(DISTINCT st.name) FILTER (WHERE st.name IS NOT NULL) as selected_store_tiers,
  COALESCE(SUM(qpc.monthly_min), 0) as total_monthly_min,
  COALESCE(SUM(qpc.monthly_max), 0) as total_monthly_max,
  COALESCE(SUM(qpc.onetime_min), 0) as total_onetime_min,
  COALESCE(SUM(qpc.onetime_max), 0) as total_onetime_max,
  COALESCE(AVG(qpc.commission_min), 0) as avg_commission_min,
  COALESCE(AVG(qpc.commission_max), 0) as avg_commission_max
FROM quotes q
JOIN vendors v ON q.vendor_id = v.id
LEFT JOIN quote_pricing_models qpm ON q.id = qpm.quote_id
LEFT JOIN pricing_models pm ON qpm.pricing_model_id = pm.id
LEFT JOIN quote_store_tiers qst ON q.id = qst.quote_id
LEFT JOIN store_tiers st ON qst.store_tier_id = st.id
LEFT JOIN quote_pricing_calculations qpc ON q.id = qpc.quote_id
GROUP BY q.id, v.company_name, v.contact_person, v.email;

-- Grant permissions on views
GRANT SELECT ON vendor_details TO authenticated;
GRANT SELECT ON quote_summary TO authenticated;

-- =====================================================
-- MIGRATION COMPLETE
-- =====================================================

-- Add comment to track migration
COMMENT ON SCHEMA public IS 'OneShopCentrale comprehensive database schema - normalized and feature-complete';