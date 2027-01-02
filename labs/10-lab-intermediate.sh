#!/usr/bin/env bash
# Lab 5: Add an Intermediate CA

ls ca.crt ca.key srv.csr


# Step 1: Create the intermediate CA

openssl genpkey \
  -algorithm EC \
  -pkeyopt ec_paramgen_curve:P-384 \
  -out int.key

openssl req \
  -new \
  -sha384 \
  -key int.key \
  -subj "/CN=Lab Intermediate CA" \
  -out int.csr

openssl x509 \
  -req \
  -sha384 \
  -in int.csr \
  -CA ca.crt \
  -CAkey ca.key \
  -CAcreateserial \
  -days 1825 \
  -extfile <(printf "%s\n" \
      "basicConstraints=critical,CA:TRUE" \
      "keyUsage=critical,keyCertSign,cRLSign") \
  -out int.crt

openssl x509 \
  -in int.crt \
  -noout \
  -subject \
  -issuer \
  -ext basicConstraints


# Step 2: Re-issue the leaf, signed by the intermediate

openssl x509 \
  -req \
  -sha384 \
  -in srv.csr \
  -CA int.crt \
  -CAkey int.key \
  -CAcreateserial \
  -days 365 \
  -extfile <(printf "%s\n" \
      "subjectAltName=DNS:service.local" \
      "basicConstraints=critical,CA:FALSE" \
      "extendedKeyUsage=serverAuth") \
  -out srv2.crt

openssl x509 \
  -in srv2.crt \
  -noout \
  -subject \
  -issuer


# Step 3: Verify the chain the correct way

openssl verify \
  -CAfile ca.crt \
  -untrusted int.crt \
  srv2.crt


# Step 4: Now break it on purpose

openssl verify \
  -CAfile ca.crt \
  srv2.crt


# Verify your work

# OK
openssl verify \
  -CAfile ca.crt \
  -untrusted int.crt \
  srv2.crt

# unable to get local issuer certificate
# verifcation failed
openssl verify -CAfile ca.crt srv2.crt
