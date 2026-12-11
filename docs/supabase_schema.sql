-- Phase 2 Supabase Blueprint for تطبيق طريقك (Tariqak Automotive Mobility)
-- Extensions
CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 1. Profiles (Customers & Providers)
CREATE TABLE public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  full_name TEXT NOT NULL,
  phone TEXT UNIQUE,
  role TEXT NOT NULL CHECK (role IN ('customer', 'provider')) DEFAULT 'customer',
  loyalty_points INTEGER NOT NULL DEFAULT 0,
  completed_orders INTEGER NOT NULL DEFAULT 0,
  saved_addresses TEXT[] NOT NULL DEFAULT '{}',
  preferred_locale TEXT NOT NULL DEFAULT 'ar',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. Customer Vehicles
CREATE TABLE public.vehicles (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  owner_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  make TEXT NOT NULL,
  model TEXT NOT NULL,
  year INTEGER NOT NULL,
  color TEXT NOT NULL,
  body_type TEXT NOT NULL DEFAULT 'سيدان',
  plate_letters TEXT NOT NULL,
  plate_numbers TEXT NOT NULL,
  odometer_km INTEGER NOT NULL DEFAULT 0,
  license_expiry TEXT,
  tire_size TEXT,
  engine_oil TEXT,
  is_default BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 3. Service Providers & Workshops
CREATE TABLE public.service_providers (
  id UUID PRIMARY KEY REFERENCES public.profiles(id) ON DELETE CASCADE,
  business_name TEXT NOT NULL,
  phone TEXT NOT NULL,
  address TEXT NOT NULL,
  location GEOGRAPHY(Point, 4326) NOT NULL,
  coverage_radius_km DOUBLE PRECISION NOT NULL DEFAULT 12.0,
  is_online BOOLEAN NOT NULL DEFAULT FALSE,
  verification_status TEXT NOT NULL CHECK (verification_status IN ('pending', 'reviewing', 'approved', 'rejected')) DEFAULT 'pending',
  rating NUMERIC(3,2) NOT NULL DEFAULT 5.00,
  review_count INTEGER NOT NULL DEFAULT 0,
  commercial_reg_url TEXT,
  logo_url TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_providers_location ON public.service_providers USING GIST(location);

-- 4. Service & SOS Requests
CREATE TABLE public.service_requests (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  display_code TEXT UNIQUE NOT NULL,
  customer_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  vehicle_id UUID REFERENCES public.vehicles(id) ON DELETE SET NULL,
  category_id TEXT NOT NULL,
  delivery_mode TEXT NOT NULL CHECK (delivery_mode IN ('mobile', 'center')) DEFAULT 'mobile',
  is_sos BOOLEAN NOT NULL DEFAULT FALSE,
  location GEOGRAPHY(Point, 4326) NOT NULL,
  district_ar TEXT NOT NULL,
  landmark_note TEXT,
  is_immediate BOOLEAN NOT NULL DEFAULT TRUE,
  scheduled_slot TEXT,
  description TEXT,
  symptoms TEXT[] DEFAULT '{}',
  photo_urls TEXT[] DEFAULT '{}',
  promo_code TEXT,
  preferred_payment TEXT NOT NULL DEFAULT 'cash',
  status TEXT NOT NULL DEFAULT 'searching',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_requests_location ON public.service_requests USING GIST(location);

-- 5. Provider Offers & Counter-Offer Negotiations
CREATE TABLE public.offers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  request_id UUID NOT NULL REFERENCES public.service_requests(id) ON DELETE CASCADE,
  provider_id UUID NOT NULL REFERENCES public.service_providers(id) ON DELETE CASCADE,
  original_price INTEGER NOT NULL,
  current_price INTEGER NOT NULL,
  eta_minutes INTEGER NOT NULL,
  warranty_days INTEGER NOT NULL DEFAULT 7,
  status TEXT NOT NULL CHECK (status IN ('pending', 'accepted', 'rejected')) DEFAULT 'pending',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE public.offer_negotiations (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  offer_id UUID NOT NULL REFERENCES public.offers(id) ON DELETE CASCADE,
  sender_role TEXT NOT NULL CHECK (sender_role IN ('customer', 'provider')),
  proposed_price INTEGER NOT NULL,
  message TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 6. Confirmed Orders, Invoices & Reviews
CREATE TABLE public.orders (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  request_id UUID UNIQUE NOT NULL REFERENCES public.service_requests(id),
  offer_id UUID NOT NULL REFERENCES public.offers(id),
  customer_id UUID REFERENCES public.profiles(id),
  provider_id UUID NOT NULL REFERENCES public.service_providers(id),
  invoice_code TEXT UNIQUE NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('accepted', 'en_route', 'in_progress', 'awaiting_payment', 'completed', 'cancelled')) DEFAULT 'accepted',
  tech_location GEOGRAPHY(Point, 4326),
  base_price INTEGER NOT NULL,
  discount_amount INTEGER NOT NULL DEFAULT 0,
  final_price INTEGER NOT NULL,
  payment_method TEXT NOT NULL,
  payment_reference TEXT,
  tip_amount INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE public.reviews (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  order_id UUID UNIQUE NOT NULL REFERENCES public.orders(id) ON DELETE CASCADE,
  customer_id UUID REFERENCES public.profiles(id),
  provider_id UUID NOT NULL REFERENCES public.service_providers(id),
  stars INTEGER NOT NULL CHECK (stars BETWEEN 1 AND 5),
  tags TEXT[] DEFAULT '{}',
  comment TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 7. Notifications, Directory Places & Promo Codes
CREATE TABLE public.notifications (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  title_ar TEXT NOT NULL,
  body_ar TEXT NOT NULL,
  type TEXT NOT NULL,
  is_read BOOLEAN NOT NULL DEFAULT FALSE,
  action_route TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE public.directory_places (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name_ar TEXT NOT NULL,
  name_en TEXT NOT NULL,
  address_ar TEXT NOT NULL,
  category TEXT NOT NULL,
  location GEOGRAPHY(Point, 4326) NOT NULL,
  phone TEXT NOT NULL,
  is_open_24 BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE public.promo_codes (
  code TEXT PRIMARY KEY,
  discount_percent INTEGER NOT NULL CHECK (discount_percent BETWEEN 1 AND 90),
  active BOOLEAN NOT NULL DEFAULT TRUE
);

-- Row-Level Security (RLS)
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.vehicles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users manage own profile" ON public.profiles FOR ALL USING (auth.uid() = id);
CREATE POLICY "Users manage own vehicles" ON public.vehicles FOR ALL USING (auth.uid() = owner_id);
CREATE POLICY "Users read own notifications" ON public.notifications FOR ALL USING (auth.uid() = user_id);
CREATE POLICY "Participants read orders" ON public.orders FOR SELECT USING (auth.uid() = customer_id OR auth.uid() = provider_id);

-- Realtime publications for live tracking, offers & notifications
ALTER PUBLICATION supabase_realtime ADD TABLE public.offers, public.offer_negotiations, public.orders, public.notifications;
