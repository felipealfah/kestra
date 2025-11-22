# Deploy Kestra com Docker e Terraform na DigitalOcean

Este repositório contém um projeto Terraform completo para automatizar o deploy de uma instância do [Kestra](https://kestra.io/) em um ambiente de produção na DigitalOcean.

A arquitetura provisionada inclui:
- Um **Droplet** (servidor) Ubuntu com Docker.
- Um **Banco de Dados PostgreSQL Gerenciado** para persistência de dados.
- Um **Space (Bucket)** para armazenamento de objetos (compatível com S3).
- Um **Firewall** para proteger o Droplet.
- **Nginx Proxy Manager** como proxy reverso para gerenciar o acesso e certificados SSL (HTTPS).
- **Kestra** rodando em um container Docker, conectado ao banco e ao bucket.

Observação: a imagem Docker utilizada para o Kestra é a LTS (`kestra/kestra:latest-lts`). Para outras imagens/tags disponíveis, consulte: https://hub.docker.com/r/kestra/kestra/tags

## Pré-requisitos

Antes de começar, você precisará de:
1.  **Conta na DigitalOcean**: Se não tiver uma, crie em [digitalocean.com](https://www.digitalocean.com/).
2.  **Terraform CLI**: Instalado na sua máquina local. [Instruções de instalação](https://learn.hashicorp.com/tutorials/terraform/install-cli).
3.  **Um Domínio Registrado**: Você precisará de um nome de domínio para apontar para a sua instância do Kestra.

---

## 1. Configuração Manual na DigitalOcean

Antes de executar o Terraform, alguns itens precisam ser criados manualmente no painel da DigitalOcean para obter as credenciais necessárias.

### 1.1. Chave SSH

1.  **Gere uma chave SSH** na sua máquina local, se ainda não tiver uma:
    ```bash
    ssh-keygen -t ed25519 -C "seu_email@exemplo.com"
    ```
2.  **Copie a sua chave pública**:

    Utilize o 'cat' para a leitura do arquivo .pub em ~/.ssh/

3.  **Adicione a chave à sua conta DigitalOcean**:
    - Vá para **Settings > Security**.
    - Na seção **SSH keys**, clique em **Add SSH Key** e cole o conteúdo da sua chave pública.
4.  **Obtenha a fingerprint da chave**: Após adicionar, a fingerprint será exibida.

### 1.2. Token da API da DigitalOcean

1.  No painel da DigitalOcean, vá para **API** (no final do menu à esquerda).
2.  Clique em **Generate New Token**.
3.  Dê um nome ao token (ex: `terraform-kestra-token`) e marque as permissões de **Write (Escrita)**.
4.  **⚠️ IMPORTANTE**: Copie o valor do token gerado e guarde-o em um local seguro. Ele não será exibido novamente.

### 1.3. Chaves de Acesso do Spaces (Access & Secret Key)

A opção para gerar chaves de acesso para os Spaces só aparece *depois* que você cria seu primeiro Space.
1.  **Crie um Space temporário**:
    - No menu, vá em **Spaces Object Storage > Access Keys**.
    - Gere as chaves de acesso
    - **⚠️ IMPORTANTE**: Copie a **Key** (`Access Key`) e o **Secret** (`Secret Key`) e guarde-os em um local seguro.

---

## 2. Deploy com Terraform

Com todas as credenciais em mãos, podemos executar o Terraform.

1.  **Clone este repositório**:
    ```bash
    git clone <url-do-seu-repositorio>
    cd <nome-do-repositorio>
    ```
2.  **Atualize o arquivo de variáveis**:
    Atualize um arquivo chamado `terraform.tfvars` e preencha-o com as credenciais que você gerou.

3.  **Inicialize e Aplique o Terraform**:
    ```bash
    # Inicializa o Terraform
    terraform init

    # Planeja as mudanças
    terraform plan

    # Aplica a configuração para criar a infraestrutura
    terraform apply
    ```
    Confirme a aplicação digitando `yes`. O processo levará alguns minutos. Ao final, o Terraform exibirá o endereço de IP do seu Droplet.

---

## 3. Configuração Pós-Deploy

A infraestrutura está no ar, agora faltam os passos finais.

### 3.1. Configure o DNS

1.  Vá até o painel de controle do seu provedor de domínio.
2.  Crie um registro do tipo **A** para o subdomínio que você definiu (ex: `kestra`).
3.  Aponte este registro para o **endereço de IP do Droplet** fornecido pelo Terraform.

### 3.2. Configure o Nginx Proxy Manager

1.  Acesse o painel do NPM usando o IP do Droplet na porta 81: `http://<seu-ip-aqui>:81`.
2.  Faça o login com as credenciais padrão:
    - **Email**: `admin@example.com`
    - **Senha**: `changeme`
3.  O sistema irá forçá-lo a criar um novo usuário e senha.
4.  Vá em **Hosts > Proxy Hosts** e clique em **Add Proxy Host**.
5.  Preencha os detalhes:
    - **Domain Names**: `kestra.seu-dominio.com`
    - **Forward Hostname / IP**: `kestra`
    - **Forward Port**: `8080`
6.  Vá para a aba **SSL**:
    - Selecione **"Request a new SSL Certificate"**.
    - Ative a opção **"Force SSL"**.
    - Clique em **Save**.

Após alguns instantes, seu Kestra estará acessível em `https://kestra.seu-dominio.com`.

---

## 4. Gerenciando a Infraestrutura

Para destruir toda a infraestrutura criada e evitar custos, execute:
```bash
terraform destroy
```

---

## Autor e Licença

- Construído por: Luíz Alméida (<contato@luizalmeida.me>).
- Uso: Este projeto é de uso exclusivo dos membros da comunidade TOPHAWKS.
- Licença: Consulte o arquivo `LICENSE` para os termos completos. Para uso fora da comunidade TOPHAWKS, solicite autorização ao autor.
