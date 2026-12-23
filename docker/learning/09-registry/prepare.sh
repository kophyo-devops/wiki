#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
for cmd in htpasswd openssl; do command -v "$cmd" >/dev/null; done
umask 077
mkdir .local
cd .local
mkdir auth certs
openssl req -x509 -newkey rsa:3072 -nodes -days 90 \
  -keyout ca.key -out ca.crt -subj '/CN=Docker Training Local CA' \
  -addext 'basicConstraints=critical,CA:TRUE' -addext 'keyUsage=critical,keyCertSign,cRLSign'
openssl req -new -newkey rsa:2048 -nodes -subj '/CN=localhost' \
  -out localhost.csr -keyout certs/server.key
printf '%s\n' 'subjectAltName=DNS:localhost,IP:127.0.0.1' \
  'basicConstraints=critical,CA:FALSE' 'extendedKeyUsage=serverAuth' > server.ext
openssl x509 -req -in localhost.csr -CA ca.crt -CAkey ca.key -CAcreateserial \
  -out certs/server.crt -days 30 -extfile server.ext
openssl verify -CAfile ca.crt -verify_hostname localhost certs/server.crt
htpasswd -Bc auth/registry.htpasswd learner
