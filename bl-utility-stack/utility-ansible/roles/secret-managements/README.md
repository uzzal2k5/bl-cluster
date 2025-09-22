####  Before RUn secret Management  Set  require values [password] for podman_credentials into  *defaults/main.yml*


    Example :
        # Application credentials (stored securely, use Ansible Vault!)
        podman_credentials:
          - { name: "kc_db_password", value: "Y187p[=mAA9?t=O," }
          - { name: "kc_admin_password", value: "Y187p[=mAA9?t=O," }
          - { name: "gf_admin_password", value: "Y187p[=mAA9?t=O," }
          - { name: "p12_store_password", value: "Y187p[=mAA9?t=O," }
          - { name: "jks_store_password", value: "Y187p[=mAA9?t=O," }
          - { name: "jenkins_admin_password", value: "Y187p[=mAA9?t=O," }

        # Certificate and keystore secrets
        podman_certificates:
          - { name: "blk-ca", src: "./certs/ssl-certs/ca.crt" }
          - { name: "blk-cert", src: "./certs/ssl-certs/blcert.crt" }
          - { name: "blk-key", src: "./certs/ssl-certs/blcert.key" }
          - { name: "keycloak-keystore", src: "./certs/keystore/keycloak.jks" }
          - { name: "jenkins-keystore", src: "./certs/keystore/jenkins.jks" }
