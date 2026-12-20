CREATE TABLE IF NOT EXISTS products (
 id BIGSERIAL PRIMARY KEY, name TEXT NOT NULL, description TEXT NOT NULL DEFAULT '',
 category TEXT NOT NULL, price_ghs NUMERIC(12,2) NOT NULL CHECK(price_ghs>=0),
 delivery_type TEXT NOT NULL DEFAULT 'manual' CHECK(delivery_type IN ('file','url','manual')),
 storage_key TEXT, delivery_url TEXT, image_url TEXT, active BOOLEAN NOT NULL DEFAULT TRUE,
 created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE TABLE IF NOT EXISTS orders (
 id BIGSERIAL PRIMARY KEY, customer_email TEXT NOT NULL,
 product_id BIGINT NOT NULL REFERENCES products(id), amount_ghs NUMERIC(12,2) NOT NULL,
 payment_reference TEXT, payment_status TEXT NOT NULL DEFAULT 'pending'
 CHECK(payment_status IN ('pending','verified','failed','refunded')),
 delivery_status TEXT NOT NULL DEFAULT 'pending'
 CHECK(delivery_status IN ('pending','delivered','held')),
 created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS products_active_created_idx ON products(active,created_at DESC);
CREATE INDEX IF NOT EXISTS orders_created_idx ON orders(created_at DESC);
INSERT INTO products(name,description,category,price_ghs,delivery_type) VALUES
('Welcome to ICEMAN Store','Sample catalogue item. Replace or deactivate from admin.','AI Tools',0,'manual')
ON CONFLICT DO NOTHING;
