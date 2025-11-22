#!/bin/bash
# Instala o Docker e o Docker Compose
apt-get update -y
apt-get install -y apt-transport-https ca-certificates curl software-properties-common
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null
apt-get update -y
apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin

# Cria as pastas necessárias
mkdir -p /opt/kestra-prod/data
mkdir -p /opt/nginx-proxy-manager/data
mkdir -p /opt/nginx-proxy-manager/letsencrypt

# Cria o docker-compose.yml
cat <<EOT > /opt/kestra-prod/docker-compose.yml
services:
  kestra:
    image: kestra/kestra:latest-lts
    restart: always
    volumes:
      - ./data:/app/data
    networks:
      - kestra-net
    command: ["server", "standalone"]
    environment:
      KESTRA_CONFIGURATION: |
        kestra:
          repository:
            type: postgres
          queue:
            type: postgres
          storage:
            type: s3
            s3:
              bucket: ${bucket_name}
              region: ${bucket_region}
              endpoint: https://${bucket_endpoint}
              accessKey: ${spaces_key}
              secretKey: ${spaces_secret}
        datasources:
          postgres:
            url: jdbc:postgresql://${db_host}:${db_port}/${db_name}?sslmode=require
            driverClassName: org.postgresql.Driver
            username: ${db_user}
            password: ${db_password}

  nginx-proxy-manager:
    image: 'jc21/nginx-proxy-manager:latest'
    restart: always
    ports:
      - '80:80'
      - '81:81'
      - '443:443'
    volumes:
      - /opt/nginx-proxy-manager/data:/data
      - /opt/nginx-proxy-manager/letsencrypt:/etc/letsencrypt
    networks:
      - kestra-net

networks:
  kestra-net:
    driver: bridge
EOT

# Inicia os containers
cd /opt/kestra-prod && docker compose up -d