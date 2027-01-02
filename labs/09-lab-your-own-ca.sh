#!/usr/bin/env bash
# Lab 4: Be Your Own Certificate Authority

ls a.key


# Step 1: Create the CA's private key

openssl genpkey \
  -algorithm EC \
  -pkeyopt ec_paramgen_curve:P-384 \
  -out ca.key


# Step 2: Create the CA's own certificate (self-signed)

openssl req \
  -x509 \
  -new \
  -sha384 \
  -key ca.key \
  -days 3650 \
  -subj "/CN=Lab Root CA" \
  -addext "basicConstraints=critical,CA:TRUE" \
  -addext "keyUsage=critical,keyCertSign,cRLSign" \
  -out ca.crt

openssl x509 \
  -in ca.crt \
  -noout \
  -subject \
  -issuer

openssl x509 \
  -in ca.crt \
  -noout \
  -ext basicConstraints


# Step 3: The applicant creates a CSR from its key

openssl req \
  -new \
  -sha384 \
  -key a.key \
  -subj "/CN=service.local" \
  -out srv.csr

openssl req \
  -in srv.csr \
  -noout \
  -text


# Step 4: The CA signs the CSR

openssl x509 \
  -req \
  -sha384 \
  -in srv.csr \
  -CA ca.crt \
  -CAkey ca.key \
  -CAcreateserial \
  -days 365 \
  -extfile <(printf "%s\n" \
      "subjectAltName=DNS:service.local" \
      "basicConstraints=critical,CA:FALSE" \
      "extendedKeyUsage=serverAuth") \
  -out srv.crt

openssl x509 \
  -in srv.crt \
  -noout \
  -subject \
  -issuer


# Step 5: The verifier checks the chain

openssl verify \
  -CAfile ca.crt \
  srv.crt


# Verify your work

# srv.crt: OK
openssl verify \
  -CAfile ca.crt \
  srv.crt

# issuer=CN=Lab Root CA
openssl x509 \
  -in srv.crt \
  -noout \
  -issuer
