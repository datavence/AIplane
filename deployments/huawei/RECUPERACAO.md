# Recuperação do AIplane da DataVence

Base 9d3b5d9 com personalizações de 312884555adcf9e64cfc6ba1dbe986cba31b4c24. Incluídos os arquivos da aplicação e a migração db.0121, preservados os Dockerfiles com pnpm fixado, o Caddy, o SeaweedFS, o backup e as redes do ambiente Huawei. O favicon de teste foi excluído. A duplicação exige vínculo ativo de membro ou administrador nos projetos e valida que a tarefa anexada pertence ao destino.

## Reproduzir o ensaio

Nesta pasta, use docker compose -f build-dv.yml build api admin web space e a imagem live:9d3b5d9 já existente. Use compose-dv.yml com projeto aiplane-check e variáveis de teste em arquivo privado externo. Execute node test-copy.cjs na raiz passando o caminho deployments/huawei/test-copy.cjs. Para a API, execute test-dv.py via python manage.py shell apenas no ambiente descartável local. O teste retorna a transação e remove os objetos sintéticos. Não use credenciais de produção.

## Produção

Na VM, o Compose deve sempre usar -f compose.yml -f cloudflare.yml em /opt/aiplane. Nunca usar public.yml nessa instalação. O backup diário é aiplane-backup.timer. Verifique o resultado do serviço e SHA256SUMS em /var/backups/aiplane antes de aplicar alterações. Mantenha os volumes existentes. As tags dv3128845 incluem a validação adicional de acesso. O pacote dv3128845.tar tem SHA256 f0a5a54f02976930b38a32a7a39c4d34bd2f8f295bc38d4b3a251a3247ed81e0.

A migração 0121 altera somente os padrões do Django. Para voltar desta versão, verificar se ela continua sendo a última, executar python manage.py migrate db 0120 com a imagem nova, usar o compose anterior com cloudflare.yml e recriar somente api, worker, beat-worker, web, admin e space sem dependências. Validar o acesso e a fila. Nunca usar down -v.
