# PhalkLibrary — contexto para continuar o desenvolvimento

Atualizado em 17/12/2026. Leia este arquivo e confira o estado real do Git antes de editar. Há alterações locais ainda não publicadas. Este resumo não contém valores de credenciais.

## Projeto e ambiente
- Plugin Millennium para Steam, Windows, repositório https://github.com/Phalk/PhalkLibrary.
- Pasta de trabalho: `C:\Program Files (x86)\Steam\millennium\plugins\PhalkLibrary`.
- Manifesto `plugin.json`: nome interno `PhalkLocalAchievements`, nome exibido `Phalk Library`, versão `0.0.1`, backend Lua.
- Objetivo: fazer jogos não Steam parecerem jogos nativos na biblioteca, com configuração mínima e renderização feita pelo Steam. Evitar interfaces CSS frágeis e dependências de outros plugins Millennium.
- Recursos: conquistas locais/GOG/RetroAchievements, tempo de jogo, vinculação Steam/IGDB, metadados e conteúdo de comunidade, música no Big Picture, controles e opções de energia.
- Fontes frontend JavaScript embutidas em blocos Lua no diretório `backend`. Gerar `.millennium/Dist/index.js` com `node scripts/build-frontend.cjs`; conferir com `node scripts/build-frontend.cjs --check`. Não editar somente o bundle gerado.
- Testes: `node --test tests/*.test.js` e `python tests/backend.test.py` (Python com lupa/LuaJIT). A pasta tests é ignorada pelo Git atualmente. `LocalAchievements.lua` contém bytes NUL, então usar `rg -a` e preservar bytes/encoding nas edições.

## Instalação e release
- README deve orientar instalar Millennium, baixar a release ZIP, fechar Steam, extrair para `Steam\millennium\plugins\PhalkLibrary`, conferir `plugin.json` na raiz, abrir Steam e ativar o plugin. Não usar formato .star.
- Versão 0.0.1 já consta no manifesto. Foi criado `C:\Users\Phalk\Downloads\PhalkLibrary-0.0.1.zip` a partir de um commit antigo (b3b8472), validado na ocasião. Está desatualizado frente às alterações seguintes e deve ser recriado quando o usuário solicitar release.
- Publicação no GitHub não foi confirmada. Não havia tags locais no último check. O usuário anteriormente autorizou publicar a release, mas nenhuma publicação bem-sucedida foi observada.
- Na preparação do pacote, preservar a pasta `.millennium/Dist`, backend, manifesto, README e licença; excluir configurações pessoais, caches, .git e testes. O ZIP deve ter plugin.json na raiz.

## Configuração e IGDB
- Pasta persistente `Steam/millennium/config/PhalkLibrary`, com `.env`, links.json e demais dados. Nome interno do plugin não precisa coincidir com nome da pasta de configuração.
- Usuário quer provisionamento automático das credenciais Twitch/IGDB, sem exigir configuração manual. URL indicada pelo usuário: `https://phalk.net/profiles/projects/phalklibrary-millennium/credentials.txt` (substituiu URL anterior terminada em .env). O commit c29479d e testes observados indicam download quando .env não existe, preservando credenciais completas existentes. Não reproduzir valores reais de credenciais neste contexto. A lógica não foi revalidada ao vivo nesta última etapa.
- Usuário havia pedido também considerar arquivo incompleto. Conferir comportamento efetivo antes de afirmar cobertura. Houve bloqueios de ferramenta em tentativas anteriores de editar/publicar credenciais; nenhuma publicação foi verificada.

## Steam Cartridges — decisão definitiva
- Usuário pediu eliminar o vínculo no código. Foi removida a importação de steam_store.json, library_metadata.json e community_media.json do Steam Cartridges e as condições/integrações de frontend baseadas na presença desse plugin, incluindo tratamentos Epic especiais.
- `links.json` do próprio PhalkLibrary é a fonte de mapeamentos; dados já importados anteriormente foram preservados, porque não há distinção confiável de origem e não foi pedido apagar dados do usuário.
- Agradecimentos ao Steam Cartridges no README devem permanecer. Testes podem mencionar o plugin para garantir isolamento.
- Após essa alteração, busca `rg -a -n -i cartridges backend scripts .millennium` não retornou referências, e os 14 testes JS e backend passaram. Essa validação precede as alterações parciais seguintes.

