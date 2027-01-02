#!/usr/bin/env bash
# Bonus: SSH Keys and a Certificate Authority without X.509

ssh -V

mkdir -p sshlab && cd sshlab


# Step 1: Generate an EC P-384 key pair

ssh-keygen -t ecdsa -b 384 -f id_ecdsa -N '' -C "you@laptop"

ssh-keygen -l -f id_ecdsa.pub

cat id_ecdsa.pub

head -1 id_ecdsa

openssl pkey -in id_ecdsa -noout

ssh-keygen -e -m PKCS8 -f id_ecdsa.pub > id_ecdsa.pem

openssl pkey -pubin -in id_ecdsa.pem -noout -text | head -1


# Step 2: Put the key on a server and prove it works

ssh-keygen -t ecdsa -b 384 -f host_ecdsa -N '' -C "lab host key"

cp id_ecdsa.pub authorized_keys
chmod 600 authorized_keys

cat > sshd_config <<EOF
Port 2222
ListenAddress 127.0.0.1
HostKey $PWD/host_ecdsa
AuthorizedKeysFile $PWD/authorized_keys
PasswordAuthentication no
UsePAM no
PerSourcePenalties no
PidFile $PWD/sshd.pid
LogLevel VERBOSE
EOF

/usr/sbin/sshd -f "$PWD/sshd_config" -t

/usr/sbin/sshd -f "$PWD/sshd_config" -D -e

ssh -v -p 2222 \
  -i "$PWD/id_ecdsa" \
  -o IdentitiesOnly=yes \
  -o UserKnownHostsFile="$PWD/known_hosts" \
  "$USER"@127.0.0.1 \
  "echo connected as \$(id -un)"


# Step 4: Become an SSH certificate authority

ssh-keygen -t ecdsa -b 384 -f user_ca -N '' -C "lab user CA"
ssh-keygen -t ecdsa -b 384 -f host_ca -N '' -C "lab host CA"

ssh-keygen -s user_ca \
  -I "you@laptop" \
  -n "$USER" \
  -V +24h \
  -z 1 \
  id_ecdsa.pub

ssh-keygen -L -f id_ecdsa-cert.pub

: > authorized_keys

cat > sshd_config <<EOF
Port 2222
ListenAddress 127.0.0.1
HostKey $PWD/host_ecdsa
AuthorizedKeysFile $PWD/authorized_keys
TrustedUserCAKeys $PWD/user_ca.pub
PasswordAuthentication no
UsePAM no
PerSourcePenalties no
PidFile $PWD/sshd.pid
LogLevel VERBOSE
EOF

/usr/sbin/sshd -f "$PWD/sshd_config" -D -e

ssh -p 2222 \
  -i "$PWD/id_ecdsa" \
  -o IdentitiesOnly=yes \
  -o UserKnownHostsFile="$PWD/known_hosts" \
  "$USER"@127.0.0.1 \
  "echo in, by certificate"


# Step 5: A host certificate, and the end of the fingerprint prompt

ssh-keygen -s host_ca \
  -I "lab-host" \
  -h \
  -n "localhost,127.0.0.1" \
  -V +52w \
  host_ecdsa.pub

cat > sshd_config <<EOF
Port 2222
ListenAddress 127.0.0.1
HostKey $PWD/host_ecdsa
HostCertificate $PWD/host_ecdsa-cert.pub
AuthorizedKeysFile $PWD/authorized_keys
TrustedUserCAKeys $PWD/user_ca.pub
PasswordAuthentication no
UsePAM no
PerSourcePenalties no
PidFile $PWD/sshd.pid
LogLevel VERBOSE
EOF

printf '@cert-authority [localhost]:2222 %s\n' \
  "$(cat host_ca.pub)" > known_hosts

cat known_hosts

ssh -v -p 2222 \
  -i "$PWD/id_ecdsa" \
  -o IdentitiesOnly=yes \
  -o UserKnownHostsFile="$PWD/known_hosts" \
  -o StrictHostKeyChecking=yes \
  "$USER"@localhost \
  "echo host verified by certificate" 2>&1 \
  | grep \
    -e 'Server host certificate' \
    -e 'is known and matches' \
    -e 'Found CA key' \
    -e '^host verified'


# Step 6: Expiry and revocation

ssh-keygen -s user_ca \
  -I "expired-demo" \
  -n "$USER" \
  -V -2h:-1h \
  -z 2 \
  id_ecdsa.pub

ssh -p 2222 \
  -i "$PWD/id_ecdsa" \
  -o IdentitiesOnly=yes \
  -o UserKnownHostsFile="$PWD/known_hosts" \
  "$USER"@localhost \
  "echo should not print"

ssh-keygen -s user_ca \
  -I "you@laptop" \
  -n "$USER" \
  -V +24h \
  -z 1 \
  id_ecdsa.pub

ssh-keygen -k -f revoked.krl -s user_ca id_ecdsa-cert.pub

ssh-keygen -Q -l -f revoked.krl

ssh-keygen -Q -f revoked.krl id_ecdsa-cert.pub

cat > sshd_config <<EOF
Port 2222
ListenAddress 127.0.0.1
HostKey $PWD/host_ecdsa
HostCertificate $PWD/host_ecdsa-cert.pub
AuthorizedKeysFile $PWD/authorized_keys
TrustedUserCAKeys $PWD/user_ca.pub
RevokedKeys $PWD/revoked.krl
PasswordAuthentication no
UsePAM no
PerSourcePenalties no
PidFile $PWD/sshd.pid
LogLevel VERBOSE
EOF

ssh -p 2222 \
  -i "$PWD/id_ecdsa" \
  -o IdentitiesOnly=yes \
  -o UserKnownHostsFile="$PWD/known_hosts" \
  "$USER"@localhost \
  "echo should not print"


# Step 7: Sign a file with the key you already have

echo "maintenance window moves to 02:00" > notice.txt

ssh-keygen -Y sign -f id_ecdsa -n file notice.txt

cat notice.txt.sig

printf '%s %s\n' "you@laptop" "$(cat id_ecdsa.pub)" > allowed_signers

ssh-keygen -Y verify \
  -f allowed_signers \
  -I "you@laptop" \
  -n file \
  -s notice.txt.sig \
  < notice.txt

printf 'maintenance window moves to 04:00\n' \
  | ssh-keygen -Y verify \
      -f allowed_signers \
      -I "you@laptop" \
      -n file \
      -s notice.txt.sig


# Step 8: Stop the server and clean up

cd .. && rm -rf sshlab
