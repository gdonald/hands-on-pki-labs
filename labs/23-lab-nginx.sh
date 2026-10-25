#!/usr/bin/env bash
# Lab 18: Wire a Certificate into a Real Server (nginx)

ls a.key ca.crt int.crt srv2.crt

nginx -v


# Step 1: Build the chain file nginx will present

cat srv2.crt int.crt > fullchain.pem

grep -c "BEGIN CERTIFICATE" fullchain.pem


# Step 2: Write a minimal nginx config

cat > nginx.conf <<EOF
worker_processes 1;
daemon off;
error_log stderr info;
pid nginx.pid;
events { worker_connections 16; }
http {
  access_log off;
  client_body_temp_path tmp;
  proxy_temp_path tmp;
  fastcgi_temp_path tmp;
  uwsgi_temp_path tmp;
  scgi_temp_path tmp;

  server {
    listen 8443 ssl;
    server_name service.local;

    ssl_certificate     fullchain.pem;
    ssl_certificate_key a.key;

    ssl_protocols TLSv1.2 TLSv1.3;

    location / {
      add_header Content-Type text/plain;
      return 200 "served by nginx over TLS\n";
    }
  }
}
EOF

mkdir -p tmp logs


# Step 3: Start nginx (Terminal A)

nginx -p "$PWD/" -c nginx.conf


# Step 4: Connect with curl (Terminal B)

curl \
  --cacert ca.crt \
  --resolve service.local:8443:127.0.0.1 \
  https://service.local:8443/

openssl s_client \
  -connect 127.0.0.1:8443 \
  -servername service.local \
  -showcerts \
  </dev/null 2>/dev/null \
  | grep -c "BEGIN CERTIFICATE"


# Step 5: Break the chain the way real servers do

# Edit nginx.conf:
#   ssl_certificate srv2.crt;

openssl s_client \
  -connect 127.0.0.1:8443 \
  -servername service.local \
  -showcerts \
  </dev/null 2>/dev/null \
  | grep -c "BEGIN CERTIFICATE"

curl \
  --cacert ca.crt \
  --resolve service.local:8443:127.0.0.1 \
  https://service.local:8443/

# Edit nginx.conf:
#   ssl_certificate fullchain.pem;


# Verify your work

# the request succeeds
# served by nginx over TLS
curl \
  --cacert ca.crt \
  --resolve service.local:8443:127.0.0.1 \
  https://service.local:8443/

# both certificates are on the wire
# 2
openssl s_client \
  -connect 127.0.0.1:8443 \
  -servername service.local \
  -showcerts \
  </dev/null 2>/dev/null \
  | grep -c "BEGIN CERTIFICATE"
