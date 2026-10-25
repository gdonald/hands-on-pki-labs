#!/usr/bin/env bash
# Capstone: Build a Small PKI End-to-End

# Optional clean slate, run from the parent directory first:
# rm -rf certs
mkdir -p certs && cd certs


# Verify your work

# Server cert chains to the root via the intermediate:
# api-server.crt: OK
openssl verify \
  -CAfile root.crt \
  -untrusted intermediate.crt \
  api-server.crt

# Client cert chains to the root via the intermediate:
# api-client.crt: OK
openssl verify \
  -CAfile root.crt \
  -untrusted intermediate.crt \
  api-client.crt

# Server cert covers both the DNS name and the IP:
# DNS:api.internal, IP Address:127.0.0.1
openssl x509 \
  -in api-server.crt \
  -noout \
  -ext subjectAltName

# Server cert is marked for server use, client cert for client use:
# TLS Web Server Authentication
openssl x509 \
  -in api-server.crt \
  -noout \
  -ext extendedKeyUsage

# TLS Web Client Authentication
openssl x509 \
  -in api-client.crt \
  -noout \
  -ext extendedKeyUsage

# The PKCS#12 unpacks to the key + chain (supply your password):
openssl pkcs12 \
  -in api-server.p12 \
  -info \
  -passin pass:YOURPASS \
  -nodes \
  -noout

# The server key and server cert are a matching pair:
openssl x509 \
  -in api-server.crt \
  -noout \
  -pubkey \
  | openssl sha256

# hashes equal
openssl pkey \
  -in api-server.key \
  -pubout \
  | openssl sha256
