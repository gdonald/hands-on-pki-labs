#!/usr/bin/env bash
# Lab 7: A Live TLS Handshake, Then Break It

ls a.key ca.crt int.crt srv2.crt


# Step 1: Build the chain file the server will present

cat srv2.crt int.crt > fullchain.pem

grep -c "BEGIN CERTIFICATE" fullchain.pem


# Step 2: Start the server (Terminal A)

openssl s_server \
  -accept 4433 \
  -cert srv2.crt \
  -key a.key \
  -cert_chain int.crt \
  -www


# Step 3: Connect with the trust anchor (Terminal B)

openssl s_client \
  -connect localhost:4433 \
  -CAfile ca.crt \
  </dev/null 2>/dev/null \
  | grep "Verify return code"

openssl s_client \
  -connect localhost:4433 \
  -CAfile ca.crt \
  </dev/null 2>/dev/null \
  | head -40


# Step 4: Connect without the trust anchor (Terminal B)

openssl s_client \
  -connect localhost:4433 \
  </dev/null 2>/dev/null \
  | grep "Verify return code"


# Verify your work

# with the CA: success
openssl s_client \
  -connect localhost:4433 \
  -CAfile ca.crt \
  </dev/null 2>/dev/null \
  | grep "Verify return code"
# Verify return code: 0 (ok)

# without the CA: failure
openssl s_client \
  -connect localhost:4433 \
  </dev/null 2>/dev/null \
  | grep "Verify return code"
# Verify return code: 20 (unable to get local issuer certificate)