## Epic Games — pendência prioritária
- Usuário pediu remover COMPLETAMENTE a ligação com o plugin Millennium `epic-games`; perguntou se seria possível ler o cache do launcher oficial Epic ou Heroic.
- Implementação antiga em `backend/EpicAchievements.lua` lia `Steam/millennium/data/epic-games/cache/achievements.json`, mapeamentos localStorage `epic-games:app-ids:v1`, e métodos IsEpicApp/AchievementStore do plugin externo. Frontend tinha rotinas dedicadas epicMapping, epicAllowed, mayPublish, readEpicCache, refreshViewedEpic, epicRow e polling separado. Há referências no scanner local, restauração de cache, notificações e publicação nativa.
- Inspeção local encontrou Heroic instalado e `AppData/Roaming/heroic/store_cache/gog_achievements.json`, porém nenhum arquivo equivalente de conquistas Epic. Epic Games Launcher/EOS Overlay possui caches de navegador/IndexedDB, mas não foi identificado um cache estruturado e confiável de todas as conquistas. Não afirmar impossibilidade absoluta; uma implementação independente exigiria investigar fonte oficial/confiável e autenticação apropriada. Não inventar formato de cache nem usar conquistas de outra conta.
- ATENÇÃO: tentativa de remoção falhou no meio de um script Python com `ValueError: substring not found`. A alteração em PhalkLibrary.lua foi gravada antes da falha; LocalAchievements.lua e demais etapas não foram concluídas. Bundle foi regenerado após a alteração parcial. O frontend pode estar quebrado em runtime mesmo passando no `--check` e na sintaxe, porque faltam funções inseridas pelos marcadores @EPIC_1@ / @EPIC_2@. Não publicar nesse estado.
- Próximo passo: inspecionar diff atual; concluir remoção de forma coerente: retirar integração/RPCs Epic, chamadas e guardas, timers, marcadores, build e require; simplificar scanner para fontes próprias; invalidar/ignorar registros persistidos de origem epic antiga; ajustar testes (frontend, backend, persistent-cache, native-layout e demais afetados); remover menções ao plugin Epic no README. Preservar funcionalidades e alterações paralelas do usuário. Recompilar, buscar referências antigas com rg -a e executar toda a suíte. Não implementar Epic via outro plugin.
- README recebeu anteriormente link https://github.com/k0d13/steam-epic-games nas duas menções. Como o usuário pediu depois eliminar integração, remover essas menções quando concluir.

## GOG / Heroic — última dúvida respondida
- `backend/GOGAchievements.lua` usa SQLite somente leitura via LuaJIT FFI (winsqlite3 no Windows), banco oficial `C:\ProgramData\GOG.com\Galaxy\storage\galaxy-2.0.db`. Não depende do Heroic.
- Identifica product ID por opções Heroic `heroic://launch?...&runner=gog&appname=<id>`, Galaxy `/gameId=`, URIs goggalaxy e arquivos `goggame-<id>.info` encontrados no diretório do jogo/ancestrais.
- Consulta Achievements, UserAchievements, LocalizedAchievements e Languages; exige exatamente um usuário no banco. Retorna nomes, descrições, ícones, raridade, desbloqueios, timestamps e visibilidade. Prefere pt-BR e depois en-US. O scanner local usa GOG antes de arquivos locais, depois RetroAchievements quando não encontra dados. Cache Heroic GOG não é lido atualmente. Não foi solicitado implementá-lo nesta última pergunta.

## Estado verificado ao criar este contexto
- HEAD: c29479d (`feat: Melhorar o gerenciamento de credenciais do Twitch e ajustar caminhos de configuração`). Anteriores: b3b8472, f6cb51e, 984a1b6.
- Remote origin: https://github.com/Phalk/PhalkLibrary.git. Nenhuma tag local listada.
- Arquivos modificados: `.millennium/Dist/index.js`, `README.md`, `backend/EpicAchievements.lua`, `backend/GameMusic.lua`, `backend/LocalAchievements.lua`, `backend/PhalkLibrary.lua`, `backend/main.lua`, `scripts/build-frontend.cjs`.
- Busca atual ainda encontra epic-games/epicMapping/@EPIC_ em README, bundle, script build, EpicAchievements.lua e LocalAchievements.lua. O build --check não apresentou erro, mas não garante funcionamento.
- Nunca descartar alterações existentes indiscriminadamente. Há mudanças de final de linha CRLF e alterações de música/configuração paralelas. Usar `git diff --ignore-space-at-eol` para separar mudanças reais. Não fazer commit/push ou release sem solicitação compatível com a tarefa atual.

## Preferências de colaboração
- Responder em português, direto e conciso. Usuário prefere execução efetiva das alterações pedidas, com verificação, sem pedir confirmações redundantes ou entregar apenas instruções quando pode editar o arquivo.
- README em inglês. Manter integração nativa com Steam, instalação simples e independência de outros plugins.
- Informar honestamente erros, alterações parciais e testes não realizados. Não alegar publicação ou execução bem-sucedida sem evidência.