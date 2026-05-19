-- Pisah pengurus menjadi kabupaten vs dojo
UPDATE users SET role = 'pengurus_dojo' WHERE role = 'pengurus';
