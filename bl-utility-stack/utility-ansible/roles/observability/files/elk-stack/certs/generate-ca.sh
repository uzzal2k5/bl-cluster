docker run --rm -v $PWD/certs:/certs docker.elastic.co/elasticsearch/elasticsearch:8.13.4 \
  bin/elasticsearch-certutil cert --silent \
  --pem --in /usr/share/elasticsearch/config/certificates.yml --out /certs/bundle.zip
