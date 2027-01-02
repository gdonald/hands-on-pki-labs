#!/usr/bin/env bash
# Lab 10: The Renewal Drill

ls ca.crt int.crt int.key srv2.crt


# Step 1: Check the expiry of the current certificate

openssl x509 \
  -in srv2.crt \
  -noout \
  -enddate

openssl x509 \
  -in srv2.crt \
  -noout \
  -checkend 2592000 \
  && echo "still good" || echo "expires within 30 days"


# Step 2: Read the identity you must preserve

openssl x509 \
  -in srv2.crt \
  -noout \
  -subject \
  -ext subjectAltName


# Step 3: Generate a new key (rotate)

openssl genpkey \
  -algorithm EC \
  -pkeyopt ec_paramgen_curve:P-384 \
  -out renew.key


# Step 4: Build a CSR that preserves the identity

openssl req \
  -new \
  -sha384 \
  -key renew.key \
  -out renew.csr \
  -subj "$(openssl x509 -in srv2.crt -noout -subject \
             | sed 's/^subject=/\//')" \
  -addext "subjectAltName=DNS:service.local"

openssl req \
  -in renew.csr \
  -noout \
  -subject \
  -verify


# Step 5: Sign the renewal (acting as the CA)

openssl x509 \
  -req \
  -sha384 \
  -in renew.csr \
  -CA int.crt \
  -CAkey int.key \
  -CAcreateserial \
  -days 365 \
  -extfile <(printf "%s\n" \
      "subjectAltName=DNS:service.local" \
      "basicConstraints=critical,CA:FALSE" \
      "extendedKeyUsage=serverAuth") \
  -out renew.crt


# Step 6: Validate before you deploy (the three checks)

openssl x509 \
  -in renew.crt \
  -noout \
  -pubkey \
  | openssl sha256

openssl pkey \
  -in renew.key \
  -pubout \
  | openssl sha256

openssl verify \
  -CAfile ca.crt \
  -untrusted int.crt \
  renew.crt

openssl x509 \
  -in renew.crt \
  -noout \
  -subject \
  -ext subjectAltName \
  -dates


# Verify your work

# 1. key matches cert (hashes equal)
openssl x509 \
  -in renew.crt \
  -noout \
  -pubkey \
  | openssl sha256

openssl pkey \
  -in renew.key \
  -pubout \
  | openssl sha256

# 2. chain verifies
# renew.crt: OK
openssl verify \
  -CAfile ca.crt \
  -untrusted int.crt \
  renew.crt

# 3. identity preserved, dates fresh
openssl x509 \
  -in renew.crt \
  -noout \
  -subject \
  -ext subjectAltName \
  -dates
