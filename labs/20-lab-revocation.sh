#!/usr/bin/env bash
# Lab 15: Revocation, CRLs and OCSP

ls ca.crt ca.key demoCA/index.txt openssl.cnf srv-ca.crt


# Step 1: Revoke the certificate

openssl ca \
  -config openssl.cnf \
  -revoke srv-ca.crt

cat demoCA/index.txt


# Step 2: Publish a CRL

openssl ca \
  -config openssl.cnf \
  -gencrl \
  -out crl.pem

openssl crl \
  -in crl.pem \
  -noout \
  -text


# Step 3: Prove a client rejects the revoked certificate

openssl verify \
  -CAfile ca.crt \
  -crl_check \
  -CRLfile crl.pem \
  srv-ca.crt

# srv-ca.crt: OK (no revocation info: looks fine)
openssl verify \
  -CAfile ca.crt \
  srv-ca.crt


# Step 4: Run an OCSP responder (Terminal A)

openssl ocsp \
  -index demoCA/index.txt \
  -port 8888 \
  -rsigner ca.crt \
  -rkey ca.key \
  -CA ca.crt \
  -text


# Step 5: Query the responder (Terminal B)

openssl ocsp \
  -CAfile ca.crt \
  -issuer ca.crt \
  -cert srv-ca.crt \
  -url http://127.0.0.1:8888


# Verify your work

# CRL path: verification fails with "certificate revoked"
openssl verify \
  -CAfile ca.crt \
  -crl_check \
  -CRLfile crl.pem \
  srv-ca.crt

# OCSP path (responder running in Terminal A): status is "revoked"
openssl ocsp \
  -CAfile ca.crt \
  -issuer ca.crt \
  -cert srv-ca.crt \
  -url http://127.0.0.1:8888
