/*
  # Footora E-commerce Database Schema

  ## Overview
  Creates the complete database structure for Footora shoe store e-commerce platform.

  ## Tables Created

  ### 1. products
  - `id` (uuid, primary key) - Unique product identifier
  - `name` (text) - Product name
  - `description` (text) - Product description
  - `price` (decimal) - Product price
  - `image_url` (text) - Product image URL
  - `category` (text) - Shoe category (deportivos, casuales, formales, botas)
  - `sizes` (text array) - Available sizes
  - `stock` (integer) - Available stock quantity
  - `created_at` (timestamptz) - Creation timestamp

  ### 2. orders
  - `id` (uuid, primary key) - Unique order identifier
  - `customer_name` (text) - Customer full name
  - `customer_email` (text) - Customer email
  - `customer_phone` (text) - Customer phone number
  - `shipping_address` (text) - Delivery address
  - `total_amount` (decimal) - Total order amount
  - `status` (text) - Order status (pending, confirmed, shipped, delivered)
  - `created_at` (timestamptz) - Order creation timestamp

  ### 3. order_items
  - `id` (uuid, primary key) - Unique order item identifier
  - `order_id` (uuid, foreign key) - Reference to orders table
  - `product_id` (uuid, foreign key) - Reference to products table
  - `quantity` (integer) - Quantity ordered
  - `size` (text) - Selected shoe size
  - `price` (decimal) - Price at time of order
  - `created_at` (timestamptz) - Creation timestamp

  ## Security
  - RLS enabled on all tables
  - Public read access to products
  - Public insert access to orders and order_items (for guest checkout)
  - Restrictive policies for order viewing

  ## Notes
  - Supports guest checkout (no authentication required for orders)
  - Products are publicly visible
  - Order history requires email verification
*/

-- Create products table
CREATE TABLE IF NOT EXISTS products (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  description text NOT NULL,
  price decimal(10,2) NOT NULL,
  image_url text NOT NULL,
  category text NOT NULL,
  sizes text[] NOT NULL DEFAULT '{}',
  stock integer NOT NULL DEFAULT 0,
  created_at timestamptz DEFAULT now()
);

-- Create orders table
CREATE TABLE IF NOT EXISTS orders (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_name text NOT NULL,
  customer_email text NOT NULL,
  customer_phone text NOT NULL,
  shipping_address text NOT NULL,
  total_amount decimal(10,2) NOT NULL,
  status text NOT NULL DEFAULT 'pending',
  created_at timestamptz DEFAULT now()
);

-- Create order_items table
CREATE TABLE IF NOT EXISTS order_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id uuid NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  product_id uuid NOT NULL REFERENCES products(id),
  quantity integer NOT NULL DEFAULT 1,
  size text NOT NULL,
  price decimal(10,2) NOT NULL,
  created_at timestamptz DEFAULT now()
);

-- Enable RLS
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE order_items ENABLE ROW LEVEL SECURITY;

-- Products policies (public read access)
CREATE POLICY "Anyone can view products"
  ON products FOR SELECT
  USING (true);

-- Orders policies (public insert, restricted read)
CREATE POLICY "Anyone can create orders"
  ON orders FOR INSERT
  WITH CHECK (true);

CREATE POLICY "Users can view their own orders by email"
  ON orders FOR SELECT
  USING (customer_email = current_setting('request.jwt.claims', true)::json->>'email');

-- Order items policies (public insert for checkout)
CREATE POLICY "Anyone can create order items"
  ON order_items FOR INSERT
  WITH CHECK (true);

CREATE POLICY "Users can view their order items"
  ON order_items FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM orders
      WHERE orders.id = order_items.order_id
      AND orders.customer_email = current_setting('request.jwt.claims', true)::json->>'email'
    )
  );

