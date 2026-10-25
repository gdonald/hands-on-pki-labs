#!/usr/bin/env bash
# Lab 13: Preparing Files for a Proxy or Gateway

ls client.crt client.key int.crt


# Step 1: Create a stand-in "vendor" PKCS++#++12

openssl pkcs12 \
  -export \
  -inkey client.key \
  -in client.crt \
  -certfile int.crt \
  -passout pass:vendorpass \
  -name legacy-alias \
  -out vendor.pfx


# Step 2: Extract the unencrypted private key

openssl pkcs12 \
  -in vendor.pfx \
  -nocerts \
  -nodes \
  -passin pass:vendorpass \
  | openssl pkey \
  -out gateway.key

head -1 gateway.key


# Step 3: Extract the certificate with its chain

openssl pkcs12 \
  -in vendor.pfx \
  -nokeys \
  -passin pass:vendorpass \
  -out gateway-cert.pem

grep -c "BEGIN CERTIFICATE" gateway-cert.pem


# Step 4: Verify the key and certificate are a matching pair (before uploading)

openssl x509 \
  -in gateway-cert.pem \
  -noout \
  -pubkey \
  | openssl sha256

openssl pkey \
  -in gateway.key \
  -pubout \
  | openssl sha256


# Verify your work

# 1. key is unencrypted
# BEGIN PRIVATE KEY (no ENCRYPTED)
head -1 gateway.key

# 2. cert file includes leaf + intermediate
# 2
grep -c "BEGIN CERTIFICATE" gateway-cert.pem

# 3. key and cert are a matching pair
openssl x509 \
  -in gateway-cert.pem \
  -noout \
  -pubkey \
  | openssl sha256

# hashes equal
openssl pkey \
  -in gateway.key \
  -pubout \
  | openssl sha256
