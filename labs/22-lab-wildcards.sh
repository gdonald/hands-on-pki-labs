#!/usr/bin/env bash
# Lab 17: Wildcard Certificates and Name Matching

ls ca.crt ca.key


# Step 1: Make a key and a wildcard CSR

openssl genpkey \
  -algorithm EC \
  -pkeyopt ec_paramgen_curve:P-384 \
  -out wild.key

openssl req \
  -new \
  -sha384 \
  -key wild.key \
  -subj "/CN=*.lab.local" \
  -out wild.csr


# Step 2: Sign it with the SAN carrying the wildcard

openssl x509 \
  -req \
  -sha384 \
  -in wild.csr \
  -CA ca.crt \
  -CAkey ca.key \
  -CAcreateserial \
  -days 365 \
  -extfile <(printf "%s\n" \
      "subjectAltName=DNS:*.lab.local" \
      "basicConstraints=critical,CA:FALSE" \
      "extendedKeyUsage=serverAuth") \
  -out wild.crt

openssl x509 \
  -in wild.crt \
  -noout \
  -ext subjectAltName


# Step 3: Check names offline with `openssl verify`

# match
openssl verify \
  -CAfile ca.crt \
  -verify_hostname www.lab.local \
  wild.crt

# match
openssl verify \
  -CAfile ca.crt \
  -verify_hostname api.lab.local \
  wild.crt

# apex: no
openssl verify \
  -CAfile ca.crt \
  -verify_hostname lab.local \
  wild.crt

# two labels: no
openssl verify \
  -CAfile ca.crt \
  -verify_hostname a.b.lab.local \
  wild.crt


# Step 4: See the same verdict over a live handshake

openssl s_server \
  -accept 4433 \
  -cert wild.crt \
  -key wild.key \
  -www

openssl s_client \
  -connect localhost:4433 \
  -CAfile ca.crt \
  -verify_hostname www.lab.local \
  -verify_return_error \
  </dev/null 2>/dev/null \
  | grep "Verify return code"

openssl s_client \
  -connect localhost:4433 \
  -CAfile ca.crt \
  -verify_hostname a.b.lab.local \
  -verify_return_error \
  </dev/null 2>&1 \
  | grep -i "verify\|hostname\|error"


# Verify your work

# OK
openssl verify \
  -CAfile ca.crt \
  -verify_hostname api.lab.local \
  wild.crt

# fails
openssl verify \
  -CAfile ca.crt \
  -verify_hostname lab.local \
  wild.crt
