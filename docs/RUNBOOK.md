# Runbook — domínio `www.beesy.ia.br` para Coolify/meCloud

## Situação corrigida

O domínio `www.beesy.ia.br` apontava para o servidor `128.201.61.101`, mas a porta `80` estava ocupada diretamente pelo container `meappmail_laravel_app`. Isso impedia o proxy oficial do Coolify de atender o domínio.

A correção operacional foi liberar a porta `80`, subir o container `coolify-proxy` e criar uma configuração dinâmica de Traefik roteando o domínio para `http://coolify:8080`.

## Consequências da mudança

| Consequência | Impacto |
|---|---|
| `meappmail_laravel_app` deixa de responder em `www.beesy.ia.br` | Esperado, pois o domínio deve abrir o Coolify/meCloud. |
| `coolify-proxy` passa a ocupar portas `80` e `443` | Esperado para operação correta do Coolify. |
| Aplicações publicadas pelo Coolify voltam a depender do Traefik | Desejado, pois centraliza roteamento e TLS. |
| Rollback pode recolocar o serviço anterior na porta `80` | Útil somente se for necessário desfazer a mudança. |

## Pré-checagem

```bash
getent hosts www.beesy.ia.br
sudo docker ps --format 'table {{.Names}}	{{.Ports}}	{{.Status}}'
sudo ss -ltnp | grep -E ':80|:443|:8000'
curl -sSIL --max-time 10 http://127.0.0.1:8000/login
```

## Aplicação

```bash
sudo DOMAIN=www.beesy.ia.br   COOLIFY_PROXY_DIR=/data/coolify/proxy   PREVIOUS_CONTAINER=meappmail_laravel_app   bash scripts/apply-domain-route.sh
```

## Validação

```bash
curl -sSIL --max-time 15 http://www.beesy.ia.br/login
curl -sSL --max-time 15 http://www.beesy.ia.br/login | grep -Eio '<title>[^<]+|coolify|meCloud|Login' | head
sudo docker ps --format 'table {{.Names}}	{{.Ports}}	{{.Status}}'
```

A validação esperada é que o título da página indique `meCloud` ou `Coolify`, e que os headers/cookies sejam compatíveis com o serviço Coolify, não com o serviço legado.

## Rollback

```bash
sudo DOMAIN=www.beesy.ia.br   COOLIFY_PROXY_DIR=/data/coolify/proxy   PREVIOUS_CONTAINER=meappmail_laravel_app   bash scripts/rollback-domain-route.sh
```

O rollback deve ser usado apenas se for necessário retornar temporariamente ao serviço anterior. O caminho preferencial é manter o domínio sob controle do proxy do Coolify.
