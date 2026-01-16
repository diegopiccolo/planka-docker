FROM ghcr.io/plankanban/planka:2.0.0-rc.4

# A aplicação já está configurada na imagem oficial
# Porta interna: 1337
# Volumes necessários:
# - /app/public/favicons
# - /app/public/user-avatars
# - /app/public/background-images
# - /app/private/attachments

# As variáveis de ambiente devem ser configuradas no QuaveCloud
# Consulte o arquivo .env.example para a lista completa

# Healthcheck para verificar se a aplicação está respondendo
HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=3 \
  CMD wget --quiet --tries=1 --spider http://localhost:1337/api/config || exit 1
