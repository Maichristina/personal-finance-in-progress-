-- ── USERS ────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS users (
                                     id         BIGSERIAL PRIMARY KEY,
                                     username   VARCHAR(50)  NOT NULL UNIQUE,
    email      VARCHAR(100) NOT NULL UNIQUE,
    password   VARCHAR(255) NOT NULL,          -- bcrypt hash, never plain text
    role       VARCHAR(20)  NOT NULL DEFAULT 'USER',  -- USER or ADMIN
    created_at TIMESTAMP    NOT NULL DEFAULT NOW()
    );

-- ── CATEGORIES ───────────────────────────────────────────
CREATE TABLE IF NOT EXISTS categories (
                                          id      BIGSERIAL PRIMARY KEY,
                                          name    VARCHAR(100) NOT NULL,
    type    VARCHAR(20)  NOT NULL,             -- INCOME or EXPENSE
    color   VARCHAR(7)   NOT NULL DEFAULT '#6366f1',  -- hex color e.g. #ff5733
    icon    VARCHAR(50),                       -- emoji or icon name e.g. "🍕"
    user_id BIGINT REFERENCES users(id) ON DELETE CASCADE,
    UNIQUE(name, user_id)
    );

-- ── TRANSACTIONS ─────────────────────────────────────────
CREATE TABLE IF NOT EXISTS transactions (
                                            id          BIGSERIAL PRIMARY KEY,
                                            amount      DECIMAL(12,2) NOT NULL CHECK (amount > 0),
    description VARCHAR(255),
    date        DATE          NOT NULL,
    type        VARCHAR(20)   NOT NULL,        -- INCOME or EXPENSE
    user_id     BIGINT        NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    category_id BIGINT        NOT NULL REFERENCES categories(id),
    created_at  TIMESTAMP     NOT NULL DEFAULT NOW()
    );

-- ── BUDGETS ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS budgets (
                                       id          BIGSERIAL PRIMARY KEY,
                                       amount      DECIMAL(12,2) NOT NULL CHECK (amount > 0),
    month       SMALLINT      NOT NULL CHECK (month BETWEEN 1 AND 12),
    year        SMALLINT      NOT NULL CHECK (year >= 2000),
    user_id     BIGINT        NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    category_id BIGINT        NOT NULL REFERENCES categories(id),
    created_at  TIMESTAMP     NOT NULL DEFAULT NOW(),
    UNIQUE(user_id, category_id, month, year)  -- one budget per category per month
    );

-- ── SEED DATA ─────────────────────────────────────────────
-- Default admin user (password: admin123 — bcrypt hashed)
INSERT INTO users (username, email, password, role) VALUES
    ('admin', 'admin@finance.com', '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lJWa', 'ADMIN')
    ON CONFLICT DO NOTHING;

-- Global categories (user_id = NULL, created by admin)
INSERT INTO categories (name, type, color, icon, user_id) VALUES
                                                              ('Salary',       'INCOME',  '#22c55e', '💼', NULL),
                                                              ('Freelance',    'INCOME',  '#16a34a', '💻', NULL),
                                                              ('Food',         'EXPENSE', '#ef4444', '🍕', NULL),
                                                              ('Transport',    'EXPENSE', '#f97316', '🚗', NULL),
                                                              ('Housing',      'EXPENSE', '#8b5cf6', '🏠', NULL),
                                                              ('Healthcare',   'EXPENSE', '#06b6d4', '🏥', NULL),
                                                              ('Shopping',     'EXPENSE', '#ec4899', '🛍️', NULL),
                                                              ('Entertainment','EXPENSE', '#f59e0b', '🎬', NULL),
                                                              ('Utilities',    'EXPENSE', '#64748b', '💡', NULL),
                                                              ('Savings',      'INCOME',  '#0ea5e9', '🏦', NULL)
    ON CONFLICT DO NOTHING;