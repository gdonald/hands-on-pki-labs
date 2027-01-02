#!/usr/bin/env bash
# Lab 12: Mutual TLS (Both Sides Present a Certificate)

ls a.key ca.crt fullchain.pem int.crt int.key


# Step 1: Issue a client certificate

openssl genpkey \
  -algorithm EC \
  -pkeyopt ec_paramgen_curve:P-384 \
  -out client.key

openssl req \
  -new \
  -sha384 \
  -key client.key \
  -subj "/CN=client-app" \
  -out client.csr

openssl x509 \
  -req \
  -sha384 \
  -in client.csr \
  -CA int.crt \
  -CAkey int.key \
  -CAcreateserial \
  -days 365 \
  -extfile <(printf "%s\n" \
      "basicConstraints=critical,CA:FALSE" \
      "extendedKeyUsage=clientAuth") \
  -out client.crt

openssl x509 \
  -in client.crt \
  -noout \
  -subject \
  -issuer \
  -ext extendedKeyUsage


# Step 2: Start a server that requires a client certificate (Terminal A)

openssl s_server \
  -accept 4433 \
  -cert srv2.crt \
  -key a.key \
  -cert_chain int.crt \
  -Verify 1 \
  -CAfile ca.crt \
  -www


# Step 3: Connect WITH a client certificate (Terminal B)

openssl s_client \
  -connect localhost:4433 \
  -CAfile ca.crt \
  -cert client.crt \
  -key client.key \
  -cert_chain int.crt \
  </dev/null 2>/dev/null \
  | grep "Verify return code"


# Step 4: Connect WITHOUT a client certificate (Terminal B)

openssl s_client \
  -connect localhost:4433 \
  -CAfile ca.crt \
  </dev/null 2>&1 \
  | grep -i "alert\|error\|handshake failure\|peer did not return"


# Verify your work

# WITH client cert: success
openssl s_client \
  -connect localhost:4433 \
  -CAfile ca.crt \
  -cert client.crt \
  -key client.key \
  -cert_chain int.crt \
  </dev/null 2>/dev/null \
  | grep "Verify return code"
#   Verify return code: 0 (ok)

# WITHOUT client cert: the server rejects the handshake
openssl s_client \
  -connect localhost:4433 \
  -CAfile ca.crt \
  </dev/null 2>&1 \
  | grep -i "alert\|error\|handshake\|did not return"
