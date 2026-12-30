# Publicação do AIplane da DataVence

O GitHub seleciona e testa a versão candidata. Um merge em `production` não altera o servidor. A versão em execução deve ser conferida separadamente. A base inicial de código é `a554a28`, descrita em [Recuperação](RECUPERACAO.md).

## 1. Selecionar a versão no GitHub

1. Integre as tarefas revisadas em `develop`. Confira os testes e a interface local. A promoção inclui todas as mudanças acumuladas.
2. [Compare production com develop](https://github.com/datavence/AIplane/compare/production...develop?expand=1). Confirme **base production** e **compare develop** do próprio repositório. Abra o Pull Request e copie o roteiro abaixo.
3. Confira **Files changed**, especialmente migrações, dependências, permissões e workflows. Se `develop` avançar, confira o novo conjunto antes do merge. Em caso de falha, corrija via `develop`.
4. Exija o resultado verde de **AIplane / testes**. O PR dispensa uma segunda aprovação. Prefira **Create a merge commit** para preservar o histórico entre as duas branches.
5. Após o merge, confira a execução de **AIplane - validacao** para o SHA completo de `production` em [Actions](https://github.com/datavence/AIplane/actions?query=branch%3Aproduction). Registre o link e o SHA do resumo. Pare se o teste falhar ou se o commit for diferente.

### Roteiro para a descrição do PR

```markdown
## Versão candidata
- Mudanças e impacto para usuários
- Serviços afetados e dependências
- Migrações, compatibilidade e reversão
- Evidências dos testes locais e do GitHub
- [ ] Revisei todos os arquivos e não incluí dados privados.
- [ ] Conferi as permissões e as telas afetadas.
- [ ] Identifiquei a versão anterior e como voltar a ela.
- [ ] A execução em produção depende de autorização separada.
```

## 2. Ensaiar fora da produção

Use um clone limpo e isolado em Windows com o ambiente do [guia de desenvolvimento](DESENVOLVIMENTO.md). Substitua o valor de `$sha` pelo commit aprovado. Nunca reutilize variáveis ou contas de produção.

```powershell
$sha = 'SHA_COMPLETO_APROVADO'
git fetch origin production
if ($LASTEXITCODE -or (git rev-parse FETCH_HEAD) -ne $sha) { throw 'Versão divergente' }
git switch --detach $sha
if ($LASTEXITCODE -or (git status --porcelain)) { throw 'Checkout inválido' }
.\deployments\huawei\local.ps1 preparar
.\deployments\huawei\local.ps1 compilar todos
.\deployments\huawei\local.ps1 testar
```

Confirme login, pt-BR, início da semana na segunda-feira, fuso de São Paulo, convite, cópia de tarefas e anexos. Ensaie a atualização e a reversão das migrações com dados representativos em ambiente isolado. Uma instalação vazia não cobre essa etapa.

## 3. Somente com autorização explícita para produção

- Combine janela, responsável e critérios para interromper. Comunique custos antes de contratar recursos. Confira a versão real em uso, imagens, espaço, domínio, volumes e configurações. Registre esses dados em local privado.
- Verifique o backup diário e faça uma cópia consistente antes da mudança, com gravações suspensas. Confira as somas e teste a restauração de banco, anexos e configuração em ambiente isolado. Sem restauração validada, interrompa.
- Identifique as cinco imagens ensaiadas (`api`, `web`, `admin`, `space`, `live`) com tags exclusivas do SHA. Preserve as anteriores. Gere o pacote Docker fora do checkout, registre IDs e SHA-256, transfira por canal privado e confira a integridade antes da importação. Nunca publique pacotes, segredos, backups ou logs privados no repositório.
- Na VM, preserve a configuração existente em `/opt/aiplane`. Use somente `docker compose -f compose.yml -f cloudflare.yml`. Confira as imagens efetivas de API, migrador, worker, beat-worker e interfaces. Não reutilize tags históricas, scripts de instalação ou o Compose de desenvolvimento.
- Drene a fila, interrompa gravações, aplique somente as migrações ensaiadas uma vez e recrie os serviços afetados preservando os volumes. Verifique HTTPS, login, dados existentes, fila, processamento assíncrono e anexos. Use contas autorizadas e dados existentes. Não crie dados de teste em produção.
- Se houver falha, mantenha o bloqueio de gravações. Retorne às imagens e configuração anteriores conforme o ensaio. Reverta o esquema apenas se a operação foi validada. Se precisar restaurar dados, avalie gravações posteriores e obtenha autorização antes de substituí-los. Nunca apague volumes. A reversão da migração 0121 documentada em Recuperação é específica daquela versão.
- Após validar, libere gravações e registre em controle privado o SHA implantado, horário, responsável, evidências e eventual reversão. Atualize o PR apenas com informações públicas. O estado da branch por si só não comprova implantação.
