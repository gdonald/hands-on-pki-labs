#!/usr/bin/env bash
# Lab 1: Keys and the Public/Private Split

mkdir -p certs && cd certs

# expect 3.5 or newer
openssl version


# Step 1: Generate your private key

openssl genpkey \
  -algorithm EC \
  -pkeyopt ec_paramgen_curve:P-384 \
  -out a.key

cat a.key


# Step 2: Generate an RSA key too, to see the contrast

openssl genpkey \
  -algorithm RSA \
  -pkeyopt rsa_keygen_bits:3072 \
  -out rsa.key

cat rsa.key


# Step 3: Extract the public key from your private key

openssl pkey \
  -in a.key \
  -pubout \
  -out a.pub

cat a.pub


# Verify your work

openssl pkey \
  -in a.key \
  -pubout

openssl pkey \
  -in a.pub

# returns 0
grep -c PRIVATE a.pub

wc -c a.key rsa.key
