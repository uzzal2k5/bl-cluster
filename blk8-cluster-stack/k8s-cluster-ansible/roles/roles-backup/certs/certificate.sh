#sudo useradd -r -s /sbin/nologin etcd
sudo mkdir -p /var/lib/etcd /etc/etcd/pki
sudo chown -R etcd:etcd /var/lib/etcd /etc/etcd/pki
sudo chmod 700 /etc/etcd/pki
sudo chmod 600 /etc/etcd/pki/*.key
sudo chmod 644 /etc/etcd/pki/*.crt

rm -rf /var/lib/etcd/*