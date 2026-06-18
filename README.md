# lab-work-coolify

> **Status de execução:** este repositório **não roda localmente como aplicação**. Ele versiona documentação operacional, scripts reversíveis e configuração segura para expor o painel Coolify/meCloud no domínio `www.beesy.ia.br`. A execução real depende de um servidor Linux com Docker, Coolify instalado, rede Docker `coolify` e acesso administrativo ao host.

## Objetivo

Este repositório registra o trabalho de laboratório e operação realizado para corrigir o roteamento do domínio `www.beesy.ia.br`, que estava apontando para um container Laravel/meMail publicado diretamente na porta `80`, impedindo o proxy oficial do Coolify de assumir o domínio.

A configuração desejada é:

```text
www.beesy.ia.br -> servidor 128.201.61.101 -> coolify-proxy/Traefik -> container coolify:8080
```

## Escopo

O projeto documenta a configuração mínima para publicar o login do Coolify/meCloud no domínio público. Ele **não** contém credenciais, dumps, chaves SSH, senhas, tokens, arquivos `.env` reais ou backups do servidor.

| Item | Situação |
|---|---|
| Domínio documentado | `www.beesy.ia.br` |
| IP documentado | `128.201.61.101` |
| Proxy esperado | `coolify-proxy`, baseado em Traefik |
| Serviço interno esperado | `http://coolify:8080` |
| Porta pública esperada | `80` e, quando habilitado, `443` |
| Projeto anterior removido do domínio | `meappmail_laravel_app`, parado no host de produção |

## O que é possível fazer no Cursor

No Cursor, este repositório pode ser usado para revisar a configuração de proxy, evoluir scripts, preparar pull requests, documentar runbooks e validar mudanças operacionais antes de executá-las no servidor. Como o ambiente depende de um host remoto real, o Cursor não deve executar os comandos diretamente sem revisão humana e confirmação do ambiente alvo.

## Estrutura de pastas

| Caminho | Finalidade |
|---|---|
| `infra/traefik/dynamic/beesy-coolify-admin.yml` | Configuração dinâmica do Traefik para rotear `www.beesy.ia.br` ao serviço interno `coolify:8080`. |
| `scripts/apply-domain-route.sh` | Script idempotente para aplicar a rota no host Coolify, com backup local antes da alteração. |
| `scripts/rollback-domain-route.sh` | Script de rollback para remover a rota e, opcionalmente, religar o container anterior. |
| `docs/RUNBOOK.md` | Procedimento operacional, validações e consequências da mudança. |
| `ENVIRONMENT.md` | Variáveis esperadas, sem valores sensíveis reais. |
| `.cursor/rules/project.mdc` | Regras para uso seguro do Cursor/IA neste repositório. |
| `SECURITY.md` | Política de segurança e conteúdo proibido no versionamento. |

## Stack e componentes

| Camada | Tecnologia |
|---|---|
| Host | Ubuntu Server com Docker |
| Orquestração | Docker Compose |
| Proxy | Traefik v3 gerenciado pelo Coolify |
| Plataforma | Coolify/meCloud |
| Persistência | Configurações e volumes no host remoto, fora deste repositório |
| CI/CD | Não aplicável nesta versão inicial |

## Uso operacional

Copie os arquivos para o servidor apenas após revisar `ENVIRONMENT.md` e `docs/RUNBOOK.md`. O script principal espera ser executado no host onde o Coolify está instalado.

```bash
sudo DOMAIN=www.beesy.ia.br   COOLIFY_PROXY_DIR=/data/coolify/proxy   PREVIOUS_CONTAINER=meappmail_laravel_app   bash scripts/apply-domain-route.sh
```

Para rollback:

```bash
sudo DOMAIN=www.beesy.ia.br   COOLIFY_PROXY_DIR=/data/coolify/proxy   PREVIOUS_CONTAINER=meappmail_laravel_app   bash scripts/rollback-domain-route.sh
```

## Versionamento

Este repositório segue **SemVer** com tags no formato `vMAJOR.MINOR.PATCH`. A primeira versão publicada é `v0.1.0`, pois representa uma entrega inicial de laboratório operacional, ainda sem pipeline automatizado de validação.

| Versão | Tipo | Descrição |
|---|---|---|
| `v0.1.0` | MINOR inicial | Documentação e scripts iniciais para roteamento do domínio ao Coolify. |

## Segurança

Nunca versionar segredos reais, chaves privadas, tokens, senhas, dumps de banco, arquivos `.env` reais, backups de `/root` ou saídas completas de `docker inspect` contendo variáveis sensíveis. Use apenas exemplos fictícios e documentação sanitizada.

## Schema do banco

Não aplicável neste repositório. O projeto não define nem migra banco de dados; apenas documenta e opera roteamento de proxy.

## Fluxo de agente IA

Não aplicável como runtime. O uso de IA aqui deve se limitar a revisão de arquivos, documentação, geração de diffs, melhoria de scripts e análise de impacto. Qualquer execução no servidor deve considerar consequência operacional e risco de indisponibilidade.

## Roles e permissões

| Papel | Permissão esperada |
|---|---|
| Operador | Pode aplicar ou reverter configuração no servidor com `sudo`. |
| Revisor | Pode aprovar mudanças em scripts e documentação. |
| IA/Cursor | Pode sugerir alterações, mas não deve inventar segredos nem executar comandos destrutivos sem validação. |

## Referência operacional atual

A correção aplicada em produção ficou registrada no servidor em backup local:

```text
/root/beesy_domain_coolify_backups/20260618T180542Z
```

Esse caminho é apenas referência operacional e **não deve ser copiado para o GitHub**, pois pode conter dados de inspeção do ambiente.
