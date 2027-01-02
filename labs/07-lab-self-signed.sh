#!/usr/bin/env bash
# Lab 2: Reading a Self-Signed Certificate

# should list the file
ls a.key


# Step 1: Create a self-signed certificate

openssl req \
  -x509 \
  -new \
  -sha384 \
  -key a.key \
  -days 30 \
  -subj "/CN=lab.local" \
  -out self.crt

cat self.crt


# Step 2: Read the certificate fields

openssl x509 \
  -in self.crt \
  -noout \
  -subject \
  -issuer \
  -dates \
  -serial


# Step 3: See the whole thing

openssl x509 \
  -in self.crt \
  -noout \
  -text


# Verify your work

openssl x509 \
  -in self.crt \
  -noout \
  -subject \
  -issuer
