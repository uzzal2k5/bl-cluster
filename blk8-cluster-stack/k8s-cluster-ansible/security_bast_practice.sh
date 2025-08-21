#!/usr/bin/env bash

chmod 600 .vault_pass.txt
# .gitignore
grep -qxF '.vault_pass.txt' .gitignore || echo '.vault_pass.txt' >> .gitignore

# Vault Password Encryption
ansible-vault encrypt group_vars/all/vault.yml
ansible-vault encrypt sudo_file



etcdctl \
  --endpoints="https://cmvolk8devmaster01.banglalink.net:2379,https://cmvolk8devmaster02.banglalink.net:2379,https://cmvolk8devmaster03.banglalink.net:2379" \
  --cacert=/etc/etcd/pki/ca.crt \
  --cert=/etc/etcd/pki/client.crt \
  --key=/etc/etcd/pki/client.key \
  endpoint status --write-out=table


[Unit]
Description=etcd key-value store
After=network.target

[Service]
Type=notify
ExecStart=/usr/bin/etcd \
  --name {{ inventory_hostname }} \
  --data-dir /var/lib/etcd \
  --listen-peer-urls https://{{ ansible_host }}:2380 \
  --listen-client-urls https://{{ ansible_host }}:2379,http://127.0.0.1:2379 \
  --advertise-client-urls https://{{ ansible_host }}:2379 \
  --initial-advertise-peer-urls https://{{ ansible_host }}:2380 \
  --initial-cluster etcd01=https://10.0.0.1:2380,etcd02=https://10.0.0.2:2380,etcd03=https://10.0.0.3:2380 \
  --initial-cluster-state new \
  --cert-file=/etc/etcd/pki/etcd.pem \
  --key-file=/etc/etcd/pki/etcd-key.pem \
  --trusted-ca-file=/etc/etcd/pki/ca.pem \
  --peer-cert-file=/etc/etcd/pki/etcd.pem \
  --peer-key-file=/etc/etcd/pki/etcd-key.pem \
  --peer-trusted-ca-file=/etc/etcd/pki/ca.pem \
  --peer-client-cert-auth \
  --client-cert-auth

Restart=on-failure
RestartSec=5s
LimitNOFILE=65536

[Install]
WantedBy=multi-user.target
