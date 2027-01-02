#!/usr/bin/env bash
# Lab 14: Run a Real CA with `openssl ca`

ls ca.crt ca.key srv.csr


# Step 1: Build the CA's working directory

mkdir -p demoCA/newcerts
touch demoCA/index.txt
echo 1000 > demoCA/serial
echo 1000 > demoCA/crlnumber


# Step 2: Write the CA config file

cat > openssl.cnf <<'EOF'
[ca]
default_ca = CA_default

[CA_default]
dir              = ./demoCA
database         = $dir/index.txt
new_certs_dir    = $dir/newcerts
serial           = $dir/serial
crlnumber        = $dir/crlnumber
certificate      = ca.crt
private_key      = ca.key
default_md       = sha384
default_days     = 365
default_crl_days = 30
policy           = policy_loose
x509_extensions  = server_cert

[policy_loose]
commonName             = supplied
countryName            = optional
stateOrProvinceName    = optional
organizationName       = optional
organizationalUnitName = optional
emailAddress           = optional

[server_cert]
basicConstraints       = critical,CA:FALSE
keyUsage               = critical,digitalSignature
extendedKeyUsage       = serverAuth
subjectAltName         = DNS:service.local
subjectKeyIdentifier   = hash
authorityKeyIdentifier = keyid,issuer
authorityInfoAccess    = OCSP;URI:http://127.0.0.1:8888
EOF


# Step 3: Issue a certificate through the CA

openssl ca \
  -config openssl.cnf \
  -batch \
  -in srv.csr \
  -out srv-ca.crt

openssl x509 \
  -in srv-ca.crt \
  -noout \
  -subject \
  -issuer

openssl verify \
  -CAfile ca.crt \
  srv-ca.crt


# Step 4: Read the CA database

cat demoCA/index.txt

ls demoCA/newcerts/


# Verify your work

# srv-ca.crt: OK
openssl verify \
  -CAfile ca.crt \
  srv-ca.crt

# 1  (one valid cert on record)
grep -c '^V' demoCA/index.txt
