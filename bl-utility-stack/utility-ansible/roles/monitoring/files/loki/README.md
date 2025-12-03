2️⃣ Directory Setup on Host (only MinIO mount + s3fs)

    # Mount point for MinIO bucket
    mkdir -p /mnt/minio-loki
    
    # s3fs password file
    echo "${MINIO_ACCESS_KEY}:${MINIO_SECRET_KEY}" > /root/.passwd-s3fs
    chmod 600 /root/.passwd-s3fs
