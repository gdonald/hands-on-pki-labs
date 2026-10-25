#!/usr/bin/env bash
# Lab 16: Java Keystores with `keytool`

ls a.key ca.crt int.crt srv2.crt

keytool -help >/dev/null 2>&1 && echo "keytool present"


# Step 1: Build the identity as a PKCS++#++12

openssl pkcs12 \
  -export \
  -inkey a.key \
  -in srv2.crt \
  -certfile int.crt \
  -name service \
  -passout pass:labpass \
  -out service.p12


# Step 2: Read the keystore with keytool

keytool \
  -list \
  -keystore service.p12 \
  -storetype PKCS12 \
  -storepass labpass

keytool \
  -list \
  -v \
  -keystore service.p12 \
  -storetype PKCS12 \
  -storepass labpass


# Step 3: Build a truststore from the CA

keytool \
  -importcert \
  -file ca.crt \
  -alias labroot \
  -keystore truststore.p12 \
  -storetype PKCS12 \
  -storepass changeit \
  -noprompt

keytool \
  -list \
  -keystore truststore.p12 \
  -storetype PKCS12 \
  -storepass changeit


# Step 4: See where JKS fits (legacy)

keytool \
  -importkeystore \
  -srckeystore service.p12 \
  -srcstoretype PKCS12 \
  -srcstorepass labpass \
  -destkeystore keystore.jks \
  -deststoretype JKS \
  -deststorepass changeit


# Verify your work

# The identity keystore holds a private-key entry
# PrivateKeyEntry
keytool \
  -list \
  -keystore service.p12 \
  -storetype PKCS12 \
  -storepass labpass

# the truststore holds a trusted-cert entry (no key)
# trustedCertEntry
keytool \
  -list \
  -keystore truststore.p12 \
  -storetype PKCS12 \
  -storepass changeit
