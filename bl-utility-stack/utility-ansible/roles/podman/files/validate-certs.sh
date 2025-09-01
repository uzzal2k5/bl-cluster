#Using sha256sum
openssl x509 -noout -pubkey -in portainer.crt | openssl pkey -pubin -outform pem | sha256sum
openssl pkey -in portainer.key -pubout -outform pem | sha256sum

#Using MD5
openssl x509 -noout -modulus -in portainer.crt | openssl md5
openssl rsa -noout -modulus -in portainer.key | openssl md5