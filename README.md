# Hands-on PKI labs

The commands from every lab in the book *Certificates, TLS, and OpenSSL*, by
Greg Donald, one shell script per lab. The book's website is
[handsonpki.com](https://handsonpki.com).

Copy commands from these scripts instead of from the book. When you copy from a
PDF, the viewer can add text that is not part of the command, drop lines, or
break a long line in two. These scripts are generated from the same source as
the book, so their commands match the printed ones.

## Using the scripts

Each script holds one lab's commands in reading order. Each step's commands
follow a comment with that step's heading from the book.

Copy one step at a time while you read the step in the book. Do not run a script
as a whole. Some steps start a server that keeps running in one terminal while
the next step connects to it from another, and some steps fail on purpose to
show you an error.

The labs build on each other. Work in one `certs` directory, as Lab 1 sets up,
and do the labs in order.

## Requirements

OpenSSL 3.5 or newer and a Unix-like shell. Later labs need more tools, and
each lab lists what it needs.

On Windows, use the Windows Subsystem for Linux (WSL). The scripts keep Unix
line endings even in a clone made on the Windows side, so bash in WSL can read
them from either place.

## Which script is which

The file names follow the book's chapter order, so the number in a file name is
not the lab number.

| Script | Lab |
| --- | --- |
| `labs/06-lab-keys.sh` | Lab 1 |
| `labs/07-lab-self-signed.sh` | Lab 2 |
| `labs/08-lab-san.sh` | Lab 3 |
| `labs/09-lab-your-own-ca.sh` | Lab 4 |
| `labs/10-lab-intermediate.sh` | Lab 5 |
| `labs/11-lab-pathlen.sh` | Lab 6 |
| `labs/12-lab-live-handshake.sh` | Lab 7 |
| `labs/13-lab-conversions.sh` | Lab 8 |
| `labs/14-lab-passphrases.sh` | Lab 9 |
| `labs/15-lab-renewal.sh` | Lab 10 |
| `labs/16-lab-diagnosis.sh` | Lab 11 |
| `labs/17-lab-mtls.sh` | Lab 12 |
| `labs/18-lab-gateway-prep.sh` | Lab 13 |
| `labs/19-lab-real-ca.sh` | Lab 14 |
| `labs/20-lab-revocation.sh` | Lab 15 |
| `labs/21-lab-keytool.sh` | Lab 16 |
| `labs/22-lab-wildcards.sh` | Lab 17 |
| `labs/23-lab-nginx.sh` | Lab 18 |
| `labs/24-lab-acme.sh` | Lab 19 |
| `labs/25-lab-keylog.sh` | Lab 20 |
| `labs/26-lab-hardening.sh` | Lab 21 |
| `labs/27-lab-postquantum.sh` | Lab 22 |
| `labs/28-lab-capstone.sh` | Capstone |
| `labs/29-bonus-openpgp.sh` | Bonus: OpenPGP |
| `labs/30-bonus-ssh.sh` | Bonus: SSH |

## Videos

Eight videos show parts of these labs. Each one has an article with the same
commands, ready to copy.

| Video | Article | Lab | Script |
| --- | --- | --- | --- |
| [Fix "certificate has expired" with OpenSSL and certbot](https://youtu.be/GAlTmNOHRBo) | [Article](https://handsonpki.com/fix/certificate-has-expired/) | Lab 11 | `labs/16-lab-diagnosis.sh` |
| [Fix ERR_CERT_COMMON_NAME_INVALID and "hostname mismatch"](https://youtu.be/2prg1Gmzp6s) | [Article](https://handsonpki.com/fix/hostname-mismatch/) | Lab 11 | `labs/16-lab-diagnosis.sh` |
| [Fix "unable to get local issuer certificate"](https://youtu.be/LjvWbGQ3FoA) | [Article](https://handsonpki.com/fix/unable-to-get-local-issuer-certificate/) | Lab 11 | `labs/16-lab-diagnosis.sh` |
| [Fix nginx "key values mismatch"](https://youtu.be/kD6AdgLQWDA) | [Article](https://handsonpki.com/fix/key-values-mismatch/) | Lab 11 | `labs/16-lab-diagnosis.sh` |
| [Set Up HTTPS in nginx and Test It](https://youtu.be/r2r0e95aX4U) | [Article](https://handsonpki.com/guide/nginx-https/) | Lab 18 | `labs/23-lab-nginx.sh` |
| [Renew a TLS Certificate Without Downtime](https://youtu.be/YLReVyY0IKs) | [Article](https://handsonpki.com/guide/renew-tls-certificate/) | Lab 10 | `labs/15-lab-renewal.sh` |
| [Set Up Mutual TLS (mTLS) in nginx](https://youtu.be/iwB1w3fMt-c) | [Article](https://handsonpki.com/guide/nginx-mutual-tls/) | Lab 12 | `labs/17-lab-mtls.sh` |
| [Decrypt Your Own TLS Traffic with Wireshark](https://youtu.be/Xxr6ojIqPW0) | [Article](https://handsonpki.com/guide/decrypt-tls-wireshark/) | Lab 20 | `labs/25-lab-keylog.sh` |

## License

MIT No Attribution. Use, copy, and change these commands for any purpose
without credit. See [LICENSE](LICENSE).
