# Segurança

Este repositório é público e deve conter somente documentação e automação sanitizada.

## Não versionar

É proibido versionar senhas, tokens, chaves privadas, arquivos `.env` reais, dumps, backups do servidor, cookies, sessões, hashes de senha, saídas completas de `docker inspect` com variáveis sensíveis ou arquivos copiados de `/root`.

## Operações de risco

Alterar a porta `80`, parar containers ou reiniciar o proxy pode causar indisponibilidade. Antes de executar scripts, confirme DNS, container alvo, estado do proxy e plano de rollback.

## Reporte

Como este é um repositório operacional interno, trate qualquer exposição acidental de segredo como incidente: revogue o segredo, remova do histórico se necessário e gere nova credencial.
