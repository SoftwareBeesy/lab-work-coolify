# ENVIRONMENT.md

Este arquivo descreve variáveis esperadas pelos scripts deste repositório. Valores reais de produção não devem ser versionados.

| Variável | Obrigatória | Ambiente | Descrição | Onde é usada | Exemplo seguro | Observações |
|---|---|---|---|---|---|---|
| `DOMAIN` | Sim | Produção | Domínio público que deve abrir o Coolify/meCloud. | `scripts/apply-domain-route.sh`, `scripts/rollback-domain-route.sh` | `www.example.com` | Deve apontar via DNS para o IP do servidor Coolify. |
| `COOLIFY_PROXY_DIR` | Sim | Produção | Diretório do proxy gerenciado pelo Coolify. | Scripts operacionais | `/data/coolify/proxy` | Deve conter `docker-compose.yml` e diretório `dynamic`. |
| `PREVIOUS_CONTAINER` | Não | Produção | Nome do container que ocupava a porta 80 antes do proxy oficial. | Scripts operacionais | `legacy_app_container` | Se vazio, o script não tentará parar/religar container anterior. |
| `BACKUP_ROOT` | Não | Produção | Diretório raiz para backups antes de alterações. | Scripts operacionais | `/root/beesy_domain_coolify_backups` | Requer permissão de escrita pelo usuário que executa o script. |
| `COOLIFY_INTERNAL_URL` | Não | Produção | URL interna usada pelo Traefik para alcançar o Coolify. | `scripts/apply-domain-route.sh` | `http://coolify:8080` | Deve ser acessível a partir da rede Docker `coolify`. |

## Conteúdo proibido

Não crie `.env` com valores reais neste repositório. Não inclua chaves SSH, tokens GitHub, senhas do Coolify, dumps de banco, arquivos de backup do servidor, cookies ou headers completos contendo sessão.
