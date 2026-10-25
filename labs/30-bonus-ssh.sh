#!/usr/bin/env bash
# Bonus: SSH Keys and a Certificate Authority without X.509

ssh -V

mkdir -p sshlab && cd sshlab


# Step 1: Generate an Ed25519 key pair

ssh-keygen -t ed25519 -f id_ed25519 -N '' -C "you@laptop"

ssh-keygen -l -f id_ed25519.pub

cat id_ed25519.pub

head -1 id_ed25519

openssl pkey -in id_ed25519 -noout

ssh-keygen -e -m PKCS8 -f id_ed25519.pub


# Step 2: Put the key on a server and prove it works

ssh-keygen -t ed25519 -f host_ed25519 -N '' -C "lab host key"

cp id_ed25519.pub authorized_keys
chmod 600 authorized_keys

cat > sshd_config <<EOF
Port 2222
ListenAddress 127.0.0.1
HostKey $PWD/host_ed25519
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
  -i "$PWD/id_ed25519" \
  -o IdentitiesOnly=yes \
  -o UserKnownHostsFile="$PWD/known_hosts" \
  "$USER"@127.0.0.1 \
  "echo connected as \$(id -un)"


# Step 4: Become an SSH certificate authority

ssh-keygen -t ed25519 -f user_ca -N '' -C "lab user CA"
ssh-keygen -t ed25519 -f host_ca -N '' -C "lab host CA"

ssh-keygen -s user_ca \
  -I "you@laptop" \
  -n "$USER" \
  -V +24h \
  -z 1 \
  id_ed25519.pub

ssh-keygen -L -f id_ed25519-cert.pub

: > authorized_keys

cat > sshd_config <<EOF
Port 2222
ListenAddress 127.0.0.1
HostKey $PWD/host_ed25519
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
  -i "$PWD/id_ed25519" \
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
  host_ed25519.pub

cat > sshd_config <<EOF
Port 2222
ListenAddress 127.0.0.1
HostKey $PWD/host_ed25519
HostCertificate $PWD/host_ed25519-cert.pub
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
  -i "$PWD/id_ed25519" \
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
  id_ed25519.pub

ssh -p 2222 \
  -i "$PWD/id_ed25519" \
  -o IdentitiesOnly=yes \
  -o UserKnownHostsFile="$PWD/known_hosts" \
  "$USER"@localhost \
  "echo should not print"

ssh-keygen -s user_ca \
  -I "you@laptop" \
  -n "$USER" \
  -V +24h \
  -z 1 \
  id_ed25519.pub

ssh-keygen -k -f revoked.krl -s user_ca id_ed25519-cert.pub

ssh-keygen -Q -l -f revoked.krl

ssh-keygen -Q -f revoked.krl id_ed25519-cert.pub

cat > sshd_config <<EOF
Port 2222
ListenAddress 127.0.0.1
HostKey $PWD/host_ed25519
HostCertificate $PWD/host_ed25519-cert.pub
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
  -i "$PWD/id_ed25519" \
  -o IdentitiesOnly=yes \
  -o UserKnownHostsFile="$PWD/known_hosts" \
  "$USER"@localhost \
  "echo should not print"


# Step 7: Sign a file with the key you already have

echo "maintenance window moves to 02:00" > notice.txt

ssh-keygen -Y sign -f id_ed25519 -n file notice.txt

cat notice.txt.sig

printf '%s %s\n' "you@laptop" "$(cat id_ed25519.pub)" > allowed_signers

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
