#!/usr/bin/env bash
# Lab 19: Automate Issuance with ACME (a Local Let's Encrypt)


# Step 1: Start the ACME CA

git clone https://github.com/gdonald/pebble
cd pebble

cat > docker-compose.override.yml <<'EOF'
services:
  pebble:
    environment:
      - PEBBLE_VA_NOSLEEP=1
EOF

docker compose up -d
cd ..


# Step 2: Write the challenge hooks

mkdir -p acme-lab && cd acme-lab

cat > auth-hook.sh <<'EOF'
#!/bin/sh
curl -s -X POST http://localhost:8055/set-txt \
  -d "{\"host\":\"_acme-challenge.${CERTBOT_DOMAIN}.\",
\"value\":\"${CERTBOT_VALIDATION}\"}"
EOF

cat > cleanup-hook.sh <<'EOF'
#!/bin/sh
curl -s -X POST http://localhost:8055/clear-txt \
  -d "{\"host\":\"_acme-challenge.${CERTBOT_DOMAIN}.\"}"
EOF

chmod +x auth-hook.sh cleanup-hook.sh


# Step 3: Request a certificate over ACME

REQUESTS_CA_BUNDLE="$PWD/../pebble/test/certs/pebble.minica.pem" \
certbot certonly \
  --server https://localhost:14000/dir \
  --manual \
  --preferred-challenges dns \
  --manual-auth-hook "$PWD/auth-hook.sh" \
  --manual-cleanup-hook "$PWD/cleanup-hook.sh" \
  --config-dir "$PWD/config" \
  --work-dir "$PWD/work" \
  --logs-dir "$PWD/logs" \
  --agree-tos \
  -m dev@lab.local \
  --no-eff-email \
  -d certs.lab.local


# Step 4: Look at what ACME issued

openssl x509 \
  -in config/live/certs.lab.local/cert.pem \
  -noout \
  -subject \
  -issuer \
  -dates \
  -ext subjectAltName


# Step 5: Verify the chain against the CA's root

curl \
  -sk \
  https://localhost:15000/roots/0 \
  -o pebble-root.pem

head -1 pebble-root.pem

openssl verify \
  -CAfile pebble-root.pem \
  -untrusted config/live/certs.lab.local/chain.pem \
  config/live/certs.lab.local/cert.pem


# Step 6: Renewal is the same exchange

REQUESTS_CA_BUNDLE="$PWD/../pebble/test/certs/pebble.minica.pem" \
certbot renew \
  --force-renewal \
  --config-dir "$PWD/config" \
  --work-dir "$PWD/work" \
  --logs-dir "$PWD/logs"


# Step 7: Stop the ACME CA

(cd ../pebble && docker compose down)


# Verify your work

# the CA issued the certificate, but you did not sign it locally
openssl x509 \
  -in config/live/certs.lab.local/cert.pem \
  -noout \
  -issuer
# issuer=CN=Pebble Intermediate CA ...

# and it chains to the CA's root
openssl verify \
  -CAfile pebble-root.pem \
  -untrusted config/live/certs.lab.local/chain.pem \
  config/live/certs.lab.local/cert.pem
# config/live/certs.lab.local/cert.pem: OK
