#!/usr/bin/env bash
# Lab 22: Issue a Post-Quantum Certificate with ML-DSA

openssl version

openssl list \
  -signature-algorithms \
  | grep -i ml-dsa


# Step 1: Generate an ML-DSA key, and one to compare it against

openssl genpkey \
  -algorithm ML-DSA-65 \
  -out pq.key

openssl genpkey \
  -algorithm EC \
  -pkeyopt ec_paramgen_curve:P-384 \
  -out ec.key

wc -c pq.key ec.key


# Step 2: Build a post-quantum CA and issue from it

openssl genpkey \
  -algorithm ML-DSA-65 \
  -out pqca.key

openssl req \
  -x509 \
  -new \
  -key pqca.key \
  -days 3650 \
  -subj "/CN=PQ Lab Root CA" \
  -addext "basicConstraints=critical,CA:TRUE" \
  -addext "keyUsage=critical,keyCertSign,cRLSign" \
  -out pqca.crt

openssl req \
  -new \
  -key pq.key \
  -subj "/CN=pq.local" \
  -out pq.csr

openssl x509 \
  -req \
  -in pq.csr \
  -CA pqca.crt \
  -CAkey pqca.key \
  -set_serial 1 \
  -days 47 \
  -extfile <(printf '%s\n' \
    'subjectAltName=DNS:pq.local' \
    'basicConstraints=critical,CA:FALSE' \
    'extendedKeyUsage=serverAuth' \
    'subjectKeyIdentifier=hash' \
    'authorityKeyIdentifier=keyid') \
  -out pq.crt

openssl verify \
  -CAfile pqca.crt \
  pq.crt


# Step 3: Read what changed

openssl x509 \
  -in pq.crt \
  -noout \
  -text \
  | grep -iE "signature algorithm|public key algorithm"

openssl x509 \
  -in pq.crt \
  -outform DER \
  | wc -c

wc -c pq.crt


# Step 4: Serve it and measure the handshake

cat pq.crt pqca.crt > pq-fullchain.pem

openssl s_server \
  -accept 4443 \
  -cert pq-fullchain.pem \
  -key pq.key \
  -www

openssl s_client \
  -connect localhost:4443 \
  -CAfile pqca.crt \
  </dev/null 2>/dev/null \
  | grep -i \
    -e "Peer signature type" \
    -e "Negotiated TLS1.3 group" \
    -e "SSL handshake has read" \
    -e "Verify return code"


# Step 5: See where the public web stands today

openssl s_client \
  -connect example.com:443 \
  -servername example.com \
  </dev/null 2>/dev/null \
  | grep -iE "Peer signature type|Negotiated TLS1.3 group"


# Verify your work

# the chain validates
openssl verify \
  -CAfile pqca.crt \
  pq.crt
# pq.crt: OK

# and it really is ML-DSA end to end
openssl x509 \
  -in pq.crt \
  -noout \
  -text \
  | grep -iE "signature algorithm|public key algorithm"
# Signature Algorithm: ML-DSA-65
# Public Key Algorithm: ML-DSA-65
# Signature Algorithm: ML-DSA-65
