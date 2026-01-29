CREATE TABLE IF NOT EXISTS demo_table (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    value TEXT NOT NULL
);

INSERT INTO demo_table (name, value) VALUES
    ('algorithm', 'ML-DSA-65 + ECDHE'),
    ('variant', 'mldsa-tls'),
    ('description', 'Post-quantum signing (ML-DSA) with traditional ECDHE key exchange');
