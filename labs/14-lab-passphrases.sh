#!/usr/bin/env bash
# Lab 9: Passphrase Handling

ls a.key


# Step 1: Add a passphrase (encrypt the key)

openssl pkey \
  -in a.key \
  -aes256 \
  -passout pass:secret \
  -out enc.key


# Step 2: Confirm it is encrypted

head -1 enc.key

head -1 a.key

openssl pkey \
  -in enc.key \
  -noout \
  2>&1 \
  | head -2


# Step 3: Remove the passphrase (decrypt back to plain)

openssl pkey \
  -in enc.key \
  -passin pass:secret \
  -out plain.key

# -----BEGIN PRIVATE KEY-----   (no ENCRYPTED)
head -1 plain.key


# Verify your work

# ENCRYPTED
head -1 enc.key

openssl pkey \
  -in plain.key \
  -pubout \
  | openssl sha256

openssl pkey \
  -in a.key \
  -pubout \
  | openssl sha256
