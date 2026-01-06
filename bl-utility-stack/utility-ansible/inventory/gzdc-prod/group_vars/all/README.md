
    ansible-vault encrypt_string 'MySecret123!' --name 'vault_harbor_password'



    ansible-vault encrypt_string 'QsFWRV025tjHM@sT3r' --name 'postgres_password'
    ansible-vault encrypt_string 'QsFR3pl1RV025tjHM@sT3r' --name 'repl_password'


    repl_password: "QsFR3pl1RV025tjHM@sT3r"
    postgres_password: "QsFWRV025tjHM@sT3r"


# kc_auth_client_secret=49z9TVSrKs3TsXvp2SWs9ift2XpEjPcI
ansible-vault encrypt_string '49z9TVSrKs3TsXvp2SWs9ift2XpEjPcI' --name 'kc_auth_client_secret'