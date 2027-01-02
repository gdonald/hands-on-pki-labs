#!/usr/bin/env bash
# Lab 11: Diagnose the Broken Certificates

ls a.key ca.crt int.crt renew.key srv2.crt


# Step 1: Create the broken artifacts

# Broken A: an expired certificate (dates are in the past, back in 2020)
openssl req \
  -x509 \
  -new \
  -sha384 \
  -key a.key \
  -subj "/CN=expired.local" \
  -not_before 20200101000000Z \
  -not_after 20200201000000Z \
  -out brokenA.crt

# Broken B: a certificate whose SAN does not match its Common Name
openssl req \
  -x509 \
  -new \
  -sha384 \
  -key a.key \
  -days 365 \
  -subj "/CN=wanted.local" \
  -addext "subjectAltName=DNS:different.local" \
  -out brokenB.crt

# Broken C: we reuse srv2.crt (signed by the intermediate) but will
#           try to verify it with ONLY the root, simulating a
#           missing intermediate.

# Broken D: a key and a certificate that are NOT a pair
#           (renew.key does not match srv2.crt)
cp renew.key brokenD.key


# Broken A: something is wrong, connections are refused

openssl x509 \
  -in brokenA.crt \
  -noout \
  -dates


# Broken B: the client says the certificate is not valid for the hostname

openssl x509 \
  -in brokenB.crt \
  -noout \
  -subject \
  -ext subjectAltName


# Broken C: intermittent "unable to get local issuer certificate"

openssl verify \
  -CAfile ca.crt \
  srv2.crt

# issuer=CN=Lab Intermediate CA
openssl x509 \
  -in srv2.crt \
  -noout \
  -issuer

# srv2.crt: OK
openssl verify \
  -CAfile ca.crt \
  -untrusted int.crt \
  srv2.crt


# Broken D: the server refuses to start, "key values mismatch"

openssl x509 \
  -in srv2.crt \
  -noout \
  -pubkey \
  | openssl sha256

openssl pkey \
  -in brokenD.key \
  -pubout \
  | openssl sha256

# matches srv2.crt's hash
openssl pkey \
  -in a.key \
  -pubout \
  | openssl sha256
