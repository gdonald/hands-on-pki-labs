#!/usr/bin/env bash
# Lab 21: Harden a TLS Server and Scan It

ls a.key fullchain.pem


# Step 1: Start a server (Terminal A)

openssl s_server \
  -accept 4433 \
  -cert fullchain.pem \
  -key a.key \
  -www


# Step 2: Probe protocol versions by hand (Terminal B)

openssl s_client \
  -connect localhost:4433 \
  -tls1_3 \
  </dev/null 2>/dev/null \
  | grep -E "Protocol|Cipher"

openssl s_client \
  -connect localhost:4433 \
  -tls1_2 \
  </dev/null 2>/dev/null \
  | grep -E "Protocol|Cipher"

openssl s_client \
  -connect localhost:4433 \
  -tls1_1 \
  </dev/null 2>&1 \
  | grep -iE "protocol|alert|error"


# Step 3: Scan thoroughly with testssl.sh

git clone --depth 1 https://github.com/gdonald/testssl.sh

./testssl.sh/testssl.sh --quiet --color 0 localhost:4433


# Step 4: Enumerate ciphers with nmap

nmap \
  --script ssl-enum-ciphers \
  -p 4433 \
  localhost


# Step 5: Tighten the server and prove it

openssl s_server \
  -accept 4433 \
  -cert fullchain.pem \
  -key a.key \
  -www \
  -tls1_3

openssl s_client \
  -connect localhost:4433 \
  -tls1_3 \
  </dev/null 2>/dev/null \
  | grep "Protocol"

openssl s_client \
  -connect localhost:4433 \
  -tls1_2 \
  </dev/null 2>&1 \
  | grep -iE "alert|protocol|handshake"

nmap \
  --script ssl-enum-ciphers \
  -p 4433 \
  localhost


# Step 6: How this maps to a real server

# Edit nginx.conf:
#   ssl_protocols TLSv1.2 TLSv1.3;
#   ssl_ciphers ECDHE-ECDSA-AES128-GCM-SHA256:ECDHE-RSA-AES128-GCM-SHA256:...;
#   ssl_prefer_server_ciphers off;
#   ssl_ecdh_curve X25519MLKEM768/P-384/X25519:P-256;
#   add_header Strict-Transport-Security "max-age=63072000" always;


# Verify your work

# read the negotiated protocol and cipher for a live connection
openssl s_client \
  -connect localhost:4433 \
  -tls1_3 \
  </dev/null 2>/dev/null \
  | grep -E "Protocol|Cipher"

# and produce a scan that shows TLS 1.3 alone is offered
# -p = protocols-only section
./testssl.sh/testssl.sh --quiet --color 0 -p localhost:4433 \
  | grep -iE "TLS 1|SSLv"
