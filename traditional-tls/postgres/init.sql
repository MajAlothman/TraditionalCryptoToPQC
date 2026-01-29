CREATE TABLE IF NOT EXISTS demo_table (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    value TEXT NOT NULL
);

INSERT INTO demo_table (name, value) VALUES
    ('algorithm', 'ECDSA P-256 + ECDHE'),
    ('variant', 'traditional-tls'),
    ('description', 'Standard TLS with traditional cryptography');
