#!/usr/bin/env bash
# Lab 3: SAN, Not CN, Decides the Hostname

ls a.key


# Step 1: A certificate with a CN but no SAN

openssl req \
  -x509 \
  -new \
  -sha384 \
  -key a.key \
  -days 365 \
  -subj "/CN=only-cn.local" \
  -out nosan.crt


# Step 2: A certificate with a mismatched CN but a real SAN

openssl req \
  -x509 \
  -new \
  -sha384 \
  -key a.key \
  -days 365 \
  -subj "/CN=whatever" \
  -addext "subjectAltName=DNS:real.local" \
  -out withsan.crt


# Step 3: Inspect both certificates for their SAN

openssl x509 \
  -in nosan.crt \
  -noout \
  -ext subjectAltName \
  ; echo "exit code was: $?"

openssl x509 \
  -in withsan.crt \
  -noout \
  -ext subjectAltName


# Step 4: See the CN and SAN side by side

openssl x509 \
  -in withsan.crt \
  -noout \
  -subject \
  -ext subjectAltName


# Verify your work

# the certificate with no SAN
openssl x509 \
  -in nosan.crt \
  -noout \
  -ext subjectAltName

# the certificate whose SAN and CN disagree
openssl x509 \
  -in withsan.crt \
  -noout \
  -ext subjectAltName
