#!/usr/bin/env bash
# Lab 8: The Conversion Gauntlet

ls a.key int.crt rsa.key srv2.crt


# Step 1: PEM to DER and back (round-trip a certificate)

openssl x509 \
  -in srv2.crt \
  -outform DER \
  -out srv2.der

# PEM certificate
file srv2.crt

# Certificate, Version=3  (binary DER, not PEM text)
file srv2.der

# -----BEGIN CERTIFICATE-----
head -c 40 srv2.crt ; echo

openssl x509 \
  -inform DER \
  -in srv2.der \
  -out srv2-roundtrip.crt

diff srv2.crt srv2-roundtrip.crt && echo "same cert, re-encoded"


# Step 2: Bundle key {plus} leaf {plus} chain into a PKCS++#++12

openssl pkcs12 \
  -export \
  -inkey a.key \
  -in srv2.crt \
  -certfile int.crt \
  -passout pass:labpass \
  -out bundle.p12

openssl pkcs12 \
  -in bundle.p12 \
  -info \
  -passin pass:labpass \
  -nodes \
  -noout


# Step 3: Expand the PKCS++#++12 back into PEM parts

openssl pkcs12 \
  -in bundle.p12 \
  -nocerts \
  -nodes \
  -passin pass:labpass \
  -out rec.key


# Step 4: Convert a key between PKCS++#++8 and the traditional format

# normalize to PKCS#8
openssl pkey \
  -in rec.key \
  -out rec8.key

# SEC1 (EC traditional)
openssl ec \
  -in rec8.key \
  -out rec-sec1.key

# RSA in PKCS#8
openssl pkey \
  -in rsa.key \
  -out rsa8.key

# PKCS#1 (RSA traditional)
openssl rsa \
  -in rsa8.key \
  -traditional \
  -out rsa1.key

# -----BEGIN PRIVATE KEY-----       (PKCS#8, algorithm-neutral)
head -1 rec8.key

# -----BEGIN EC PRIVATE KEY-----    (SEC1, EC traditional)
head -1 rec-sec1.key

# -----BEGIN RSA PRIVATE KEY-----   (PKCS#1, RSA traditional)
head -1 rsa1.key


# Verify your work

# public key from the cert, hashed
openssl x509 \
  -in srv2.crt \
  -noout \
  -pubkey \
  | openssl sha256

# public key from the key, hashed
openssl pkey \
  -in rec.key \
  -pubout \
  | openssl sha256
