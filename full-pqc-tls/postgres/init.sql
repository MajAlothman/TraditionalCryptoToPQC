CREATE TABLE IF NOT EXISTS demo_table (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    value TEXT NOT NULL
);

INSERT INTO demo_table (name, value) VALUES
    ('algorithm', 'ML-DSA-65 + X25519MLKEM768'),
    ('variant', 'full-pqc-tls'),
    ('description', 'Full post-quantum: ML-DSA signing and ML-KEM key exchange');
