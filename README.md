# Planka - Deploy no QuaveCloud

Este repositório contém a configuração para deploy do [Planka](https://planka.app/) no QuaveCloud usando PostgreSQL compartilhado.

## Sobre o Planka

Planka é uma alternativa open-source ao Trello para gerenciamento de projetos usando boards Kanban.

## Arquitetura

- **Aplicação**: Planka v2.0.0-rc.4 (imagem oficial do GitHub Container Registry)
- **Banco de Dados**: PostgreSQL compartilhado no ambiente n8n-db do QuaveCloud
- **Porta Interna**: 1337
- **Storage**: Volumes persistentes ou S3 (configurável)

## Pré-requisitos

1. Conta no QuaveCloud
2. Acesso ao PostgreSQL no ambiente `n8n-db`
3. Git configurado para push no repositório

## Setup Inicial

### 1. Preparar o Banco de Dados

Conecte-se ao PostgreSQL no ambiente `n8n-db` e crie o database para o Planka:

```sql
CREATE DATABASE planka;
```

Anote as credenciais de conexão:
- Host
- Porta
- Usuário
- Senha

### 2. Gerar SECRET_KEY

Gere uma chave secreta segura para criptografia:

```bash
openssl rand -hex 32
```

Guarde esta chave para configurar no QuaveCloud.

### 3. Preparar Variáveis de Ambiente

Consulte o arquivo `env.example` para ver todas as variáveis disponíveis. As variáveis **obrigatórias** são:

```env
BASE_URL=https://seu-app.quave.cloud
DATABASE_URL=postgresql://usuario:senha@host:porta/planka
SECRET_KEY=sua_chave_gerada
```

Variáveis **recomendadas** para primeiro acesso:

```env
DEFAULT_ADMIN_EMAIL=seu-email@example.com
DEFAULT_ADMIN_PASSWORD=senha_segura
DEFAULT_ADMIN_NAME=Seu Nome
DEFAULT_ADMIN_USERNAME=admin
```

## Deploy no QuaveCloud

### Passo 1: Criar o App

No QuaveCloud, crie um novo app com as seguintes configurações:

- **Nome**: planka (ou nome de sua preferência)
- **Tipo**: Docker
- **Repositório**: URL do seu repositório Git
- **Branch**: main (ou sua branch principal)
- **Dockerfile**: `Dockerfile` (na raiz da pasta planka-docker)

### Passo 2: Configurar Variáveis de Ambiente

No painel do QuaveCloud, configure as variáveis de ambiente:

#### Obrigatórias:

```
BASE_URL=https://planka.quave.cloud
DATABASE_URL=postgresql://usuario:senha@n8n-db-host:5432/planka
SECRET_KEY=sua_chave_gerada_com_openssl
TRUST_PROXY=true
```

#### Recomendadas:

```
DEFAULT_ADMIN_EMAIL=admin@quave.cloud
DEFAULT_ADMIN_PASSWORD=senha_forte_aqui
DEFAULT_ADMIN_NAME=Administrator
DEFAULT_ADMIN_USERNAME=admin
LOG_LEVEL=warn
```

### Passo 3: Configurar Porta

Configure a aplicação para expor a porta **1337** (porta interna do Planka).

### Passo 4: Configurar Volumes (Opcional)

Se optar por armazenar arquivos localmente (não S3), configure os seguintes volumes persistentes:

```
/app/public/favicons
/app/public/user-avatars
/app/public/background-images
/app/private/attachments
```

**Nota**: Para produção, recomenda-se usar S3 para melhor escalabilidade e backup.

### Passo 5: Deploy

1. Faça commit das alterações:
   ```bash
   git add .
   git commit -m "Setup Planka para QuaveCloud"
   git push origin main
   ```

2. No QuaveCloud, inicie o deploy do app.

3. Aguarde o build e deploy serem concluídos.

## Primeiro Acesso

Após o deploy bem-sucedido:

1. Acesse a URL configurada em `BASE_URL`
2. Faça login com as credenciais configuradas em `DEFAULT_ADMIN_*`
3. Altere a senha do administrador
4. Configure as preferências do sistema

## Configurações Opcionais

### Notificações por Email (SMTP)

Para habilitar notificações por email, adicione as variáveis:

```env
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USER=seu-email@gmail.com
SMTP_PASSWORD=sua-senha
SMTP_FROM="Planka" <noreply@quave.cloud>
SMTP_SECURE=true
```

### Armazenamento S3

Para usar S3 em vez de volumes locais:

```env
S3_ENDPOINT=https://s3.amazonaws.com
S3_REGION=us-east-1
S3_ACCESS_KEY_ID=sua_access_key
S3_SECRET_ACCESS_KEY=sua_secret_key
S3_BUCKET=planka-uploads
```

Para MinIO ou S3-compatible:

```env
S3_FORCE_PATH_STYLE=true
```

### Autenticação OIDC/SSO

O Planka suporta autenticação via OIDC. Consulte o arquivo `env.example` para todas as variáveis disponíveis.

## Manutenção

### Backup

**Banco de Dados**: Configure backups regulares do database `planka` no PostgreSQL.

**Arquivos**: 
- Se usar volumes: configure backup dos volumes no QuaveCloud
- Se usar S3: os arquivos já estão em storage durável

### Atualização

Para atualizar para uma nova versão do Planka:

1. Edite o `Dockerfile` e atualize a tag da imagem:
   ```dockerfile
   FROM ghcr.io/plankanban/planka:2.x.x
   ```

2. Commit e push:
   ```bash
   git add Dockerfile
   git commit -m "Update Planka to v2.x.x"
   git push origin main
   ```

3. No QuaveCloud, faça redeploy do app.

### Logs

Para visualizar logs da aplicação, use o painel do QuaveCloud ou configure `LOG_LEVEL=debug` para mais detalhes.

## Troubleshooting

### Erro de Conexão com Banco

- Verifique se o database `planka` foi criado
- Confirme que a `DATABASE_URL` está correta
- Teste a conexão do app ao PostgreSQL

### Aplicação não inicia

- Verifique os logs no QuaveCloud
- Confirme que todas as variáveis obrigatórias estão configuradas
- Verifique se a porta 1337 está corretamente mapeada

### Uploads não funcionam

- Se usar volumes: verifique se os volumes estão montados corretamente
- Se usar S3: verifique as credenciais e permissões do bucket

### WebSocket Não Conecta

**Sintoma:** Erro no console: "WebSocket connection to 'wss://...' failed"

**Soluções:**

1. **Verificar TRUST_PROXY:**
   - Certifique-se que `TRUST_PROXY=true` está configurado
   - Faça redeploy após adicionar

2. **Verificar BASE_URL:**
   - Deve usar HTTPS: `https://planka.quave.cloud`
   - Não deve incluir porta

3. **Logs do Container:**
   - Configure temporariamente `LOG_LEVEL=debug`
   - Verifique os logs para erros de proxy

4. **Reiniciar Aplicação:**
   - Após mudanças, sempre faça redeploy completo
   - Limpe cache do browser (Ctrl+Shift+R)

## Recursos

- [Documentação Oficial do Planka](https://docs.planka.cloud/)
- [Repositório GitHub](https://github.com/plankanban/planka)
- [Documentação QuaveCloud](https://docs.quave.cloud/)

## Estrutura de Arquivos

```
planka-docker/
├── Dockerfile              # Configuração Docker para QuaveCloud
├── docker-compose.yml      # Configuração original (referência)
├── env.example            # Template de variáveis de ambiente
└── README.md              # Este arquivo
```

## Suporte

Para suporte sobre:
- **Planka**: [GitHub Issues](https://github.com/plankanban/planka/issues)
- **QuaveCloud**: Suporte Quave

## Licença

Este setup é fornecido como está. O Planka é licenciado sob AGPL-3.0.
