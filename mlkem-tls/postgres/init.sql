CREATE TABLE IF NOT EXISTS demo_table (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    value TEXT NOT NULL
);

INSERT INTO demo_table (name, value) VALUES
    ('algorithm', 'ECDSA P-256 + X25519MLKEM768'),
    ('variant', 'mlkem-tls'),
    ('description', 'Hybrid PQC key exchange (ML-KEM) with traditional ECDSA signing');
