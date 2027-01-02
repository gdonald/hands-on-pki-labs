#!/usr/bin/env bash
# Lab 6: Path Length and How Deep a Hierarchy Can Go

ls a.key


# Step 1: A root that limits depth

openssl genpkey \
  -algorithm EC \
  -pkeyopt ec_paramgen_curve:P-384 \
  -out pl-root.key

openssl req \
  -x509 \
  -new \
  -sha384 \
  -key pl-root.key \
  -days 3650 \
  -subj "/CN=Depth Root CA" \
  -addext "basicConstraints=critical,CA:TRUE,pathlen:2" \
  -addext "keyUsage=critical,keyCertSign,cRLSign" \
  -out pl-root.crt

openssl x509 \
  -in pl-root.crt \
  -noout \
  -ext basicConstraints


# Step 2: The first intermediate, one level down

openssl genpkey \
  -algorithm EC \
  -pkeyopt ec_paramgen_curve:P-384 \
  -out pl-a.key

openssl req \
  -new \
  -sha384 \
  -key pl-a.key \
  -subj "/CN=Depth CA A" \
  -out pl-a.csr

openssl x509 \
  -req \
  -sha384 \
  -in pl-a.csr \
  -CA pl-root.crt \
  -CAkey pl-root.key \
  -CAcreateserial \
  -days 1825 \
  -extfile <(printf "%s\n" \
      "basicConstraints=critical,CA:TRUE,pathlen:1" \
      "keyUsage=critical,keyCertSign,cRLSign") \
  -out pl-a.crt


# Step 3: The second intermediate, which may not delegate

openssl genpkey \
  -algorithm EC \
  -pkeyopt ec_paramgen_curve:P-384 \
  -out pl-b.key

openssl req \
  -new \
  -sha384 \
  -key pl-b.key \
  -subj "/CN=Depth CA B" \
  -out pl-b.csr

openssl x509 \
  -req \
  -sha384 \
  -in pl-b.csr \
  -CA pl-a.crt \
  -CAkey pl-a.key \
  -CAcreateserial \
  -days 1825 \
  -extfile <(printf "%s\n" \
      "basicConstraints=critical,CA:TRUE,pathlen:0" \
      "keyUsage=critical,keyCertSign,cRLSign") \
  -out pl-b.crt

for c in pl-root pl-a pl-b; do
  printf '%-8s ' "$c"
  openssl x509 -in "$c.crt" -noout -ext basicConstraints | tail -1
done


# Step 4: A server certificate two intermediates down

openssl req \
  -new \
  -sha384 \
  -key a.key \
  -subj "/CN=deep.local" \
  -out pl-srv.csr

openssl x509 \
  -req \
  -sha384 \
  -in pl-srv.csr \
  -CA pl-b.crt \
  -CAkey pl-b.key \
  -CAcreateserial \
  -days 365 \
  -extfile <(printf "%s\n" \
      "subjectAltName=DNS:deep.local" \
      "basicConstraints=critical,CA:FALSE" \
      "extendedKeyUsage=serverAuth") \
  -out pl-srv.crt

cat pl-a.crt pl-b.crt > pl-chain.pem

openssl verify \
  -CAfile pl-root.crt \
  -untrusted pl-chain.pem \
  pl-srv.crt


# Step 5: Sign a third intermediate anyway

openssl genpkey \
  -algorithm EC \
  -pkeyopt ec_paramgen_curve:P-384 \
  -out pl-c.key

openssl req \
  -new \
  -sha384 \
  -key pl-c.key \
  -subj "/CN=Depth CA C" \
  -out pl-c.csr

openssl x509 \
  -req \
  -sha384 \
  -in pl-c.csr \
  -CA pl-b.crt \
  -CAkey pl-b.key \
  -CAcreateserial \
  -days 1825 \
  -extfile <(printf "%s\n" \
      "basicConstraints=critical,CA:TRUE" \
      "keyUsage=critical,keyCertSign,cRLSign") \
  -out pl-c.crt


# Step 6: Watch validation refuse it

openssl req \
  -new \
  -sha384 \
  -key a.key \
  -subj "/CN=toodeep.local" \
  -out pl-too-deep.csr

openssl x509 \
  -req \
  -sha384 \
  -in pl-too-deep.csr \
  -CA pl-c.crt \
  -CAkey pl-c.key \
  -CAcreateserial \
  -days 365 \
  -extfile <(printf "%s\n" \
      "subjectAltName=DNS:toodeep.local" \
      "basicConstraints=critical,CA:FALSE" \
      "extendedKeyUsage=serverAuth") \
  -out pl-too-deep.crt

cat pl-a.crt pl-b.crt pl-c.crt > pl-chain4.pem

openssl verify \
  -CAfile pl-root.crt \
  -untrusted pl-chain4.pem \
  pl-too-deep.crt


# Verify your work

openssl verify \
  -CAfile pl-root.crt \
  -untrusted pl-chain.pem \
  pl-c.crt

openssl verify -CAfile pl-root.crt -untrusted pl-chain.pem \
  pl-srv.crt > /dev/null 2>&1
echo "legal chain: $?"
