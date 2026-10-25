#!/usr/bin/env bash
# Lab 20: Decrypt Your Own TLS with a Key-Log File

ls a.key ca.crt fullchain.pem

tshark -v | head -1


# Step 1: Start the server (Terminal A)

openssl s_server \
  -accept 4433 \
  -cert fullchain.pem \
  -key a.key \
  -www


# Step 2: Find your loopback interface and start capturing (Terminal B)

tshark -D

tshark \
  -i lo0 \
  -f "tcp port 4433" \
  -w tls.pcap


# Step 3: Make one request that logs its keys (Terminal C)

printf 'GET / HTTP/1.0\r\n\r\n' \
  | openssl s_client \
      -connect localhost:4433 \
      -servername localhost \
      -CAfile ca.crt \
      -keylogfile keylog.txt \
      -quiet \
      2>/dev/null

grep TRAFFIC_SECRET keylog.txt | cut -d' ' -f1


# Step 4: Confirm the capture is opaque

tshark \
  -r tls.pcap \
  -Y http

tshark \
  -r tls.pcap \
  -Y "tls.handshake.type == 1" \
  -V \
  | grep -i "server name"


# Step 5: Decrypt with the key log

tshark \
  -r tls.pcap \
  -o tls.keylog_file:"$PWD/keylog.txt" \
  -o http.desegment_body:FALSE \
  -Y http

tshark \
  -r tls.pcap \
  -o tls.keylog_file:"$PWD/keylog.txt" \
  -o http.desegment_body:FALSE \
  -Y "http.request || http.response" \
  -T fields \
  -e http.request.method \
  -e http.request.uri \
  -e http.response.code

tshark \
  -r tls.pcap \
  -o tls.keylog_file:"$PWD/keylog.txt" \
  -Y "tls.handshake.type == 11" \
  -T fields \
  -e x509sat.uTF8String


# Step 6: Stop and note the real-world version

# curl must use OpenSSL/GnuTLS, not macOS system LibreSSL
SSLKEYLOGFILE="$PWD/keylog.txt" curl \
  https://example.com/ \
  -o /dev/null
# or launch Chrome/Firefox from a shell with SSLKEYLOGFILE set,
# then browse


# Verify your work

# empty
tshark \
  -r tls.pcap \
  -Y http

# shows the request and the response
tshark \
  -r tls.pcap \
  -o tls.keylog_file:"$PWD/keylog.txt" \
  -o http.desegment_body:FALSE \
  -Y http
