# AIplane da DataVence

Esta pasta é o projeto próprio do AIplane. Responda em português do Brasil. Preserve as instruções técnicas abaixo. Leia deployments/huawei/RECUPERACAO.md e deployments/huawei/DESENVOLVIMENTO.md para o contexto. Não use credenciais, regras, bancos ou rastreabilidade do SGP2 neste projeto.

- Confira git status -sb, a branch e o remoto antes de editar. Crie uma branch de mudança a partir de origin/develop e direcione o Pull Request para develop. A origem histórica é origin/local/recuperacao-datavence-3128845. Proteja main e preview e preserve arquivos locais do usuário.
- O repositório é público. Revise o diff e adicione somente os arquivos pretendidos ao Git. Nunca inclua chaves, tokens, .env, certificados, dumps, logs privados ou exportações Docker. Não faça push, merge, deploy nem contrate recursos sem autorização correspondente.
- Para desenvolvimento use deployments/huawei/local.ps1. Não use bootstrap.sh, public.yml, o túnel privado antigo nem o Compose da raiz para o ensaio. Não execute comandos contra a Huawei para alterações apenas locais. Nunca execute down -v ou apague volumes como parte de um teste.
- Recompile o serviço afetado. Teste o comportamento alterado, incluindo erros e permissões. Confira mudanças visuais no navegador local. Não crie dados de teste em produção. Preserve a identidade AI Plane, pt-BR, America/Sao_Paulo, início na segunda-feira, acesso por convite e cópia entre projetos com validação de permissões.
- Em uma publicação autorizada, valide backup e restauração, ensaie migrações fora da produção, preserve domínio, volumes, configurações e contas, prepare reversão e valide HTTPS, fila e dados depois. Comunique antes qualquer custo adicional.

# Agent Development Guide

## Commands

- `pnpm dev` - Start all dev servers (web:3000, admin:3001)
- `pnpm build` - Build all packages and apps
- `pnpm check` - Run all checks (format, lint, types)
- `pnpm check:lint` - OxLint across all packages
- `pnpm check:types` - TypeScript type checking
- `pnpm fix` - Auto-fix format and lint issues
- `pnpm turbo run <command> --filter=<package>` - Target specific package/app
- `pnpm --filter=@plane/ui storybook` - Start Storybook on port 6006

## Code Style

- **Imports**: Use `workspace:*` for internal packages, `catalog:` for external deps
- **TypeScript**: Strict mode enabled, all files must be typed
- **Formatting**: oxfmt, run `pnpm fix:format`
- **Linting**: OxLint with shared `.oxlintrc.json` config
- **Naming**: camelCase for variables/functions, PascalCase for components/types
- **Error Handling**: Use try-catch with proper error types, log errors appropriately
- **State Management**: MobX stores in `packages/shared-state`, reactive patterns
- **Testing**: All features require unit tests, use existing test framework per package
- **Components**: Build in `@plane/ui` with Storybook for isolated development
