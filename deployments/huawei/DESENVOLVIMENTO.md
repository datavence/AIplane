# Desenvolvimento local do AIplane

Abra esta pasta no Codex. O repositório original em AIplane contém os metadados Git desta árvore de trabalho. Mantenha ambas as pastas. Use a branch personalizada como base. Para uma tarefa nova, com alterações locais salvas e a base atualizada, use git switch -c feat/nome-da-mudanca local/codex-aiplane.

## Atalhos no PowerShell a partir da raiz

    .\deployments\huawei\local.ps1 iniciar
    .\deployments\huawei\local.ps1 status
    .\deployments\huawei\local.ps1 compilar web
    .\deployments\huawei\local.ps1 testar
    .\deployments\huawei\local.ps1 parar

O Docker Desktop precisa estar ativo. Use http://127.0.0.1:18765/ e http://127.0.0.1:18765/god-mode/. A conta da Huawei e as contas do site público não são usadas aqui. Caso seja exibido o formulário inicial, utilize somente dados de teste e senha exclusiva. Não exponha a porta local.

O comando iniciar reutiliza as imagens locais. Após editar, compilar aceita web, admin, api, live, space ou todos e reinicia o ambiente local com as imagens atualizadas. Alterações compartilhadas podem exigir todos. O nome do projeto Docker é aiplane-check. As tags dev-local são separadas das imagens publicadas. As variáveis locais ficam fora do Git em %USERPROFILE%\AppData\Local\AIplane-test\local.env. O ensaio reutiliza volumes locais e parar preserva os dados.

O comando testar verifica as três páginas, cadastro e SMTP desligados, o código cliente da cópia, consistência do Django, migrações e anexos temporários. Complementar com testes do pacote alterado. Para exercitar permissões e cópia entre projetos no ambiente de teste iniciado, use também o teste abaixo com dados fictícios.

    Get-Content .\deployments\huawei\test-dv.py -Raw | docker exec -i aiplane-check-api-1 python manage.py shell -c 'exec(open("/dev/stdin").read())'

## Mapa do código

- apps/web contém a interface principal e a cópia de tarefas em core/components/issues/issue-modal.
- apps/api contém o Django e a validação de anexos em plane/app/views/asset/v2.py.
- apps/admin contém o painel da instância. apps/space contém as páginas compartilhadas. apps/live atende colaboração.
- packages/propel/src/icons/brand contém os logotipos.
- deployments/huawei contém arquivos atuais e material histórico de instalação. O guia RECUPERACAO.md registra o ambiente publicado.
