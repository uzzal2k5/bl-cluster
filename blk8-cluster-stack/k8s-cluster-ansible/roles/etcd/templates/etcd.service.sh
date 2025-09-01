[Unit]
Description=etcd key-value store
Documentation=https://etcd.io/docs/
After=network.target
Wants=network-online.target

[Service]
Type=notify
User=etcd
Group=etcd

ExecStart=/usr/local/bin/etcd \
  --name cmvolk8devmaster01 \
  --data-dir /var/lib/etcd \
  --initial-advertise-peer-urls https://cmvolk8devmaster01.banglalink.net:2380 \
  --listen-peer-urls https://0.0.0.0:2380 \
  --listen-client-urls https://0.0.0.0:2379 \
  --advertise-client-urls https://cmvolk8devmaster01.banglalink.net:2379 \
  --initial-cluster cmvolk8devmaster01=https://cmvolk8devmaster01.banglalink.net:2380,cmvolk8devmaster02=https://cmvolk8devmaster02.banglalink.net:2380,cmvolk8devmaster03=https://cmvolk8devmaster03.banglalink.net:2380 \
  --initial-cluster-state new \
  --client-cert-auth \
  --trusted-ca-file=/etc/etcd/pki/ca.crt \
  --cert-file=/etc/etcd/pki/client.crt \
  --key-file=/etc/etcd/pki/client.key \
  --peer-client-cert-auth \
  --peer-trusted-ca-file=/etc/etcd/pki/ca.crt \
  --peer-cert-file=/etc/etcd/pki/peer.crt \
  --peer-key-file=/etc/etcd/pki/peer.key \
  --logger=zap \
  --log-level=info

Restart=on-failure
RestartSec=5s
LimitNOFILE=65536

[Install]
WantedBy=multi-user.target
