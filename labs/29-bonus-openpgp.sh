#!/usr/bin/env bash
# Bonus: A Personal Key Pair and Trust without a CA

cd ..
mkdir -p pgplab && cd pgplab


# Two keyrings so that you can be both people

mkdir -p alice bob
chmod 700 alice bob


# Step 1: Generate a personal key pair

gpg --homedir alice \
  --batch --pinentry-mode loopback --passphrase '' \
  --quick-generate-key 'Alice Example <alice@example.test>' \
    nistp384 default 1y

fpr=$(gpg --homedir alice --with-colons --fingerprint alice@example.test \
  | grep '^fpr:' | head -1 | cut -d: -f10)

gpg --homedir alice \
  --batch --pinentry-mode loopback --passphrase '' \
  --quick-add-key "$fpr" nistp384 encr 1y

gpg --homedir alice --list-keys


# Step 2: Export the public key

gpg --homedir alice --armor --export alice@example.test > alice.asc

head -1 alice.asc


# Step 3: Publish it

gpg --homedir alice --with-wkd-hash --list-keys alice@example.test

gpg --homedir bob --import alice.asc


# Step 4: The trust gap, made visible

gpg --homedir bob --list-keys


# Step 5: Sign a file, and see what a signature proves

echo "ship it" > release.txt

gpg --homedir alice \
  --batch --pinentry-mode loopback --passphrase '' \
  --armor --detach-sign release.txt

gpg --homedir bob --verify release.txt.asc release.txt

echo "ship it NOW" > release.txt

gpg --homedir bob --verify release.txt.asc release.txt

echo "ship it" > release.txt


# Step 6: Close the trust gap

gpg --homedir bob \
  --batch --pinentry-mode loopback --passphrase '' \
  --quick-generate-key 'Bob Example <bob@example.test>' \
    nistp384 default 1y

gpg --homedir alice --fingerprint alice@example.test

gpg --homedir bob \
  --batch --pinentry-mode loopback --passphrase '' \
  --quick-sign-key 09B33F07B48E38DCD5C835378DEB659E3A593974

gpg --homedir bob --verify release.txt.asc release.txt

gpg --homedir bob --list-signatures alice@example.test


# Step 7: Encrypt to a public key

echo "the maintenance window moves to 02:00" > note.txt

gpg --homedir bob --encrypt --armor \
  --recipient alice@example.test \
  --output note.asc note.txt

gpg --homedir alice \
  --batch --pinentry-mode loopback --passphrase '' \
  --decrypt note.asc


# Step 8: Sign your git commits

gpg --homedir alice --list-keys --keyid-format LONG alice@example.test

gpg --list-keys --keyid-format LONG you@example.com

git config --global user.signingkey YOUR_KEY_ID
git config --global commit.gpgsign true

git log --show-signature -1


# Step 9: Clean up

gpgconf --homedir alice --kill all
gpgconf --homedir bob --kill all

cd ..
rm -rf pgplab