-- Insert sample products
INSERT INTO products (name, description, price, image_url, category, sizes, stock) VALUES
  ('Nike Air Max 2024', 'Zapatillas deportivas con amortiguación Air Max, perfectas para running y uso diario', 129.99, 'https://images.pexels.com/photos/2529148/pexels-photo-2529148.jpeg?auto=compress&cs=tinysrgb&w=800', 'deportivos', ARRAY['38', '39', '40', '41', '42', '43', '44'], 50),
  ('Adidas Ultraboost', 'Zapatillas running con tecnología Boost para máximo confort', 159.99, 'https://images.pexels.com/photos/1598505/pexels-photo-1598505.jpeg?auto=compress&cs=tinysrgb&w=800', 'deportivos', ARRAY['38', '39', '40', '41', '42', '43', '44'], 35),
  ('Converse Chuck Taylor', 'Clásicas zapatillas casuales de lona, estilo atemporal', 69.99, 'https://images.pexels.com/photos/1407354/pexels-photo-1407354.jpeg?auto=compress&cs=tinysrgb&w=800', 'casuales', ARRAY['36', '37', '38', '39', '40', '41', '42', '43'], 60),
  ('Vans Old Skool', 'Zapatillas skate icónicas con diseño clásico', 75.99, 'https://images.pexels.com/photos/1456706/pexels-photo-1456706.jpeg?auto=compress&cs=tinysrgb&w=800', 'casuales', ARRAY['36', '37', '38', '39', '40', '41', '42', '43'], 45),
  ('Zapatos Oxford Cuero', 'Elegantes zapatos formales de cuero genuino', 119.99, 'https://images.pexels.com/photos/298863/pexels-photo-298863.jpeg?auto=compress&cs=tinysrgb&w=800', 'formales', ARRAY['38', '39', '40', '41', '42', '43', '44'], 25),
  ('Mocasines Premium', 'Mocasines de cuero para ocasiones formales', 99.99, 'https://images.pexels.com/photos/1639729/pexels-photo-1639729.jpeg?auto=compress&cs=tinysrgb&w=800', 'formales', ARRAY['38', '39', '40', '41', '42', '43', '44'], 30),
  ('Botas Timberland', 'Botas resistentes al agua para outdoor', 189.99, 'https://images.pexels.com/photos/1032110/pexels-photo-1032110.jpeg?auto=compress&cs=tinysrgb&w=800', 'botas', ARRAY['39', '40', '41', '42', '43', '44', '45'], 20),
  ('Botas Dr. Martens', 'Botas clásicas de cuero con suela AirWair', 169.99, 'https://images.pexels.com/photos/1032117/pexels-photo-1032117.jpeg?auto=compress&cs=tinysrgb&w=800', 'botas', ARRAY['37', '38', '39', '40', '41', '42', '43', '44'], 28),
  ('New Balance 574', 'Zapatillas retro con estilo urbano y comodidad', 89.99, 'https://images.pexels.com/photos/2404959/pexels-photo-2404959.jpeg?auto=compress&cs=tinysrgb&w=800', 'casuales', ARRAY['37', '38', '39', '40', '41', '42', '43'], 40),
  ('Puma RS-X', 'Zapatillas deportivas con diseño futurista', 109.99, 'https://images.pexels.com/photos/1240892/pexels-photo-1240892.jpeg?auto=compress&cs=tinysrgb&w=800', 'deportivos', ARRAY['38', '39', '40', '41', '42', '43', '44'], 33),
  ('Reebok Classic Leather', 'Zapatillas clásicas de cuero suave', 79.99, 'https://images.pexels.com/photos/2300334/pexels-photo-2300334.jpeg?auto=compress&cs=tinysrgb&w=800', 'casuales', ARRAY['36', '37', '38', '39', '40', '41', '42', '43'], 42),
  ('Asics Gel-Kayano', 'Zapatillas running con soporte y estabilidad', 149.99, 'https://images.pexels.com/photos/1598508/pexels-photo-1598508.jpeg?auto=compress&cs=tinysrgb&w=800', 'deportivos', ARRAY['38', '39', '40', '41', '42', '43', '44', '45'], 30);