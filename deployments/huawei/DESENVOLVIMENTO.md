# Desenvolvimento em equipe do AIplane

A versão da DataVence fica em `develop`. O GitHub pode abrir em `preview`. Confira a branch ao clonar e ao abrir o Pull Request. A branch `local/recuperacao-datavence-3128845` registra a base histórica.

## Primeira execução no Windows

Instale Git, PowerShell 7, Node.js 24 e Docker Desktop com Compose v2 e contêineres Linux. Inicie o Docker Desktop. A primeira compilação usa internet para baixar imagens e dependências. Execute no PowerShell 7 em uma pasta de trabalho livre.

```powershell
git clone --branch develop https://github.com/datavence/AIplane.git
cd AIplane
git switch -c feat/minha-alteracao
.\deployments\huawei\local.ps1 preparar
.\deployments\huawei\local.ps1 compilar todos
.\deployments\huawei\local.ps1 testar
```

`preparar` cria cinco segredos aleatórios em `%LOCALAPPDATA%\AIplane-test\local.env` e valida a configuração. Pode repetir o comando sem substituir o arquivo. Preserve esse arquivo enquanto usar os volumes locais. Se já tiver volumes e perder o arquivo, recupere sua cópia privada antes de iniciar. Novas senhas não abrem o banco existente.

`compilar todos` baixa as imagens de apoio ausentes, compila os cinco serviços e inicia o projeto Docker `aiplane-check`. Abra [o aplicativo](http://127.0.0.1:18765/) ou [a administração](http://127.0.0.1:18765/god-mode/). No formulário inicial, crie uma conta de teste com senha exclusiva. Mantenha a porta local, o cadastro público fechado e o SMTP desligado. Use dados fictícios. O ambiente dispensa acesso à Huawei e às contas de produção.

## Rotina

```powershell
.\deployments\huawei\local.ps1 iniciar
.\deployments\huawei\local.ps1 status
.\deployments\huawei\local.ps1 compilar web
.\deployments\huawei\local.ps1 testar
.\deployments\huawei\local.ps1 parar
```

- `iniciar` reutiliza imagens locais. Após editar ou trocar de branch, recompile o serviço afetado com `web`, `admin`, `api`, `live` ou `space`. Para mudanças compartilhadas, use `todos`. Clones no mesmo computador compartilham o projeto Docker e a porta.
- `testar` verifica as páginas, cadastro, SMTP, Django, migrações, anexos, comentários e permissões na cópia entre projetos. Os testes de cópia desfazem a transação e removem objetos temporários. Execute também os testes do pacote alterado e confira mudanças visuais no navegador.
- `parar` preserva volumes. Use o script local desta pasta. Evite o Compose da raiz, scripts de instalação, túneis e qualquer comando que exclua volumes.
- Se o contexto for bloqueado, confira `docker context ls` e abra uma sessão local sem substituições de destino. Se faltar uma imagem, execute `compilar todos`.

## Enviar para revisão

Com acesso de escrita, revise os arquivos e substitua os exemplos pelos nomes da sua tarefa. Sem acesso de escrita, crie um fork que inclua `develop` e envie sua branch para esse fork.

```powershell
git status -sb
git diff
git add -- caminho/do/arquivo
git diff --cached
git commit -m "Descreva a alteração"
git push -u origin HEAD
```

Abra o Pull Request com destino **datavence/AIplane → develop**. Descreva o problema, a mudança e os testes. Inclua capturas sem dados pessoais se alterar telas. Aguarde revisão. O repositório é público. Exclua do envio arquivos de ambiente, credenciais, dumps, logs privados e exportações Docker. A publicação em produção exige autorização separada.

Para outra tarefa, com as alterações anteriores salvas, execute `git fetch origin` e `git switch --no-track -c fix/nome-da-correcao origin/develop`.

## Testes no GitHub

Em cada envio e Pull Request para `develop` ou `production`, acompanhe **AIplane / testes** na aba Checks ou em [Actions](https://github.com/datavence/AIplane/actions?query=workflow%3A%22AIplane+-+validacao%22). Abra a etapa com falha para ver o erro. Corrija na branch de trabalho e envie um novo commit.

O teste verifica a cópia no cliente, compila a API e usa banco, fila, cache e armazenamento descartáveis para validar migrações, padrões, cadastro fechado, SMTP desligado, anexos assinados, permissões e comentários. Ele não compila as interfaces nem simula uma atualização de um banco existente. Mantenha o ensaio local.

Para promover a versão revisada, siga o [procedimento de publicação](PUBLICACAO.md).

## Mapa do código

- `apps/web` contém a interface e a cópia de tarefas em `core/components/issues/issue-modal`.
- `apps/api` contém o Django e a validação de anexos em `plane/app/views/asset/v2.py`.
- `apps/admin` contém o painel da instância, `apps/space` as páginas compartilhadas e `apps/live` a colaboração.
- `packages/propel/src/icons/brand` contém os logotipos.
