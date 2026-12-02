# Progresso

**Última atualização:** 2026-12-02
**Fase atual:** Fases 9 e 10 — experiência online e auditoria **em validação parcial**; ambas seguem abertas até completar seus critérios manuais
**Fase anterior:** Fase 7 — Cópia e gestão de eventos online **aceita pelo usuário em 2026-11-12; commit `b5b9b68`**
**Implementação:** Fases 1–8 aceitas; Fases 9 e 10 implementadas em parte e ainda sem aceite final
**Instalações realizadas:** Flutter 3.47.9 stable no escopo do usuário

Este documento é a fonte de verdade para o **estado real do trabalho** e para o ponto exato de retomada. Em caso de divergência com outros documentos, vale o que está registrado aqui; o conflito deve ser resolvido antes de continuar.

## 1. Situação em uma frase

As Fases 1 a 8 foram aceitas pelo usuário, com limitações registradas. Fases 9 e 10 receberam validação manual parcial em 2026-12-02 no navegador interno contra os emuladores locais; nenhuma foi aceita porque ainda há critérios manuais pendentes.

## 2. Situação por fase

| Fase | Situação | Evidência | Próxima ação |
| --- | --- | --- | --- |
| 0 — Planejamento | Concluída | Documentos listados na seção 5 | Nenhuma |
| 1 — Ambiente e fundação | Concluída | Seções 6 a 9 | Nenhuma |
| 2 — Cadastro e organização | Concluída | Critérios e verificações nas seções 16 e 17 | Nenhuma |
| 3 — Sorteio e integridade | Aceita | Testes automatizados passaram; usuário confirmou revisão manual de teclado, foco, leitor de tela e contraste | Nenhuma |
| 4 — WhatsApp e entregas | Liberada para transição pelo usuário | Link aberto manualmente com contato fictício; nenhum envio feito. Após redirecionamento do WhatsApp, emojis apareceram como caractere de substituição; investigar antes de considerar essa experiência validada | Verificar o comportamento em navegador compatível e corrigir se reproduzível no URI gerado pelo app |
| 5 — Acabamento e backup | Aceita pelo usuário em 2026-11-05 | O usuário confirmou “tudo certo” e autorizou a próxima fase após abrir a versão release no Chrome. Testes automatizados, análise, formatação e build aprovados. A automação não validou Edge/leitor de tela/zoom manual | Nenhuma; limitações de verificação registradas |
| 6 — Sorteio online e links individuais | Aceita pelo usuário em 2026-11-12 | Testes automatizados Emulator/Flutter passaram; usuário confirmou no Chrome grupos/restrições, repetição, invalidação de links antigos, token inválido e sorteio impossível | Nenhuma; deploy e projeto real seguem sem autorização |
| 7 — Cópia e gestão de eventos online | Aceita pelo usuário em 2026-11-12 | Testes automatizados e validações manuais Chrome confirmadas pelo usuário, incluindo múltiplos eventos, cópias, saída, cancelamento e exclusão com invalidação de links | Nenhuma |
| 8 — Ambiente Docker e automação de publicação | Aceita pelo usuário em 2026-11-16 | Compose/CI e deploy de staging passaram; usuário confirmou que o sorteio após a correção de telefone funcionou; seções 41–66 e 69 | Nenhuma; detalhes de experiência de tela foram transferidos à Fase 9 |
| 9 — Experiência online alinhada ao fluxo local | Autorizada em 2026-11-16; validação parcial | No Emulator: grupo restrito, quatro participantes ativos, sorteio com quatro links, tela do organizador sem pares e resposta visual para token inválido; máscara brasileira observada. Ainda faltam atalhos da visão geral, ações em lote/cópia, edição com teclado e persistência, revelação válida e responsividade | Repetir a edição com teclado real no Chrome e concluir os itens pendentes de `docs/TESTES.md`; investigar a apresentação concatenada do destinatário no evento de teste |
| 10 — Relatório de auditoria do sorteio online | Autorizada em 2026-12-02; validação parcial | Exportação real no Emulator: JSON pseudonimizado aprovou quatro resultados e links válidos; após revogar um link, novo relatório marcou falha e um link inválido, sem aprovação parcial. Cobertura automatizada anterior inclui 200 participantes e autorização | Validar destinatários compartilhados, inativos/nomes duplicados, alterações pós-sorteio e falha temporária; conferir novamente a resposta não verificada |

## 3. Ponto exato de retomada

Fases 6 e 7 foram aceitas em 2026-11-12; a Fase 7 foi commitada em `b5b9b68`. Os projetos Firebase `amigo-secreto-blacks` (login real validado localmente) e `amigo-secreto-oculto` (staging, Hosting, Firestore e Google Auth configurados) foram criados pelo usuário. O usuário relata APIs necessárias habilitadas, plano Blaze ativo, repositório Artifact Registry criado em `southamerica-east1`, concessão das permissões de Artifact Registry Writer no repositório e Service Account User na conta runtime, além dos papéis do deployer e vínculo WIF limitado ao repository ID. O Environment `staging` tem as variáveis requeridas e a branch `main`; o usuário confirmou os valores. Os workflows #2 e #3 publicaram Hosting, regras e API no Cloud Run. O usuário confirmou em 2026-11-16 que, após recarregar e testar, o sorteio online passou. A Fase 8 foi aceita; a Fase 9 foi iniciada.

**Retomada atual (2026-12-02):** Auth e Firestore Emulators, API e Web Docker locais estão em uso. O login fictício foi concluído. O evento fictício continua no Emulator com quatro participantes ativos, uma restrição de grupo, quatro links e um link revogado. O Web segue acessível em `http://127.0.0.1:8081/`; os dois JSONs de auditoria ficam na pasta Downloads e não foram adicionados ao repositório. Retomar pelos itens pendentes das seções 80 e `docs/TESTES.md`. Nenhuma mensagem real foi enviada pelo agente.

## 4. Escopo entregue na Fase 1

| Item | Situação |
| --- | --- |
| Flutter SDK 3.47.9 stable instalado no perfil do usuário | Concluído |
| `PATH` de usuário com `...\flutter\bin` | Concluído |
| `flutter doctor -v`, `flutter devices` e `flutter config --enable-web` | Executados |
| Projeto Flutter Web criado sem sobrescrever a documentação | Concluído |
| Dependências da fase (Riverpod, go_router, Sembast, path_provider, intl, localizações) | Adicionadas |
| Tema Material 3 e localização pt-BR | Concluído |
| Rotas `/` e `/settings` com shell responsivo | Concluído |
| Abertura do banco antes da interface, `schemaVersion = 1` | Concluído |
| Tela de falha do banco com “Tentar novamente” | Concluído |
| Testes de fumaça, layout compacto, banco e falha do banco | 6 testes passando |
| `flutter analyze` e `dart format` | Limpos |
| `flutter build web --release` | Concluído |
| Verificação manual de execução e persistência no navegador | Concluída, com ressalva de automação registrada na seção 10 |

Fora do escopo desta fase e **não implementados**: sorteio; geração/entrega de mensagens; WhatsApp; backup; Android; backend; autenticação; publicação.

## 5. O que foi produzido na Fase 0

| Arquivo | Conteúdo | Fonte de verdade para |
| --- | --- | --- |
| `README.md` | Visão geral, plataforma recomendada, mapa da documentação, privacidade e próximos passos | Entrada do projeto |
| `AGENTS.md` | Regras de leitura, fases, mudanças, verificação, segurança e domínio | Processo de trabalho de agentes de IA |
| `docs/CONTEXTO.md` | Escopo, premissas, decisões consolidadas, limitações e privacidade | Escopo do produto |
| `docs/REQUISITOS.md` | Requisitos funcionais, regras de negócio, critérios de aceite e casos limite | Comportamento funcional |
| `docs/ARQUITETURA.md` | Plataforma, camadas, estado, navegação, persistência, modelo, algoritmo e fluxos | Estrutura e decisões técnicas |
| `docs/PLANO_IMPLEMENTACAO.md` | Fases 0–5, escopo, checklists, arquivos, critérios, testes, riscos e portões | Sequência de implementação |
| `docs/PROGRESSO.md` | Este estado real e ponto de retomada | Estado do trabalho |
| `docs/AMBIENTE.md` | Ferramentas detectadas, instalação, verificação e diagnóstico | Ambiente e dependências |
| `docs/TESTES.md` | Estratégia, cenários obrigatórios, dados fictícios e comandos | Verificação |
| `docs/decisions/` | ADRs 001–005 e índice | Justificativa das decisões |

## 6. Ambiente de referência em 2026-11-03

| Item | Resultado |
| --- | --- |
| Sistema | Windows 11 Home Single Language, versão 10.0.26300, 64 bits |
| Conta | Perfil de usuário sem privilégios administrativos |
| Flutter | **3.47.9 stable**, em `%USERPROFILE%\development\flutter` |
| Dart | **3.13.7** (incluído no Flutter) |
| DevTools | 2.60.0 |
| Revisão do framework | `c197ca5199` |
| Revisão do engine | `89c39edfdf` |
| `PATH` do usuário | Contém `%USERPROFILE%\development\flutter\bin` |
| Dispositivos detectados | Windows desktop, Chrome 156.0.8078.80, Edge 156.0.4314.58 |
| Android SDK / Studio | Ausentes; fora do MVP desta fase |
| Visual Studio (desktop) | Ausente; fora do escopo |
| Git | 2.49.0.windows.1 |
| VS Code | 1.144.1 |

O ZIP oficial baixado tinha 1.849,6 MB e o SHA-256 conferiu com o valor oficial `d8e2b5977e09082c6440f89dc1aa887b94c8fbcc3b39222797046295a3f68a9e` antes da extração.

**Diretório do projeto:** raiz do clone deste repositório. Os comandos deste documento devem ser executados a partir dela; nenhum caminho específico do computador é necessário.

## 7. Dependências resolvidas

| Pacote | Versão resolvida | Uso na Fase 1 |
| --- | --- | --- |
| `flutter_riverpod` | 3.4.3 | Estado e injeção do banco |
| `go_router` | 18.1.2 | Rotas `/` e `/settings` |
| `sembast` | 3.10.0 | Banco local |
| `sembast_web` | 2.4.6+1 | Banco no IndexedDB (Web) |
| `path_provider` | 2.1.6 | Diretório do banco em plataformas com sistema de arquivos |
| `intl` | 0.20.3 | Formatação pt-BR nas próximas fases |
| `flutter_localizations` | SDK | Textos Material em pt-BR |
| `flutter_lints` | 6.0.0 (dev) | Lint |

O `pubspec.lock` foi gerado e deve ser versionado. O `pubspec.yaml` foi limpo apenas na descrição do projeto; comentários padrão do `flutter create` permanecem.

## 8. Estrutura de código criada

```text
lib/main.dart
lib/app/app.dart
lib/app/bootstrap.dart
lib/app/providers.dart
lib/app/router.dart
lib/app/theme.dart
lib/core/database/app_database.dart
lib/core/database/database_factory.dart
lib/core/database/database_factory_io.dart
lib/core/database/database_factory_stub.dart
lib/core/database/database_factory_web.dart
lib/core/database/migrations.dart
lib/core/errors/app_error.dart
lib/features/events/presentation/events_home_page.dart
lib/features/settings/presentation/settings_page.dart
lib/shared/layout/app_shell.dart
lib/shared/widgets/empty_state.dart
lib/shared/widgets/not_found_page.dart
test/app/app_smoke_test.dart
test/app/database_failure_test.dart
test/core/database/app_database_test.dart
```

Decisões de implementação relevantes:

- `bootstrap()` abre e migra o banco **antes** de `runApp`; falhas mostram `DatabaseFailureApp`, sem apagar dados.
- O banco é injetado por `ProviderScope` via `appDatabaseProvider`; testes usam `databaseFactoryMemory`.
- A fábrica de banco usa importação condicional (`io` → arquivo; `js_interop` → IndexedDB) e um stub seguro para plataformas não suportadas.
- O shell usa `NavigationBar` abaixo de 600 px e `NavigationRail` a partir de 600 px.
- A rota desconhecida exibe `NotFoundPage` com retorno para `/`.
- A interface está inteiramente em pt-BR e o `MaterialApp` fixa `Locale('pt', 'BR')`.

## 9. Verificações executadas na Fase 1

| Verificação | Comando/método | Resultado |
| --- | --- | --- |
| Versão do SDK | `flutter --version` | Flutter 3.47.9 stable; Dart 3.13.7; DevTools 2.60.0 |
| Diagnóstico | `flutter doctor -v` | Flutter e Windows OK; Android e Visual Studio ausentes (esperado) |
| Web habilitada | `flutter config --enable-web` | `enable-web` = `true` |
| Dispositivos | `flutter devices` | Windows, Chrome 156.0.8078.80 e Edge 156.0.4314.58 |
| Dependências | `flutter pub get` (via `pub add`) | Resolvidas; lock gerado |
| Formatação | `dart format .` | 21 arquivos, 0 alterações na última execução |
| Análise estática | `flutter analyze` | **No issues found!** |
| Testes | `flutter test` | **6 testes passando** |
| Build de produção | `flutter build web --release` | Concluído; aviso de dry run Wasm e tree-shaking de fontes |
| Execução em desenvolvimento | `flutter run -d web-server --web-port 8080` | App servido; bootstrap abriu o banco |
| Execução no Chrome | `flutter run -d chrome --web-port 8081` | Serviço de depuração conectado; app iniciou |
| Persistência | IndexedDB via DevTools/CDP | Base `amigo_secreto`; `meta.schemaVersion = 1`; `createdAt` mantido após recarregar |
| Renderização visual | Chrome headless + CDP, build release | Layout desktop (1280×900) e compacto (390×844) corretos, sem erros de console |

Detalhes dos testes (6 casos):

- `test/app/app_smoke_test.dart`: estado vazio + navegação para Configurações; uso de `NavigationBar` em tela compacta.
- `test/core/database/app_database_test.dart`: versão e metadados idempotentes; transação com erro não grava nada.
- `test/app/database_failure_test.dart`: tela segura quando o banco falha; ação “Tentar novamente” dispara a nova tentativa.

## 10. Limitações e ressalvas conhecidas

- **Screenshot no navegador embutido:** a aba automatizada não dispara `requestAnimationFrame` quando a janela do aplicativo desktop não está visível, então o Flutter não pinta quadros nessa aba e o screenshot nativo falha com “Screenshot needs a visible tab”. A verificação visual foi feita no mesmo build com Chrome headless via CDP, que renderizou corretamente. Isso é limitação do ambiente de automação, não do aplicativo.
- **Desvio de porta na execução manual:** o critério citava `flutter run -d chrome --web-port 8080`; a porta 8080 já estava ocupada pelo servidor web de desenvolvimento, então o Chrome foi executado na porta 8081. A origem 8080 foi validada com `-d web-server`, e a persistência do IndexedDB foi confirmada nela.
- **Rotas profundas em hospedagem estática:** o servidor estático simples usado na verificação devolveu 404 para `/settings`. A hospedagem da Fase 5 deve configurar fallback de SPA para `index.html`; o roteamento interno do `go_router` funciona no app.
- **Tema:** a verificação visual ocorreu com o tema escuro (preferência do navegador headless); o tema claro usa a mesma estrutura e os testes de widget não dependem de cor.
- **Armazenamento Web:** IndexedDB é vinculado à origem. Limpar dados do navegador apaga a organização; o backup só existe a partir da Fase 5.

## 11. Decisões consolidadas

- Plataforma inicial: **Flutter Web (PWA)**, com Android como evolução posterior.
- Sem backend no MVP.
- Persistência local com **Sembast** (`sembast_web` na Web).
- Estado com **Riverpod** sem code generation; navegação com **go_router**.
- Modelo **Pessoa reutilizável + Participante por evento**.
- Responsável é uma pessoa referenciada diretamente, sem cadeia e sem criar restrição.
- Restrições são a união de grupos com restrição ativa.
- Sorteio por matching bipartido completo + amostragem uniforme entre soluções válidas.
- WhatsApp por link universal `wa.me`, com confirmação manual do organizador.
- Backup JSON versionado, sem criptografia, tratado como sensível.

Detalhes e justificativas: `docs/CONTEXTO.md`, `docs/ARQUITETURA.md` e `docs/decisions/`.

## 12. Pendências e decisões que bloqueiam fases

| Pendência | Bloqueia | Padrão recomendado | Situação |
| --- | --- | --- | --- |
| Definir se Android entra no MVP | Fase 3 em diante | Fora do MVP | Aguardando; não bloqueia Web |
| Autorização da Fase 3 | Fase 3 | Pedido “pode implementar a próxima” após aceite da Fase 2 | **Autorizada em 2026-11-03** |
| Definir hospedagem/publicação e fallback de SPA | Fase 5 | Só com autorização | Aguardando |
| Confirmar limite de 200 participantes ativos | Fase 3 | 200 | Premissa |
| Confirmar exclusão definitiva de evento | Fase 2 | Exclusão com confirmação | Premissa adotada |
| Confirmar backup sem senha | Fase 5 | Aceitável com aviso | Premissa |

## 13. Riscos e observações

- **Instalação:** a sessão não é administrativa. O SDK está no perfil do usuário; não mover para `C:\Program Files`.
- **Atualização do SDK:** não atualizar no meio de uma fase sem autorização e registro.
- **Armazenamento Web:** IndexedDB é vinculado à origem e pode ser limpo. O backup será a única recuperação.
- **WhatsApp:** abrir a conversa não comprova envio; não haverá automação não oficial.
- **Dados reais:** nenhum dado pessoal real foi usado. Exemplos e testes devem continuar fictícios.
- **Repositório raiz:** há alterações não relacionadas; não revertê-las nem apagá-las.
- **Publicação:** nenhum deploy, commit ou envio de mensagem foi realizado.

## 14. Próxima ação

A Fase 7 foi aceita e commitada em `b5b9b68`. A Fase 8 está autorizada e em andamento. A infraestrutura Docker foi commitada em `74d1938`; Compose, builds, serviços e testes conteinerizados passaram localmente. O usuário criou o projeto Firebase `amigo-secreto-blacks`, onde Google foi validado localmente, e o projeto separado de staging `amigo-secreto-oculto`, com app Web, Hosting, Firestore em `southamerica-east1`, provedor Google ativado, domínios autorizados, APIs necessárias habilitadas, plano Blaze e repositório Docker. O usuário confirmou a criação de `online-draw-staging-runtime` e `github-staging-deployer`; a captura não mostra as permissões. Próximo passo: conferir os papéis de projeto do deployer e atribuir `Artifact Registry Writer` no repositório e `Service Account User` somente à conta runtime. Depois configurar WIF. CI/deploy seguem pendentes; não executar workflow nem publicar sem revisão e autorização específica.

## 15. Histórico

| Data | Evento | Resultado |
| --- | --- | --- |
| 2026-11-03 | Inventário do ambiente e revisão da documentação oficial | Ferramentas ausentes identificadas; versões de referência confirmadas |
| 2026-11-03 | Criação da documentação de planejamento | Fase 0 concluída; nenhuma instalação ou código |
| 2026-11-03 | Autorização da Fase 1 pelo usuário | Instalação e criação do esqueleto liberadas |
| 2026-11-03 | Instalação do Flutter 3.47.9 com verificação SHA-256 | SDK extraído no perfil do usuário; `PATH` atualizado |
| 2026-11-03 | Criação do projeto Flutter Web e implementação do esqueleto | Tema, rotas, banco, shell e testes criados |
| 2026-11-03 | Verificações finais da Fase 1 | 6 testes, análise limpa, build release e renderização Web confirmados |
| 2026-11-03 | Autorização para continuar a implementação | Fase 2 liberada pelo pedido do usuário |
| 2026-11-03 | Aceite da Fase 2 e autorização da próxima | Critérios verificados; Fase 3 autorizada pelo usuário |
| 2026-11-03 | Implementação principal da Fase 3 | Motor, persistência atômica e telas implementados; testes automatizados e fluxo visual manual verificados; aceite de acessibilidade pendente |
| 2026-11-03 | Implementação parcial da Fase 4 | Editor, links, fila e confirmação manual implementados; testes automatizados e build aprovados; revisão manual de navegador ainda pendente |

## 16. Fase 2 — implementação e aceite

O código contém modelos e repositórios para eventos, pessoas, participantes e grupos; migração do schema 1 para 2; rotas e formulários em pt-BR; resolução direta de responsável; criação inline de contato/grupo; busca, filtros, confirmações e revisão básica de pendências. Os critérios da fase foram aceitos após testes e validações manuais. O detalhe está em `docs/PLANO_IMPLEMENTACAO.md`, seção 5.

Os testes cobrem criação de evento/participante/grupo, migração 1→2, transações, validações, responsáveis, unicidade, revisão e preservação de dados ao criar grupo inline. Busca/filtro, aviso duplicado, contato responsável, persistência após recarga e layouts foram conferidos manualmente. Uma tentativa automatizada isolada de busca/filtro ficou presa no `pumpAndSettle`; foi retirada após a mesma função passar na verificação manual.

## 17. Verificações desta continuação

| Verificação | Comando | Resultado |
| --- | --- | --- |
| Formatação | `dart format .` | 64 arquivos; 0 alterações na rodada final |
| Formatação final | `dart format --output=none --set-exit-if-changed .` | 64 arquivos; 0 alterações |
| Análise | `flutter analyze` | Sem issues |
| Testes | `flutter test` | 36 testes passaram |
| Build Web release | `flutter run -d web-server --release --web-port 8787` | Build concluído em 85,2 s; servidor local usado para validação manual |

**Intercorrências:** as tentativas de automatizar o formulário de duplicidade e a busca/filtro com testes isolados de widget ficaram presas no harness durante `pumpAndSettle`; não foi possível atribuir causa ao app. A suíte final de 36 testes passou. Os mesmos fluxos foram verificados manualmente no navegador local.

**Verificações manuais adicionais:** criado evento e participantes fictícios em `http://127.0.0.1:8787`; o evento, responsáveis, telefones, situação e participantes permaneceram após recarregar. Busca por apelido, filtro de inativos, aviso de nome/telefone duplicados e salvamento após a confirmação foram demonstrados. O responsável externo foi resolvido pelo telefone direto. A interface foi conferida em viewport 360×800 e desktop. Não foram usados dados pessoais reais.

## 18. Fase 3 — implementação em andamento

**Escopo implementado nesta continuação:** algoritmo puro Hopcroft–Karp e amostragem uniforme por caminhos alternados; diagnóstico sem relaxamento automático; migração do schema 2 para 3; persistência transacional de draw, assignments e deliveries; snapshots do dono, sorteado, destinatário, telefone, mensagem e data; verificação de `pairingRevision`; idempotência para retry com o mesmo ID; bloqueio de alterações nos repositórios de participantes, pessoas e grupos; invalidação com preservação do histórico; rota e tela com confirmação e revelação individual.

**Preparação do repositório:** README reorganizado para GitHub com descrição curta, requisitos, configuração, comandos, arquitetura, estado real, política de desenvolvimento assistido por IA e limitações; caminhos de máquina e identificador da conta local foram generalizados na documentação. O `pubspec.yaml` agora descreve apenas recursos já implementados. O repositório Git independente foi inicializado e publicado no remoto `origin`; o commit inicial `0383fad` está em `main` e a cópia local estava limpa após o push.

**Verificações executadas:**

| Verificação | Comando | Resultado |
| --- | --- | --- |
| Formatação | `dart format .` | 73 arquivos; 1 arquivo formatado |
| Formatação final | `dart format --output=none --set-exit-if-changed .` | 73 arquivos; sem alterações |
| Análise | `flutter analyze` | Sem issues |
| Testes | `flutter test` | 45 testes passaram |
| Build | `flutter build web --release` | Concluído; build Web gerado; compilação em 71,5 s |
| Casos focados | `flutter test test/features/draw test/core/database/app_database_test.dart` | 12 testes passaram |

**Verificação manual do fluxo em 360×800:** em origem local temporária, criados evento e três participantes com nomes fictícios; a revisão permitiu o sorteio e explicou que os contatos ausentes geram entrega manual; confirmação explícita gravou resultado; os três resultados estavam ocultos; revelar um cartão mostrou apenas seu destinatário; recarregar a rota manteve o mesmo sorteio e tornou a ocultá-lo novamente; tentar editar participante mostrou bloqueio e atalho para a tela de sorteio; a invalidação exibiu contagens (zero conversas abertas e zero envios confirmados) e voltou a habilitar novo sorteio. Não houve envio externo. O servidor local foi encerrado ao fim da verificação.

**Situação naquele ponto:** ainda faltavam testes estáveis da UI e revisão de acessibilidade. A seção 19 acrescentou a cobertura automatizada; a revisão manual foi concluída e aceita pelo usuário na seção 20.

### Verificação e preparação para publicação em 2026-11-03

| Verificação | Comando | Resultado |
| --- | --- | --- |
| Formatação | `dart format .` | 73 arquivos; nenhuma alteração |
| Formatação final | `dart format --output=none --set-exit-if-changed .` | Sem alterações |
| Análise | `flutter analyze` | Sem issues |
| Testes unitários e de widget | `flutter test` | 45 testes passaram |
| Integração (comando genérico) | `flutter test integration_test` | Não executou: há mais de um dispositivo e o comando exige seleção explícita |
| Integração Web (Chrome) | `flutter test integration_test -d chrome` | Não suportado pelo runner: dispositivos Web não são aceitos nesse modo |
| Integração Windows | `flutter test integration_test -d windows` | Não executou: o projeto não tem plataforma Windows configurada |
| Integração Web (driver) | `flutter drive -d chrome --driver=test_driver/integration_test.dart --target=integration_test/app_flow_test.dart` | Aguardou conexão do serviço de depuração por cerca de um minuto; encerrado sem resultado. Comando atualizado no README e neste documento para nova tentativa em ambiente com Chrome/driver disponível |
| Build Web release | `flutter build web --release` | Concluído em 74,5 s; build gerado |
| Publicação Git | `git push -u origin main` | Concluído; `origin/main` confirmado em `0383fad` |

Os telefones exibidos nos testes, exemplos e dicas da interface usam faixas fictícias de teste. A execução do fluxo de integração permanece pendente e não deve ser reportada como aprovada. A publicação do repositório foi concluída; o desenvolvimento retomou a Fase 3 na seção seguinte.

## 19. Continuação da Fase 3 — tela de resultado e acessibilidade

**Alterações:** os botões de revelar/ocultar agora têm rótulos semânticos que identificam o participante e área mínima de 48×48 px. Os botões de ação da tela e das confirmações usam altura mínima de 48 px. A revelação continua individual; o texto visível identifica o conteúdo como resultado. Foram adicionados testes de widget para resultado oculto por padrão, revelação de um único cartão, rótulo semântico, alvo de toque e viewport 360×800 com escala de texto 2.0. Outro teste confirma que a tela identifica pelo nome o participante sem opção válida. Testes de domínio cobrem esse diagnóstico e demonstram saída com mais de um ciclo.

**Verificações executadas em 2026-11-03:**

| Verificação | Comando | Resultado |
| --- | --- | --- |
| Formatação | `dart format --output=none --set-exit-if-changed .` | 74 arquivos; sem alterações após a formatação |
| Análise | `flutter analyze` | Sem issues |
| Testes focados | `flutter test test/features/draw` | 13 testes passaram |
| Suíte completa | `flutter test` | 50 testes passaram |
| Build Web release | `flutter build web --release` | Concluído; compilação em 95,1 s |

**Pendente naquele ponto:** revisão manual de teclado, ordem de foco, leitor de tela e contraste. A seção 20 registra a conclusão dessa revisão e o aceite da Fase 3.

## 20. Aceite da Fase 3 e autorização da Fase 4

Em 2026-11-03, o usuário confirmou que a revisão manual solicitada para teclado, ordem de foco, leitor de tela e contraste ocorreu sem problemas e autorizou o início da próxima fase. A Fase 3 fica aceita. O runner de integração Web permaneceu sem resultado por limitação do ambiente, registrada na seção 18; os testes unitários/widget, a persistência e os fluxos observáveis foram verificados por meios automatizados e manuais.

A Fase 4 está autorizada. Seu escopo segue a seção 7 de `docs/PLANO_IMPLEMENTACAO.md` e o ADR-004: modelo de mensagem validado, destinatário direto, link universal `wa.me`, fila e confirmação manual. Não enviar automaticamente, não usar automação não oficial e não iniciar backup. A próxima ação de implementação está descrita na seção 3.

## 21. Fase 4 — implementação parcial

**Implementado:** parser Dart puro com variáveis permitidas, chaves validadas e limite de 2.000 code points; prévia fictícia; reutilização da normalização E.164 e do resolvedor direto de responsável; URI `wa.me` codificada; launcher injetável com `url_launcher`; fila por entrega individual; abrir, reabrir, copiar, filtrar e confirmar; entrega sem contato para ação manual; transições persistidas; editor que oferece atualizar só pendentes; validação do modelo também na criação/edição do evento.

**Verificações executadas em 2026-11-03:**

| Verificação | Comando | Resultado |
| --- | --- | --- |
| Dependências | `flutter pub get` | Concluído; `url_launcher 6.3.3` resolvido e lock atualizado |
| Formatação | `dart format --output=none --set-exit-if-changed .` | 85 arquivos; sem alterações |
| Análise | `flutter analyze` | `No issues found!` |
| Testes focados | `flutter test test/features/delivery test/features/participants/domain/phone_number_test.dart test/features/participants/domain/guardian_resolver_test.dart test/features/draw/data/draw_repository_test.dart` | 34 testes passaram |
| Suíte completa | `flutter test` | 73 testes passaram |
| Build Web release | `flutter build web --release` | Concluído em 80,2 s; saída em `build/web` |

**Cobertura acrescentada:** sucesso/falha do launcher fake, status aberto sem confirmação, cópia sem alterar status, filtro de pendentes, confirmação manual sem telefone, telefone/link/modelo e atualização transacional somente de pendentes. Um teste do repositório de sorteio verifica entregas e mensagens individuais para três participantes que compartilham o mesmo responsável.

**Pendente:** verificar visualmente editor e fila no Chrome/Edge em viewport compacto e desktop; testar que o link abre o destino com texto preenchido usando somente telefone fictício, sem enviar a mensagem; conferir cópia e navegação. A tentativa de automação do navegador foi interrompida antes de interagir porque não foi possível identificar com segurança a URL da aba já aberta; nenhum dado foi inserido e nenhuma conversa foi aberta. O teste de integração Web continua pendente pela limitação de Chromedriver já registrada na seção 18. A Fase 4 permanece parcial e a Fase 5 não foi iniciada nem autorizada.

## 22. Autorização da Fase 5

Em 2026-11-03, o usuário pediu para implementar a próxima fase. A Fase 5 fica autorizada e é o escopo atual. A Fase 4 foi liberada para transição por essa solicitação; sua conferência visual de click-to-chat permanece explicitamente não demonstrada e será mantida como limitação, sem afirmar que houve teste manual.

## 23. Fase 5 — backup, recuperação e acabamento

**Implementado:** backup JSON UTF-8 versão 1 com todos os stores, IDs/chaves preservados, limite de 10 MB, validação de esquema e relações, prévia, confirmação explícita e substituição em uma transação. Exportação sugere nome com data e não inclui dados pessoais no nome. A tela de backup avisa sobre telefones/resultados e a tela de resultado recomenda exportar. A tela de falha do banco oferece restauração de arquivo validado antes de tentar abrir novamente. Exclusão de evento agora remove sorteios, atribuições e entregas relacionadas na mesma transação para evitar referências órfãs. `.gitignore` cobre arquivos de backup. O manifesto mantém os ícones PWA existentes e descreve o app local-first.

**Verificações executadas em 2026-11-03 e 2026-11-04:**

| Verificação | Comando | Resultado |
| --- | --- | --- |
| Dependências | `flutter pub get` | Concluído; `file_picker 13.3.2` e `file_picker_web 4.2.0` resolvidos |
| Formatação final | `dart format --output=none --set-exit-if-changed .` | 93 arquivos; 0 alterações |
| Análise | `flutter analyze` | `No issues found!` |
| Testes focados | `flutter test test/features/backup test/features/events/data/event_repository_test.dart` | 13 testes passaram |
| Regressão completa | `flutter test` | 82 testes passaram |
| Desempenho do sorteio | Teste `sorteia 200 participantes ativos` em `test/features/draw/domain/draw_engine_test.dart` | Pareamento válido de 200 pessoas; duração isolada ainda não medida, então o critério de desempenho permanece pendente |
| Build Web release | `flutter build web --release` | Concluído em 76,8 s; build gerado em `build/web` |
| Execução local | `flutter run -d web-server --release --web-hostname 127.0.0.1 --web-port 8787` | Servidor release iniciado; título “Amigo Secreto” carregou no navegador integrado |
| Artefatos servidos | GET `/`, `/manifest.json`, `/icons/Icon-maskable-512.png` em `http://127.0.0.1:8787` | Todos responderam HTTP 200; HEAD não é suportado pelo servidor Flutter |
| Exportação Web | Chrome integrado, origem local isolada, backup vazio | Download iniciado e mensagem corrigida para orientar a conferir downloads; não foi interpretado como cancelamento |
| Importação Web | Chrome integrado, arquivo fictício vazio e fixture com 200 participantes | Prévia validada, confirmação explícita apresentada e importação concluída |
| Layout e navegação | Chrome integrado; 360×800, 768×1024 e 1280×900; fluxo fictício | Sem corte dos controles principais; ordem por teclado observada no grupo de semântica |
| Sorteio em release | Chrome integrado, 1280×900, fixture de 200 participantes | Tela de sorteio disponível em aproximadamente 1,06 s após navegação; uma medição, não benchmark estatístico |
| Link click-to-chat | Chrome integrado, telefone fictício | Abriu a página oficial `api.whatsapp.com` com telefone e texto preenchido; nenhum botão de envio foi acionado. Após o redirecionamento, emojis foram exibidos como `�` |
| Teste automatizado de contraste | `flutter test test/app/theme_accessibility_test.dart` | Pares principais da paleta clara/escura atendem contraste 4,5:1 |
| Restauração pela tela de falha | `flutter test test/app/database_failure_test.dart --reporter expanded` | 3 testes passaram; restauração e tentativa de reabrir exercitadas com dependências injetadas |
| Fixture de desempenho | `flutter test test/tools/draw_performance_fixture_test.dart --reporter expanded` | 1 teste passou; gera arquivo fictício em `%TEMP%\amigo-secreto-backup-test-200.json` |
| Formatação final | `dart format --output=none --set-exit-if-changed .` | 95 arquivos; 0 alterações |
| Análise final | `flutter analyze` | `No issues found!` |
| Regressão final | `flutter test` | 87 testes passaram |
| Tentativa de integração | `flutter test integration_test` | Falhou porque há mais de um dispositivo conectado; tentativa com `-d chrome` informa que Web não é suportado por esse comando |
| Driver de integração Web | `flutter drive -d chrome --driver=test_driver/integration_test.dart --target=integration_test/app_flow_test.dart` | Compilou/iniciou Chrome, mas ficou sem progresso após “Waiting for connection from debug service on Chrome”; interrompido após mais de 3 min. Fluxo não considerado aprovado |
| Build Web release final | `flutter build web --release` | Concluído em 108,6 s; saída em `build/web`; aviso informativo de dry-run Wasm e tree-shaking de fontes |
| Guia de publicação | Revisão documental | `docs/DEPLOY.md` descreve o artefato, fallback de rotas, HTTPS e verificações; nenhum provedor foi escolhido nem publicação realizada |

**Ainda não verificado manualmente:** Edge; leitor de tela real (Narrator/NVDA); zoom do navegador em 200%; teste físico de alvos de toque. O teste automatizado de contraste usa os pares principais da paleta e não substitui inspeção visual completa. A abertura do click-to-chat foi demonstrada com dado fictício, mas a exibição de emojis após o redirecionamento ficou incorreta; o URI inicial do app estava percent-encoded em UTF-8, então a origem da conversão precisa ser isolada antes de alterar a implementação. A Fase 5 permanece **parcial**. Não foi feito deploy nem envio real.

**Intercorrências e impacto:** a primeira checagem de formatação detectou apenas `test/tools/draw_performance_fixture_test.dart`; o arquivo foi formatado e a checagem repetida passou. A primeira análise encontrou importações desnecessárias e um `print` no helper; todos foram removidos e a análise repetida passou. O teste de restauração usa banco Sembast em memória, cujo conteúdo se perde ao fechar; por isso o widget verifica o fluxo de restauração e retry, enquanto preservação de dados importados segue coberta pelos testes do serviço de backup. O runner de integração Web não concluiu no ambiente: `flutter test integration_test -d chrome` declara Web não suportado e `flutter drive` permaneceu aguardando a conexão do serviço de depuração; o fluxo não é contabilizado como executado.

**Ponto exato de retomada:** Fase 5 aceita pelo usuário em 2026-11-05; suas limitações de verificação independente estão registradas abaixo. Continuação ativa na Fase 6.

## 24. Continuação da revisão da Fase 5 — 2026-11-05

**Verificações desta sessão:** `flutter devices` detectou Windows, Chrome e Edge. `flutter test test/tools/draw_performance_fixture_test.dart --reporter expanded` passou (1 teste; fixture exclusivamente fictícia). `flutter run -d web-server --release --web-hostname 127.0.0.1 --web-port 8793` compilou o app; a tela vazia foi inspecionada em viewport 360×800 e os controles e textos permaneceram visíveis, sem corte aparente. O servidor temporário foi encerrado.

**Limitação de evidência:** `flutter run -d edge --release --web-port 8794` compilou, mas falhou ao iniciar o Edge após três tentativas. A tentativa de revisão com automação do computador foi interrompida antes de navegar para o app no Edge. A tecla de zoom não produziu uma mudança observável no navegador integrado; portanto, zoom manual em 200% não foi verificado pelo agente. O Narrator está instalado (`C:\Windows\system32\Narrator.exe`), mas não foi executado. Em seguida, o usuário informou “tudo certo” e autorizou encerrar F5 e iniciar F6; registramos o aceite do usuário, sem transformar as limitações do agente em testes executados.

**Próximo passo histórico:** retomar as limitações acima se for necessária uma comprovação independente em Edge, leitor de tela ou zoom manual.

**Tentativa no Chrome em 2026-11-05:** `flutter run -d chrome --release --web-port 8795` compilou o app e abriu a janela “Amigo Secreto - Google Chrome”. A automação não conseguiu determinar a URL atual da janela no Windows; backup, zoom e leitor de tela não foram verificados pelo agente nessa tentativa. Depois, o usuário confirmou a revisão e aceitou a Fase 5. A origem local usou armazenamento novo e não recebeu dados reais.

## 25. Autorização e início da Fase 6 — 2026-11-05

O usuário autorizou encerrar a Fase 5 e iniciar a próxima fase após abrir o app no Chrome em `http://localhost:8795/#/settings`, informando “tudo certo”. Registramos o aceite do usuário. Limitação de evidência: a automação não conseguiu inspecionar a janela Chrome, nem validar independentemente Edge, Narrator ou zoom manual; isso permanece como limitação de verificação, sem invalidar a autorização expressa do usuário.

A Fase 6 implementará um modo de evento online separado dos eventos locais. O sorteio será calculado no serviço Dart e seus pares nunca retornarão à área do organizador; cada link público terá acesso somente ao resultado associado ao token. Login Google protege a área do organizador. O envio pelo WhatsApp continuará manual. Nenhuma conta de nuvem será criada e nenhum deploy será feito nesta fase sem autorização específica.

**Primeiro passo planejado:** extrair o motor de sorteio e seus modelos para um pacote Dart puro compartilhado pelo Flutter e pelo serviço, e criar serviço de domínio testável. Essa primeira entrega está concluída abaixo.

## 26. Fase 6 — primeira entrega: motor compartilhado e serviço de domínio

**Implementado:** `packages/draw_engine` contém o algoritmo, matching e modelos Dart puros. O app Flutter importa o pacote mantendo os imports de domínio atuais via exports. `server/` é um pacote Dart independente com `OnlineDrawService`, interface de armazenamento, tokens bearer de 256 bits gerados com `Random.secure`, armazenamento por hash SHA-256, DTO do organizador sem campos de resultado, revelação individual, validação de participantes e revogação. Os links usam fragmento `#/reveal/<token>`.

**Verificações executadas em 2026-11-05:**

| Verificação | Comando | Resultado |
| --- | --- | --- |
| Dependências Flutter | `flutter pub get` | Resolvido pacote local `draw_engine` |
| Testes do motor | `flutter test test/features/draw/domain/draw_engine_test.dart` | 8 testes passaram, incluindo 200 participantes, restrições e uniformidade |
| Testes de domínio do serviço | `dart pub get` e `dart test` em `server/` | 2 testes passaram: links não expõem pares, token inválido e revogação |
| Análise do serviço | `dart analyze` em `server/` | Sem issues |
| Regressão Flutter | `flutter test` | 87 testes passaram |
| Análise Flutter | `flutter analyze` | Sem issues |
| Formatação | `dart format --output=none --set-exit-if-changed .` | 102 arquivos; 0 alterações |
| Build Web | `flutter build web --release` | Concluído em 124,1 s; avisos informativos Wasm dry-run e tree-shaking |
| Diff | `git diff --check` | Sem erros de whitespace |

**Intercorrências:** a primeira execução dos testes do serviço falhou porque o teste não importava o pacote que declara `DrawRequest`; o import foi corrigido e os 2 testes passaram. A primeira análise Flutter reportou 4 issues de estilo; construtor e imports foram ajustados, e a análise repetida passou. Nenhum dado real foi usado.

**Limites desta entrega:** ainda não há servidor HTTP, autenticação Google, persistência Firestore, regras de segurança, UI de evento online nem Firebase Emulator. O serviço de domínio usa armazenamento injetado; não pode receber tráfego de produção.

**Próximo passo exato:** implementar API HTTP local e testar seu contrato, adicionar verificação de ID token Firebase e adaptador Firestore pelo Emulator. Só depois integrar a UI; nenhuma criação de projeto cloud ou publicação sem autorização.

## 27. Continuação da Fase 6 — API, Firebase e primeira UI

**Implementado nesta continuação:**

- API HTTP Dart em `server/`: sorteio autenticado por evento, revelação pública individual e revogação restrita ao organizador dono do evento. Respostas do organizador incluem somente participante, destinatário, telefone opcional e URL; respostas públicas incluem somente participante e destinatário sorteado.
- Validação Firebase ID token via Firebase Authentication account lookup; autenticação inválida recebe 401, evento alheio recebe 403 e tokens inválidos/revogados recebem 404 sem detalhes.
- `FirestoreOnlineDrawStore` usando REST, com hash de token como ID de documento, gravação em lote atômica, precondição de `updateTime` e avanço de `pairingRevision`. Token de acesso de produção vem da identidade de serviço do Cloud Run.
- `firebase.json`, `firestore.rules` (nega todo acesso via cliente), e `server/Dockerfile` para preparar a hospedagem e o serviço sem criar projeto nem publicar.
- Flutter tem entrada separada de evento online, login Google, formulário de participantes/destinatário/WhatsApp/grupos, ação manual para abrir o WhatsApp, botão de revogar com confirmação e rota de revelação. Opções Firebase e URL da API são `--dart-define`; sem elas a parte local segue disponível.
- README e documentos de ambiente/arquitetura atualizados com comandos locais e privacidade.

**Verificações executadas nesta continuação:**

| Verificação | Comando | Resultado |
| --- | --- | --- |
| Análise Flutter | `flutter analyze` | Sem issues |
| Testes Flutter | `flutter test` | 87 testes passaram |
| Formatação | `dart format --output=none --set-exit-if-changed .` | 112 arquivos, 0 alterações |
| Build Web | `flutter build web --release` | Concluído em 125,9 s; avisos informativos Wasm dry-run e tree-shaking |
| Análise do servidor | `dart analyze` em `server/` | Sem issues |
| Testes do servidor | `dart test` em `server/` | 6 testes passaram: API HTTP, Firestore REST simulado e 200 participantes |
| Binário do servidor | `dart compile exe bin/server.dart -o $env:TEMP\online-draw-server-check.exe` | Compilado; executável temporário removido depois da verificação |
| Diff | `git diff --check` | Sem erros; Git só avisou normalização LF/CRLF em arquivos alterados |

Firebase CLI e Java não estão disponíveis no ambiente; nenhum Firebase Emulator foi iniciado. Nenhuma chamada a projeto cloud foi feita. A primeira análise Flutter encontrou issues de estilo/layout e o teste inicial do adaptador detectou contagem de requests errada no próprio teste; tudo foi corrigido antes da execução final acima.

**Limitações e próximo passo exato:** o armazenamento foi validado contra HTTP simulado, ainda não contra o Firestore Emulator; login Google/Hosting também depende de projeto Firebase local ou demo e não foi verificado no navegador. Repetir análise/testes/build do app, corrigir falhas e executar Emulator (Auth e Firestore), cenário ponta a ponta e revisão Chrome. Confirmar que grupos, limites, HTTP responses e erros funcionam no fluxo visual. Fase 6 permanece parcial; não criar projeto Google nem fazer deploy sem autorização específica.

## 28. Pedido de transição após a Fase 6 — 2026-11-11

O usuário pediu para iniciar a próxima fase. A transição não foi feita porque a Fase 6 continua parcial pelos critérios da seção 9 e não existe escopo/critério de aceite definido para uma Fase 7. O próximo trabalho autorizado permanece fechar a verificação da Fase 6 com Firebase Emulator e fluxo no Chrome, sem criar projeto cloud ou fazer deploy. Depois do aceite da Fase 6, definir e autorizar a próxima fase no plano antes de implementá-la.

## 29. Correção do rascunho do modo online — 2026-11-11

O usuário informou que participantes adicionados pareciam não salvar. A análise confirmou que o formulário online guardava os campos somente nos controladores da tela até concluir o sorteio; sair da rota ou recarregar descartava o rascunho. O cadastro de participante local continua persistindo pela sua própria camada Sembast.

**Correção:** adicionado o store local `onlineDrafts`, com salvamento automático do nome, participantes, destinatários, telefones, texto dos grupos e, após o sorteio, links/revogações. A tela restaura o rascunho ao reabrir na mesma origem/dispositivo. Esse store não foi adicionado à lista explícita do `BackupService`, portanto backup JSON não contém links bearer. Rascunhos não sincronizam entre dispositivos e limpar os dados do site os remove. Corrigida também a porta de API no README: API 8090, Firestore Emulator 8080 e Flutter Web 8081.

**Verificação executada:** `flutter analyze` sem issues; `flutter test` com 88 testes passando, incluindo teste de restauração do rascunho e exclusão do backup; `flutter build web --release` concluído em 82,1 s; `dart format --output=none --set-exit-if-changed .` sem mudanças. O Emulator/browser continuam pendentes conforme seção 27.

## 30. Preparação do roteiro de validação do Emulator — 2026-11-11

Ao detalhar a validação, foi identificado que o servidor usava chamadas Firestore sem credencial no Emulator, mas `firestore.rules` nega todo acesso do cliente. `server/bin/server.dart` agora usa o token local `owner` somente quando `FIRESTORE_EMULATOR_HOST` está configurado; fora do Emulator continua usando o token metadata do Cloud Run. O roteiro passo a passo foi adicionado em `docs/TESTES.md`, incluindo leitura REST anônima esperada como 403. Firebase CLI/JDK e Emulator não estão disponíveis aqui, então esse caminho ainda precisa ser executado pelo usuário.

**Verificações após o ajuste:** `dart analyze` sem issues em `server/`; `dart test` com 6 testes passando; `dart format --output=none --set-exit-if-changed .` sem alterações; `git diff --check` limpo (avisos apenas de normalização CRLF do Git). Permanecem pendentes o fluxo real no Emulator/Chrome, teste automatizado de regras e teste de concorrência/lote Firestore com 200 resultados.

## 31. Validação manual do fluxo de links no Firebase Emulator — 2026-11-12

O usuário iniciou Auth e Firestore Emulator com o projeto fictício `demo-amigosecreto`, executou `dart analyze` (sem issues) e `dart test` no serviço (6 testes passaram), e iniciou a API local na porta 8090. O Flutter não conseguiu iniciar o Chrome com o dispositivo `chrome`; com `-d web-server --web-hostname 127.0.0.1 --web-port 8081`, o usuário abriu o app manualmente no Chrome.

**Validação manual confirmada pelo usuário:** login Google simulado pelo Auth Emulator com identidade fictícia; geração de links; cada link abriu somente seu resultado em janela anônima, sem login; reabertura manteve o resultado; revogação bloqueou o link; botão WhatsApp preparou somente o link e nenhuma mensagem foi enviada. O link gerado inicialmente com `localhost` não abriu nesse servidor ligado a IPv4 `127.0.0.1`; usar `http://127.0.0.1:8081` como `PUBLIC_BASE_URL` e abrir sempre essa mesma origem resolveu o teste. O roteiro em `docs/TESTES.md` foi ajustado para registrar essa configuração e o fallback de navegador realmente usado.

**Testes automatizados adicionados e executados nesta sessão:** `dart analyze` em `server/` sem issues; `dart test` em `server/` com as variáveis do Emulator configuradas: 9 testes passaram, incluindo negação de leitura/escrita anônimas pelas regras, lote real de 200 resultados e conflito concorrente de `pairingRevision` com apenas um vencedor. O novo teste é ignorado quando `FIRESTORE_EMULATOR_HOST` não está configurado. A suíte inicialmente falhou ao carregar o teste por avaliar o host nulo antes de aplicar o `skip`; a inicialização foi corrigida e a execução repetida passou.

**Estado:** implementação e critérios automatizados do Firestore estão verificados localmente, mas a Fase 6 ainda não está aceita. Permanecem pendentes na interface do Chrome o token inventado e o sorteio impossível (três participantes no mesmo grupo restrito). Nenhum recurso cloud foi criado, deploy realizado ou mensagem enviada.

## 32. Ajustes da experiência online — 2026-11-12

O usuário informou que não conseguiu configurar os grupos online e que a tela não permitia cancelar/refazer o sorteio. A inspeção confirmou que o serviço já aplicava os grupos recebidos, mas a tela exigia texto manual no formato `nome: pessoa, pessoa`, sem edição de tipo ou restrição, desabilitava o botão após gerar links e sempre enviava `pairingRevision = 1`.

**Implementado:** a tela agora permite criar grupos do tipo Família/Casal/Outro, escolher participantes, ativar ou desativar a restrição e salvar esses dados no rascunho local. As restrições ativas são enviadas ao mesmo motor Dart usado pelo modo local. Grupos online são separados dos grupos de eventos locais. Depois de um sorteio, alterações mostram aviso e a ação “Refazer sorteio e invalidar links atuais” pede confirmação. A nova chamada avança a revisão; o commit do Firestore substitui resultados e remove hashes antigos atomicamente. A tela informa que somente o organizador precisa entrar; cada link individual continua sem exigir login. Respostas `draw_impossible` agora produzem orientação para rever grupos/participantes.

**Verificações executadas:** `flutter analyze` sem issues; `flutter test` com 88 testes passando; `flutter build web --release` concluído em 70,0 s; `dart analyze` em `server/` sem issues; `dart test test/firestore_emulator_integration_test.dart --reporter expanded` com 3 testes passando no Emulator, incluindo avanço de revisão e ausência dos resultados anteriores; `dart format` no novo arquivo de teste sem alterações pendentes.

**Pendente:** revisão manual no Chrome desta nova tela e do fluxo de refazer; também token inventado e sorteio impossível no formulário. A ferramenta de controle do navegador não conseguiu confirmar com segurança a URL da janela Chrome e encerrou a inspeção; nenhuma interação foi feita. O usuário pode atualizar o app em execução com `r` no terminal do Flutter e continuar em `http://127.0.0.1:8081`. Nenhum recurso cloud foi criado, deploy realizado ou mensagem real enviada.

## 33. Decisão de conversão entre modos — 2026-11-12

O usuário confirmou que conversão local ↔ online será uma cópia, preservando o evento de origem. Registrei em ADR-007: copiar cadastro, contatos/destinatários e grupos após revisão; gerar um sorteio novo no modo de destino; nunca transportar os pares existentes; não revogar links da origem silenciosamente. A conversão online → local depende dos dados cadastrais disponíveis no rascunho local e não recuperará pares do servidor.

Essa decisão não amplia a Fase 6 ativa. A implementação requer uma fase futura com critérios de aceite para prévia, confirmação do envio de dados pessoais local → servidor, duplicidades e disponibilidade do rascunho na conversão online → local. Nenhum código de conversão ou recurso externo foi criado nesta entrega documental.

## 34. Aceite da Fase 6 — 2026-11-12

O usuário informou que realizou e aprovou as quatro validações manuais pendentes: configuração de grupos e restrições no online, refazer o sorteio invalidando os links da revisão anterior, resposta segura para token inventado e bloqueio amigável de um sorteio impossível sem gerar links. Com as validações principais já confirmadas anteriormente e a suíte automatizada passando, o usuário autorizou concluir a Fase 6.

**Evidências automatizadas registradas nesta fase:** Flutter `analyze` sem issues; `flutter test` com 88 testes; build Web release concluído; `dart analyze` sem issues em `server/`; suíte do servidor com 9 testes passando contra o Firestore Emulator, incluindo regras de acesso, lote de 200 resultados e concorrência de revisão; formatação verificada em 115 arquivos sem alterações; `git diff --check` sem erros (avisos de normalização LF/CRLF do Git).

**Resultado:** Fase 6 aceita pelo usuário. A experiência online continua localmente validada com emuladores; projeto Firebase real, domínio e deploy não foram configurados nem publicados, conforme escopo. O próximo passo é definir e autorizar uma fase futura; ADR-007 registra a conversão como cópia preservando a origem e criando um novo sorteio.

## 35. Início da Fase 7 — 2026-11-12

O usuário autorizou iniciar a próxima fase. O escopo foi definido no plano como cópia local ↔ online, conforme ADR-007, sem publicação. A ação “Copiar para evento online” mostra prévia e confirmação, preserva a origem e deve criar um rascunho online independente. Dados só são enviados ao serviço após confirmação específica do envio e do sorteio.

Implementada ação de copiar o rascunho online para novo evento local. A gravação é uma transação Sembast, cria novas identidades, preserva participantes ativos/inativos, destinatários e grupos, e ignora eventuais chaves de links/atribuições presentes no mapa de entrada. A cópia fica sem sorteio e não revoga nem altera a origem. Destinatários repetidos dentro da cópia podem compartilhar uma identidade; cadastros locais anteriores nunca são mesclados automaticamente. O modo online atual não dispõe de campo separado para data ou apelido, então esses campos não são preserváveis em local → online. Na direção local → online, uma segunda confirmação, anterior à requisição, autoriza o envio dos nomes/contatos; cancelar deixa o rascunho pendente e intacto.

**Verificações executadas:** `flutter analyze` sem issues; `flutter test` com 90 testes passando; teste específico da persistência de cópia com 2 cenários passando; `dart format --output=none --set-exit-if-changed .` verificou 117 arquivos sem mudanças; `flutter build web --release` concluído; no servidor, `dart analyze` sem issues e `dart test` com 6 aprovados e 3 testes do Emulator ignorados porque `FIRESTORE_EMULATOR_HOST` não estava definido; `git diff --check` sem erros (avisos de normalização LF/CRLF).

**Estado:** Fase 7 parcial, não aceita. Ainda falta revisar no Chrome os diálogos de prévia/cancelamento, cópia de evento local sorteado, proteção dos links ao tentar substituir rascunho e a cópia online → local mantendo a origem acessível. Também falta cobertura automatizada direta da prévia/cancelamento e erro de rascunho ausente. Nenhum deploy, envio WhatsApp ou acesso a serviço Firebase real foi feito.

## 36. Planejamento da Fase 8 — 2026-11-12

O usuário pediu registrar como próxima fase uma melhoria de ambiente com Docker e automação para preparar o projeto para Firebase. O plano agora inclui Compose local para Flutter Web, API Dart e Auth/Firestore Emulators; build repetível; pipeline de CI; configuração de Hosting/Firestore e entrega da API no Cloud Run; documentação de requisitos iniciais de projeto, IAM, Authentication, domínio e reversão.

Ficou registrado que Firebase de produção é serviço gerenciado, não um serviço Firebase hospedado pelo Docker Compose. Os artefatos serão construídos/publicados separadamente: Web no Hosting e API no Cloud Run. A Fase 8 está apenas planejada, aguardando a conclusão/aceite da Fase 7 e autorização para implementação. Criação de projeto real, cobrança, aplicação de infraestrutura e deploy continuam fora do escopo autorizado.

## 37. Diagnóstico de sorteio e vários eventos online — 2026-11-12

O usuário relatou erro genérico ao criar sorteio online tanto de evento novo quanto de cópia local, e pediu criar/gerenciar múltiplos eventos e recuperar o anterior após reiniciar. A orientação curta de dois terminais omitiu a API Dart; o sorteio precisa do terceiro terminal (API na porta 8090). Além disso, o Flutter usava `localhost:8090` enquanto o servidor estava configurado para IPv4; o comando agora usa `127.0.0.1:8090`. Essas são causas prováveis do erro reportado; falta o usuário retestar com a API ativa.

O armazenamento anterior usava uma única chave local `current` e não havia tela de lista; isso impedia criar e reabrir eventos online independentes. A Fase 7 foi ampliada a pedido do usuário para suportar vários rascunhos por ID, listar/reabrir eventos, preservar links de cada um e migrar o registro legado `current`. Os dados continuam locais à origem/perfil do navegador; não são sincronizados nem recuperáveis do Firestore em outro dispositivo.

**Implementado nesta continuação:** repositório multi-rascunho; migração do antigo registro; nova tela lista de eventos online e rotas para criar/abrir por ID; cópia local → online cria evento separado; botões retornam à lista; cliente e tela distinguem API indisponível, 400, 401, 403, 409 e 500 com mensagens orientativas; documentação e comandos agora indicam três terminais e o endereço `127.0.0.1`.

**Verificações desta continuação:** testes do repositório de rascunhos com 3 cenários passaram, incluindo dois eventos sem sobrescrever links e migração de `current`; `flutter analyze` sem issues; `flutter test` com 92 testes passando; `dart format --output=none --set-exit-if-changed .` verificou 118 arquivos sem alterações; `flutter build web --release` concluído em 77,7 s; `dart analyze` no servidor sem issues; `dart test` com 6 aprovados e 3 testes do Emulator ignorados por ausência de `FIRESTORE_EMULATOR_HOST`; `git diff --check` sem erros, com avisos Git de normalização LF/CRLF.

**Pendente:** teste manual no Chrome com API ativa e parada; criação/reabertura de múltiplos eventos; conversões e preservação de links. A causa do erro original ainda é provável, não confirmada pelo usuário; a execução anterior de dois terminais realmente não iniciava a API, e a URL foi alinhada para IPv4 `127.0.0.1`. Fase 7 permanece parcial; sem Firebase real, deploy ou WhatsApp.

## 38. Correção de saída e exclusão de eventos online — 2026-11-12

O usuário relatou que “Sair” não atualizava a sessão e que não havia como cancelar/excluir um evento online. A tela lia `FirebaseAuth.currentUser` apenas durante o build, sem observar alterações posteriores; a lista de eventos também não oferecia exclusão.

**Implementado:** a tela agora observa `authStateChanges`, aguarda `signOut` e atualiza o estado para oferecer novo login. A lista de eventos tem ação de exclusão com confirmação destrutiva. Para rascunho não enviado ao servidor, remove apenas o ID escolhido do IndexedDB. Para sorteio existente ou tentativa que possa ter criado registro remoto, exige login, pede à API a exclusão autenticada do documento do evento e dos resultados referenciados; o servidor usa um único commit condicionado ao `updateTime` e verifica a propriedade. O rascunho local só é removido após sucesso remoto. API inacessível, falta de sessão e falta de acesso mantêm o rascunho e mostram orientação. Cancelar o diálogo não altera dados. A exclusão é definitiva e os links daquele evento deixam de funcionar.

**Verificações executadas:** `dart format --output=none --set-exit-if-changed .` verificou 118 arquivos sem mudanças; `flutter analyze` sem issues; `flutter test` com 92 testes passando; `flutter build web --release` concluído em 120,5 s (avisos informativos de dry-run Wasm e tree-shaking); `dart analyze` no servidor sem issues; `dart test` com 8 testes passando e 3 testes de integração ignorados por ausência de `FIRESTORE_EMULATOR_HOST`; testes novos cobrem autorização da exclusão pela API, invalidação de todos os links, commit Firestore atômico e isolamento ao excluir um rascunho local. `git diff --check` passou sem erros; Git emitiu apenas avisos de normalização LF/CRLF. Nenhuma publicação ou uso de Firebase real foi realizado.

**Pendente à época desta alteração:** conferir no Chrome com Auth/Firestore Emulators o logout, cancelamento e confirmação da exclusão; os testes automatizados não substituem essa validação visual/ponta a ponta. A pendência foi resolvida pelo usuário conforme registrado na seção 39.

## 39. Aceite da Fase 7 — 2026-11-12

O usuário informou que concluiu todas as validações que faltavam e que tudo funcionou. Isso confirma os fluxos manuais no Chrome documentados nas seções 14 e 18 de `docs/TESTES.md`, incluindo retomada e isolamento de eventos online, conversão/cancelamento, desligamento da API, saída da conta e exclusão confirmada/cancelada com invalidação dos links do evento excluído.

As verificações automatizadas da implementação mais recente foram registradas na seção 38: 92 testes Flutter, 8 testes do servidor, análises Flutter/Dart sem issues, formatação verificada e build Web release concluído. Três testes de integração do Firestore foram ignorados na execução local mais recente porque o Emulator não estava configurado; as validações manuais do usuário usaram os emuladores conforme o fluxo combinado. Não houve criação de Firebase de produção, deploy, commit/push ou envio real de WhatsApp.

**Resultado:** Fase 7 aceita e commitada em `b5b9b68`. A Fase 8 (Docker e automação para Firebase/Cloud Run) foi autorizada pelo usuário depois do commit e iniciou nesta continuação.

## 40. Início da Fase 8 — Docker e automação — 2026-11-12

Após o aceite manual da Fase 7, o usuário pediu atualizar a fase, fazer o commit e iniciar a próxima após ele. A Fase 7 foi commitada em `b5b9b68` (`feat: complete phase 7 online event management`); em seguida o usuário autorizou a Fase 8. Não houve push.

**Implementado até aqui:** `compose.yaml` define Web, API Dart e Firebase Auth/Firestore Emulators, com volumes de dados/cache e portas publicadas só em `127.0.0.1`; `firebase.docker.json` altera apenas os hosts de bind necessários dentro do stack. `docker/Dockerfile.web` baixa Flutter 3.47.9 do arquivo oficial e valida seu SHA-256; `server/Dockerfile` fixa Dart 3.13.7, compila serviço e expõe `/health`, com runtime Debian Trixie compatível; `docker/Dockerfile.emulators` fixa Firebase CLI 15.36.0 e usa Node 22/JDK 21. `.env.example`, `.gitignore` e `.dockerignore` definem valores de demo e protegem env/credenciais. `verify.yml` automatiza config, checks, testes Emulator, build e smoke test; `deploy-staging.yml` é workflow separado, manual, restrito à branch `main`, Environment `staging`, confirmação `yes` e WIF. README e docs incluem setup e reversão.

**Verificações locais executadas:** análise sintática passou para `compose.yaml`, os dois workflows GitHub e os dois JSON Firebase; `dart format --output=none --set-exit-if-changed .` verificou 118 arquivos sem alterações; `flutter analyze` sem issues; `flutter test` com 92 testes passando; `dart analyze` sem issues no serviço; `dart test` com 9 testes passando e 3 testes Firestore Emulator ignorados por `FIRESTORE_EMULATOR_HOST` ausente; novo teste da API verifica `/health` sem autenticação. Na revisão final, `git diff --check` terminou sem erros; o Git emitiu apenas avisos de normalização LF/CRLF.

**Tentativa adicional de validação (2026-11-12):** `docker --version`, `docker compose version` e `docker info` falharam porque o comando `docker` não existe no PATH; os caminhos padrão do Docker Desktop também não contêm o executável e Podman está ausente. `java -version` também falhou, então não há como iniciar Firebase Emulator neste ambiente. Validações no host concluídas: `dart format --output=none --set-exit-if-changed .` (118 arquivos, 0 alterados), `flutter analyze` sem issues, `flutter test` com 92 testes passando, `flutter build web --release` concluído em 71,7 s, `dart analyze` sem issues no servidor e `dart test` com 9 testes passando; 3 testes do Firestore Emulator foram ignorados por `FIRESTORE_EMULATOR_HOST` ausente. `git diff --check` terminou sem erros, com avisos Git de normalização LF/CRLF. Continuam pendentes `docker compose config`, builds de imagens, subida do Compose, health checks reais e os três testes de integração do Firestore. Workflow de staging não foi acionado; nenhum projeto, billing, recurso cloud, imagem ou deploy foi criado.

**Estado à época:** Fase 8 parcial e em andamento, com Docker ainda indisponível. A validação foi retomada quando o usuário informou a instalação; resultados atuais e próximo passo estão registrados na seção 41. Staging só poderá ser acionado depois de configurar/revisar o Environment e WIF e autorizar o deploy ao projeto de staging.

## 41. Validação conteinerizada da Fase 8 — 2026-11-13

O usuário informou que instalou Docker, então a validação pendente foi retomada. Docker 29.9.3 e Docker Compose 5.7.0 foram detectados; `docker info` conectou ao Engine. `Copy-Item .env.example .env` criou a configuração local ignorada pelo Git, e `docker compose config` passou.

Os primeiros builds encontraram três problemas reais e foram corrigidos antes de considerar qualquer resultado final: (1) Git bloqueava o checkout Flutter extraído em `/opt/flutter` por ownership; a imagem agora marca somente esse diretório como `safe.directory`; (2) Firebase CLI 15.36.0 rejeitou Java 17 e exigiu Java 21, então a imagem de Emulator passou para `node:22-trixie-slim` com `openjdk-21-jre-headless`; (3) o perfil `flutter-tests` usava shell login, que limpava o `PATH`, e o analyze precisava das dependências Dart do servidor, enquanto o contexto copiava `.dart_tool` local; Compose agora usa `sh -c`, `.dockerignore` exclui `.dart_tool` recursivamente e a imagem Flutter executa `dart pub get` em `server/`.

**Resultados finais:** `docker compose up --build --detach` concluiu; `docker compose ps` mostrou Web, API e Emulators `healthy`. `/health` respondeu `{"status":"ok"}`; Web, Auth Emulator e Firestore Emulator responderam HTTP 200. `docker compose --profile test run --build --rm flutter-tests` passou: `dart format --output=none --set-exit-if-changed .` (118 arquivos, 0 alterados), `flutter analyze` sem issues, `flutter test` com 92 testes e `flutter build web --release` concluído em 93,7 s. `docker compose --profile test run --build --rm api-tests` passou com 12 testes: os 9 testes HTTP/unidade e os 3 testes Firestore Emulator foram executados e passaram (regras anônimas, 200 resultados e concorrência de revisão). Nenhum teste do Emulator foi ignorado nessa execução.

**Pendências:** a inspeção visual/interativa do fluxo Web no Chrome não foi possível porque a ferramenta de automação encerrou a ação ao não conseguir determinar com confiança a URL atual do navegador. Web HTTP 200 e testes de API não substituem validar login no Auth Emulator, gravação pelo fluxo Web e persistência após recarga no Chrome. O workflow CI ainda não foi executado no GitHub e o deploy de staging não foi acionado. Não houve publicação nem envio WhatsApp.

**Estado à época:** Fase 8 permanecia parcial. O usuário informou depois que o Docker estava instalado e os resultados das validações estão na seção 41. Staging exige configuração prévia de Environment/WIF e autorização específica. Docker Compose mantém o stack local ativo nas portas 8081, 8090, 9099, 8080 e 4000; `docker compose down` encerra os serviços sem apagar os volumes.

## 42. Melhoria da experiência online — 2026-11-13

O usuário pediu que criar e gerenciar eventos online fique organizado como o fluxo local, com abas/áreas separadas, e solicitou uma atualização visual das telas e da experiência. A autorização foi registrada como extensão explícita da Fase 8, sem concluir ou substituir as validações ainda pendentes. Antes do redesign, a infraestrutura Docker validada foi separada no commit `74d1938` (`feat: add containerized development stack`); esse commit não marca a Fase 8 como concluída e não foi enviado ao GitHub.

**Implementado:** `OnlineEventWorkspace` separa o formulário em quatro áreas navegáveis (Evento, Participantes, Grupos e Revisão e links), com ações de continuidade entre etapas. As áreas de participantes e grupos têm cartões próprios; grupos iniciam recolhidos para diminuir a página; revisão resume participantes ativos e grupos restritos e concentra sorteio/refação e gestão de links. Login, sair, cópia para modo local, confirmação de sorteio, revogação, salvamento e links mantêm os handlers atuais. A lista online ganhou cabeçalho/ação principal, métricas e cartões com estado. O tema global agora usa superfícies mais suaves, campos, botões e cartões arredondados com alvos de toque mínimos preservados.

**Validações executadas:** `dart format lib/app/theme.dart lib/features/online_draw/presentation/online_draw_page.dart lib/features/online_draw/presentation/online_draw_events_page.dart lib/features/online_draw/presentation/online_event_workspace.dart` terminou com 4 arquivos verificados e 0 alterações na formatação final; `flutter analyze` terminou sem issues (8,8 s na última execução); `docker compose up --build --detach web` recompilou o build Web release em 107,9 s e recriou somente o serviço Web; `docker compose ps` indicou os 3 serviços saudáveis. Web, Auth e Firestore responderam HTTP 200 e a API respondeu `{"status":"ok"}`. `git diff --check` passou sem erros, com avisos Git de normalização LF/CRLF. Nenhum teste automatizado foi executado nesta alteração.

**Pendências:** inspeção visual e interação no Chrome com Auth/Firestore Emulators não concluídas. A ferramenta de automação encerrou a tentativa ao não conseguir determinar com confiança a URL atual do navegador; HTTP 200/build/análise não substituem esse fluxo. Execução do CI no GitHub e deploy de staging também continuam pendentes.

**Estado:** Fase 8 parcial; redesign implementado e buildado localmente, mas ainda precisa da conferência do usuário no Chrome conforme seção de UX de `docs/TESTES.md`. O servidor Docker segue ativo em `http://127.0.0.1:8081`; os arquivos do redesign estão sem commit.

## 43. Preparação do login Google real — 2026-11-13

O usuário pediu preparar Firebase e autenticação Google reais para publicar o modo online em produção e autorizou commit. Isso estende a Fase 8; não autoriza criar recursos cloud, habilitar billing ou publicar. O usuário informou que ainda não criou um projeto Firebase.

**Implementado:** `FirebaseConfiguration` agora exige os cinco valores do app Web, não inicializa Firebase com configuração ausente e bloqueia um projeto `demo-*` quando os emuladores estão desligados. `USE_FIREBASE_EMULATORS` e os argumentos genéricos do Docker passam a ter padrão seguro (desligado e sem IDs demo); Compose continua ligando o Emulator com valores fictícios. A tela de login explica a conta simulada no Emulator e apresenta instruções para domínios não autorizados, provedor Google desativado, popup bloqueado, rede e chave inválida. O workflow de staging rejeita configurações demo. README, ambiente, arquitetura, requisitos, plano, testes e guia de deploy agora registram a configuração real, domínios OAuth, Firestore, identidade mínima Cloud Run e o roteiro de validação.

**Validações executadas:** `docker compose config --quiet` passou. `dart format --output=none --set-exit-if-changed .` verificou 119 arquivos, 0 alterados. `flutter analyze` passou sem issues após corrigir uma referência inicial ao formatador de erro e novamente após exigir `FIREBASE_AUTH_DOMAIN` e recusar valores demo em builds sem emuladores. `flutter build web --release` concluiu em 93,2 s sem opções Firebase; o build final da imagem local Compose compilou o app com configuração demo/emuladores em 84,7 s. `docker compose build web` seguido de `docker compose up --detach web` atualizou somente o contêiner Web final; os 3 serviços ficaram saudáveis. Web respondeu HTTP 200 e `/health` respondeu `{"status":"ok"}`. `git diff --check` não encontrou erros; Git reportou somente normalização LF/CRLF no Windows. Nenhum teste automatizado foi executado nesta alteração.

**Pendências:** não é possível validar Google real nem staging sem projeto Firebase, app Web, Google provider, domínios Hosting autorizados e configuração de IAM/WIF. A inspeção manual no Chrome do aviso do Emulator e do popup continua pendente; a conta de teste deve ser fictícia. Workflow, CI e deploy não foram executados e nenhum recurso cloud foi criado.

**Estado:** Fase 8 parcial. Próxima ação: o usuário cria o projeto Firebase, cria o site Hosting e o app Web, habilita Google Authentication, cadastra os domínios e fornece somente o ID do projeto/configuração pública do app Web para preparar e revisar staging. Produção exige revisão e autorização explícitas antes de qualquer deploy.

## 44. Projeto Firebase criado pelo usuário — 2026-11-13

O usuário informou que criou o projeto Firebase `amigo-secreto-blacks`, configurou o Hosting em `https://amigo-secreto-blacks.web.app/`, criou o banco Firestore e registrou um app Web. A configuração pública do app foi recebida nesta conversa. A chave Web não foi copiada para arquivos do repositório.

**Estado confirmado pelo usuário:** projeto Firebase, app Web e banco Firestore criados. As capturas do Console mostram Google ativado e os domínios `localhost`, `amigo-secreto-blacks.firebaseapp.com` e `amigo-secreto-blacks.web.app` autorizados. O usuário confirmou que o Google Sign-In real funcionou no build local em Chrome. A configuração pública do app foi recebida nesta conversa; a chave Web não foi copiada para arquivos do repositório.

**Escopo dessa validação:** o login real foi confirmado, mas o fluxo completo (API Cloud Run com identidade real, leitura/gravação de eventos e sorteio online) ainda não foi exercitado. `127.0.0.1` não aparece na lista capturada; use `localhost` para teste local ou cadastre o IP se optar por ele. Cloud Run, IAM/WIF, Environment de staging, CI e deploy continuam pendentes. Nenhum comando de Firebase/Google Cloud foi executado pelo agente e nenhum deploy foi feito.

**Próxima ação:** preparar um projeto isolado de staging, configurar Cloud Run e IAM/WIF conforme `docs/DEPLOY.md`, depois validar o fluxo online completo e o CI. Não apontar o workflow de staging para o projeto pretendido para produção. Publicar continua condicionado a revisão e autorização específica.

## 45. Login Google real validado localmente — 2026-11-14

O usuário confirmou que a autenticação Google real funcionou no build Flutter Web local, iniciado em `localhost:8082` com a configuração do app Firebase `amigo-secreto-blacks` e `USE_FIREBASE_EMULATORS=false`. A validação confirma o provedor Google, os domínios autorizados e o fluxo de login no Chrome.

**Limites:** a API local ainda usa o projeto demo; portanto, essa validação não cobre chamadas autenticadas à API, persistência de eventos no Firestore real, sorteio online, revogação/revelação de links ou persistência de sessão após recarregar. Nenhum deploy ou recurso Cloud Run/IAM foi criado pelo agente. Nenhum teste automatizado foi executado nesta etapa.

**Próximo passo:** criar/preparar um projeto separado de staging e configurar a identidade Cloud Run e Workload Identity Federation para GitHub Actions. Depois, executar o fluxo online completo e o CI. Manter o projeto atual reservado para produção até a definição explícita do destino de cada deploy.

## 46. Preparação isolada de staging — 2026-11-14

Ao revisar `.github/workflows/deploy-staging.yml`, encontrei uma inconsistência: o Environment fornece `FIREBASE_WEB_API_KEY`, mas a validação do build usava `FIREBASE_API_KEY`; com `set -u`, o workflow falharia antes de publicar. A validação agora usa o nome configurado e o contêiner de build recebe um alias explícito `FIREBASE_API_KEY`. O workflow também bloqueia o ID de produção `amigo-secreto-blacks`.

`docs/DEPLOY.md` agora descreve o setup manual de um projeto de staging isolado, localização Firestore, APIs, Artifact Registry, contas de execução/deploy, permissões limitadas, condição WIF restrita ao repository ID `1444917641`, owner ID `63379011` e branch `main`, e Environment `staging` no GitHub. Nenhum recurso foi criado no Google Cloud, nenhum billing foi habilitado e nenhum workflow/deploy foi executado. A configuração inclui aviso de custos e não pede chave JSON.

**Verificação:** `git diff --check` passou sem erros. Nenhum teste automatizado nem CI foram executados nesta alteração. O Google Cloud CLI não está instalado no ambiente local; o roteiro usa o Console Web para configuração, então não é pré-requisito desta etapa.

**Próxima ação registrada naquela atualização:** criar projeto separado, banco e informar o ID/domínio/região. Concluída na seção 47; seguir agora a próxima ação registrada abaixo.

## 47. Projeto de staging e região Firestore confirmados — 2026-11-14

O usuário criou o projeto Firebase/GCP separado `amigo-secreto-oculto`, registrou nele o app Web, criou os sites Hosting `amigo-secreto-oculto.web.app` e `amigo-secreto-oculto.firebaseapp.com`, e criou o banco Firestore `(default)`. A captura do Console confirma edição Standard, modo Native e região `southamerica-east1`.

Na captura original, ainda faltava confirmar Google e Authorized domains; essa confirmação foi feita depois e está registrada na seção 48. O login real ainda não foi exercitado nesse staging. Cloud Run, Artifact Registry, billing, contas de serviço, IAM/WIF, Environment do GitHub, execução de CI/deploy e fluxo online completo seguem pendentes.

`southamerica-east1` (São Paulo) pode ser usado como `GCP_REGION` para Cloud Run e Artifact Registry; a documentação oficial lista essa região para ambos. Essa configuração também deixa o serviço na região do Firestore.

**Verificação desta atualização:** documentação revisada e `git diff --check` passou sem erros (Git exibiu apenas avisos de normalização LF/CRLF no Windows). Nenhum teste, comando Firebase/Google Cloud, criação de recurso ou deploy foi executado.

**Próxima ação registrada naquela atualização:** confirmar Google e os domínios autorizados; concluída conforme a seção 48. Avançar agora para configurar APIs e Artifact Registry de staging; não acionar o workflow de deploy antes da revisão de variáveis e da confirmação explícita.

## 48. Google Auth e domínios de staging confirmados — 2026-11-14

As capturas do Firebase Console no projeto `amigo-secreto-oculto` mostram o provedor Google como **ativado** e os domínios `amigo-secreto-oculto.firebaseapp.com` e `amigo-secreto-oculto.web.app` em **Authorized domains**. `localhost` também está autorizado. Isso confirma a configuração do Console, mas o usuário ainda não confirmou o fluxo de login real usando o app desse projeto.

**Próxima ação registrada naquela atualização:** habilitar as APIs e revisar billing/Artifact Registry; habilitação das APIs concluída pelo usuário, conforme seção 49. Continuam pendentes billing, repositório, IAM/WIF e Environment do GitHub.

**Verificação desta atualização:** os dois screenshots foram revisados como evidência de provedor Google ativado e domínios listados. Documentação atualizada e `git diff --check` passou sem erros (com avisos de normalização LF/CRLF do Git no Windows); nenhum teste, comando Cloud, alteração de conta ou deploy foi executado.

## 49. APIs de staging habilitadas pelo usuário — 2026-11-14

O usuário informou que habilitou todas as APIs necessárias no projeto `amigo-secreto-oculto`. O estado foi registrado como confirmação do usuário, sem acesso independente ao Console. Nenhum recurso de cobrança, Artifact Registry, Cloud Run, IAM/WIF, workflow ou deploy foi criado pelo agente.

**Próxima ação registrada naquela atualização:** revisar custos, vincular billing e criar o repositório Artifact Registry; concluída pelo usuário conforme seção 50. Seguir agora com a conta de serviço runtime.

**Verificação:** documentação atualizada; `git diff --check` passou sem erros. Nenhum teste ou comando Cloud foi executado pelo agente.

## 50. Billing e Artifact Registry de staging confirmados — 2026-11-14

O usuário informou que o projeto `amigo-secreto-oculto` passou para o plano Firebase Blaze e criou o repositório Docker. A URL fornecida, `southamerica-east1-docker.pkg.dev/amigo-secreto-oculto/amigo-secreto-staging`, confirma o ID do projeto, região `southamerica-east1` e nome do repositório `amigo-secreto-staging`.

**Próxima ação registrada naquela atualização:** criar a conta runtime e conceder `Cloud Datastore User`; o usuário informou que a criou após receber essas instruções. A atribuição do papel não foi inspecionada independentemente. Seguir com a conta de deploy.

**Verificação:** os dados do repositório e a mudança para Blaze foram registrados a partir da confirmação do usuário. `git diff --check` passou sem erros. Nenhum comando Cloud, teste, alteração de IAM ou deploy foi executado pelo agente.

## 51. Conta de serviço runtime criada pelo usuário — 2026-11-14

O usuário informou que criou a conta `online-draw-staging-runtime` no projeto `amigo-secreto-oculto` após o passo a passo de criação e concessão do papel `Cloud Datastore User` (`roles/datastore.user`). Não foi enviada captura da lista de permissões; o papel consta como esperado, mas ainda não foi verificado visualmente. Nenhuma conta, papel ou chave foi alterada pelo agente.

**Próxima ação:** criar `github-staging-deployer`. No assistente, conceder a essa conta no projeto os papéis `Cloud Run Admin`, `Firebase Hosting Admin`, `Firebase Rules Admin`, `API Keys Viewer` e `Service Usage Consumer`. Em etapas separadas, limitar `Artifact Registry Writer` ao repositório `amigo-secreto-staging` e `Service Account User` à conta `online-draw-staging-runtime`. Não criar chave JSON. Depois configurar WIF com as restrições de repositório e branch em `docs/DEPLOY.md`.

**Verificação:** estado registrado conforme relato do usuário; `git diff --check` passou sem erros. Nenhum teste ou comando Cloud executado.

**Próxima ação registrada naquela atualização:** criar o deployer e conceder os papéis de projeto. A captura da seção 52 confirma que as contas foram criadas, mas não exibe os papéis. Verificar os papéis e fazer as duas concessões com escopo restrito antes do WIF.

## 52. Contas de serviço de staging criadas — 2026-11-14

A captura enviada pelo usuário mostra `github-staging-deployer` e `online-draw-staging-runtime` como **Ativado** no projeto `amigo-secreto-oculto`. Ela confirma a criação das duas contas, mas não apresenta os papéis IAM atribuídos. As concessões indicadas durante a criação (cinco papéis de projeto no deployer e `Cloud Datastore User` no runtime) ainda precisam ser conferidas na tela de IAM.

**Próxima ação:** conferir no IAM do projeto que `github-staging-deployer` tem `Cloud Run Admin`, `Firebase Hosting Admin`, `Firebase Rules Admin`, `API Keys Viewer` e `Service Usage Consumer`. Em seguida, conceder `Artifact Registry Writer` (`roles/artifactregistry.writer`) somente no repositório `amigo-secreto-staging` e `Service Account User` (`roles/iam.serviceAccountUser`) somente na conta `online-draw-staging-runtime`. Depois configurar o WIF conforme `docs/DEPLOY.md`. Nenhum papel foi alterado pelo agente.

**Verificação:** captura revisada; estado das contas registrado e `git diff --check` passou sem erros. Nenhum teste, comando Cloud, alteração IAM ou deploy executado.

## 53. Permissões de escopo restrito confirmadas pelo usuário — 2026-11-14

O usuário confirmou que concluiu as duas concessões IAM de escopo restrito para `github-staging-deployer`: `Artifact Registry Writer` (`roles/artifactregistry.writer`) no repositório `amigo-secreto-staging` e `Service Account User` (`roles/iam.serviceAccountUser`) somente na conta `online-draw-staging-runtime`. O agente não tem acesso ao Console para inspecionar essas concessões de forma independente.

**Próxima ação:** verificar no IAM do projeto se a conta `github-staging-deployer` tem os cinco papéis de projeto requeridos: `Cloud Run Admin`, `Firebase Hosting Admin`, `Firebase Rules Admin`, `API Keys Viewer` e `Service Usage Consumer`. Se confirmados, seguir a configuração do Workload Identity Federation descrita na seção 5 de `docs/DEPLOY.md`, sem criar chave JSON. Nenhum deploy deve ser executado nesta etapa.

**Verificação:** confirmação textual do usuário registrada. Nenhum teste ou comando Cloud foi executado; nenhum recurso ou permissão foi alterado pelo agente.

## 54. Papéis IAM do staging conferidos pelo usuário — 2026-11-14

A captura da página IAM confirma para `github-staging-deployer@amigo-secreto-oculto.iam.gserviceaccount.com` os papéis `Cloud Run Admin`, `Firebase Rules Admin`, `Firebase Hosting Admin`, `Service Usage Consumer` e `API Keys Viewer`. Também mostra `online-draw-staging-runtime@amigo-secreto-oculto.iam.gserviceaccount.com` com `Cloud Datastore User`. Junto à confirmação anterior de concessões no recurso Artifact Registry e na conta runtime, os papéis planejados do IAM estão cobertos conforme evidência fornecida pelo usuário.

**Próxima ação:** configurar Workload Identity Federation conforme `docs/DEPLOY.md`, restringindo a federação ao repositório GitHub `Alanpss/AmigoSecretoFlutter` e à branch `main`; então conceder Workload Identity User à identidade federada na conta `github-staging-deployer`. Não criar chave JSON e não executar deploy nesta etapa.

**Verificação:** captura da página IAM revisada; nenhuma chamada Cloud, teste ou alteração de IAM foi executada pelo agente. A configuração WIF e o Environment do GitHub continuam pendentes.

## 55. Pool e provedor OIDC de staging criados — 2026-11-14

A captura do Console mostra o pool `github-actions` ativado, um provedor OIDC ativado e o número do projeto `833149683923` no campo Principal do IAM. O nome exibido do provedor não revela necessariamente seu ID imutável; esse ID precisa ser conferido nos detalhes do provedor e usado depois na variável GitHub `GCP_WORKLOAD_IDENTITY_PROVIDER`. A captura não comprova os mapeamentos de atributos nem a condição de confiança.

**Próxima ação registrada:** confirmar no provedor os mapeamentos `google.subject=assertion.sub`, `attribute.repository_id=assertion.repository_id`, `attribute.repository_owner_id=assertion.repository_owner_id`, `attribute.ref=assertion.ref` e a condição do repositório/branch indicada em `docs/DEPLOY.md`. Depois, conferir o ID imutável do provedor para preencher o nome completo em `GCP_WORKLOAD_IDENTITY_PROVIDER`. O número do projeto para o principal federado é `833149683923`. Não gerar chave JSON nem fazer deploy.

**Verificação:** captura revisada; nenhum teste, chamada Cloud ou alteração de IAM foi executado pelo agente. O estado foi registrado com base na evidência do usuário.

## 56. Vínculo WIF com o deployer confirmado pelo usuário — 2026-11-14

O usuário confirmou que concluiu no Console o fluxo **Conceder acesso usando a identidade temporária de conta de serviço**, selecionando `github-staging-deployer` e filtrando pelo atributo `repository_id=1444917641`. Isso deve conceder `Workload Identity User` somente à identidade desse repositório; a concessão foi informada pelo usuário e não pôde ser verificada diretamente pelo agente.

**Próxima ação registrada:** abrir os detalhes do provedor OIDC e confirmar os mapeamentos, a condição de confiança para repository ID `1444917641`, owner ID `63379011` e branch `refs/heads/main`, além do ID imutável do provedor. Então configurar o Environment `staging` no GitHub. A vinculação não inclui deploy e não exige download de configuração ADC.

**Verificação:** confirmação textual do usuário registrada; nenhum teste ou comando Cloud executado e nenhum recurso alterado pelo agente.

## 57. Provedor WIF de staging verificado pelo usuário — 2026-11-14

As capturas mostram o provedor OIDC ativo, ID imutável `github-actions`, emissor GitHub Actions e público-alvo padrão. Os mapeamentos visíveis correspondem a `google.subject=assertion.sub`, `attribute.ref=assertion.ref`, `attribute.repository_id=assertion.repository_id` e `attribute.repository_owner_id=assertion.repository_owner_id`. A condição exibida limita o acesso a repository ID `1444917641`, owner ID `63379011` e branch `refs/heads/main`. Com o vínculo WIF relatado na seção 56, o identificador confirmado para a variável `GCP_WORKLOAD_IDENTITY_PROVIDER` é `projects/833149683923/locations/global/workloadIdentityPools/github-actions/providers/github-actions`.

**Próxima ação:** configurar no GitHub o Environment `staging`, restringir deployments à branch `main` e adicionar as variáveis requeridas em `docs/DEPLOY.md`. Revisar os valores antes de qualquer execução manual do workflow. Nenhum deploy foi autorizado ou executado.

**Verificação:** as duas capturas do usuário foram revisadas; `git diff --check` passou. O Git avisou que normalizará LF para CRLF em `docs/DEPLOY.md`; nenhum teste ou comando Cloud foi executado.

## 58. Valores Firebase Web informados no Environment — 2026-11-14

Após localizar `apiKey` e `messagingSenderId` na configuração do app Web Firebase, o usuário respondeu “feito” ao passo de cadastrá-los no Environment `staging`. O registro considera essas duas variáveis adicionadas pelo usuário, sem inspeção independente do GitHub. Não se presume que as outras variáveis já estejam cadastradas.

**Próxima ação:** conferir no Environment `staging` a lista completa exigida pelo workflow em `.github/workflows/deploy-staging.yml` e confirmar que deployments estão limitados à branch `main`. Não iniciar o workflow até uma revisão dos nomes e valores; a execução publica Hosting, regras Firestore e a API Cloud Run no projeto de staging.

**Verificação:** confirmação textual do usuário registrada. Nenhum workflow, teste, comando Cloud ou deploy foi executado pelo agente.

## 59. Revisão do Environment staging — 2026-11-14

A captura do Environment `staging` mostra as 13 variáveis exigidas pelo workflow. Os valores visíveis de projeto, região, Artifact Registry, serviço Cloud Run, Firebase app/domain e base URL correspondem à configuração esperada. O valor de `GCP_WORKLOAD_IDENTITY_PROVIDER` está preenchido literalmente como `O valor completo acima`, que é um texto de instrução e não um identificador válido; API key e sender ID foram ocultados na captura, portanto seus conteúdos não foram conferidos. A tela de deployment branches não foi incluída.

**Próxima ação:** editar `GCP_WORKLOAD_IDENTITY_PROVIDER` para `projects/833149683923/locations/global/workloadIdentityPools/github-actions/providers/github-actions` e confirmar que **Deployment branches and tags** permite somente `main`. Não executar ainda o workflow, pois ele publica Hosting, regras Firestore e Cloud Run.

**Verificação:** captura revisada; erro de configuração identificado e registrado. Nenhum teste ou workflow executado; o agente não alterou variáveis do GitHub.

## 60. WIF corrigido e branch de staging restrita — 2026-11-14

O usuário informou que substituiu o texto incorreto da variável `GCP_WORKLOAD_IDENTITY_PROVIDER` pelo valor correto. A captura do Environment confirma **Selected branches and tags** com a única regra `main`. A captura também mostra Required reviewers desmarcado; não há gate de aprovação configurado. Os valores de API key e sender ID continuam sem verificação visual porque estavam ocultos na captura anterior.

**Próxima ação:** revisar os valores restantes do Environment e decidir se adicionará uma pessoa de confiança como revisor obrigatório. O workflow é manual, limitado à branch `main` e exige confirmação `yes`; sua execução publica no Hosting, atualiza Cloud Run e publica regras Firestore, então requer autorização específica antes de iniciar.

**Verificação:** a captura confirma a regra `main`; correção de `GCP_WORKLOAD_IDENTITY_PROVIDER` registrada conforme relato textual do usuário. `git diff --check` passou; nenhum workflow ou deploy foi iniciado.

## 61. Variáveis Firebase conferidas no Environment — 2026-11-14

A captura mais recente mostra as 13 variáveis no Environment `staging`. Os valores visíveis incluem `FIREBASE_MESSAGING_SENDER_ID=833149683923`, o app ID `1:833149683923:web:6a5fd4534c00b7266dac26`, projeto/domínio Firebase corretos, região/repositório/serviço Cloud Run e URL Hosting esperados. `FIREBASE_WEB_API_KEY` está preenchida; seu valor não foi copiado para a documentação. O campo `GCP_WORKLOAD_IDENTITY_PROVIDER` começa com `projects/833149683923/locations/global/workloadIde...`, mas o restante é truncado pela interface; o usuário relatou ter corrigido seu valor para o caminho completo correto.

**Próxima ação:** pelo ícone de cópia ou edição, comparar localmente `GCP_WORKLOAD_IDENTITY_PROVIDER` com `projects/833149683923/locations/global/workloadIdentityPools/github-actions/providers/github-actions`. A branch `main` já está confirmada na captura anterior. Required reviewers segue desativado; não é obrigatório para o workflow manual, mas não há gate separado de aprovação. Não executar a publicação sem autorização específica.

**Verificação:** captura revisada; nenhum teste ou workflow executado, nenhum segredo copiado para a documentação e nenhum deploy iniciado.

## 62. Revisão prévia do deploy de staging — 2026-11-14

O usuário confirmou que revisou e corrigiu os valores das variáveis no Environment `staging`. A captura confirma a lista de 13 variáveis e a restrição do Environment à branch `main`; `GCP_WORKLOAD_IDENTITY_PROVIDER` foi confirmado pelo usuário. O workflow `.github/workflows/deploy-staging.yml` foi revisado estaticamente: é manual (`workflow_dispatch`), só executa em `main` com confirmação `yes`, rejeita o projeto de produção `amigo-secreto-blacks`, envia a imagem Dart ao Artifact Registry, cria/atualiza `amigo-secreto-api-staging` no Cloud Run com a conta runtime e acesso HTTP público, compila o Flutter Web com configuração Firebase real, publica Hosting e as regras Firestore e executa smoke checks de `/health` e da raiz Hosting. `firebase.json`, `firestore.rules`, `server/Dockerfile`, `docker/Dockerfile.web` e `server/bin/server.dart` foram lidos; a configuração usa `build/web`, fallback para `index.html`, nega acesso Firestore direto do cliente e usa porta 8080 para Cloud Run. O workflow passa o `--project` explicitamente à Firebase CLI; `.firebaserc` não existe e não é necessário para essa chamada.

No momento da revisão, o ambiente Git estava limpo na branch `main`, com HEAD `0f0de81`. A revisão foi somente estática: nenhum teste, chamada Cloud, alteração de configuração remota ou deploy foi feito. **Required reviewers está desativado**, então não há gate separado de aprovação no GitHub Environment.

**Próxima ação:** a autorização explícita para deploy em staging foi concedida pelo usuário em 2026-11-14. Antes de iniciar, foi aberto o formulário do workflow no GitHub; apesar de a branch selecionada ser `main`, o input apareceu como `false/true`, divergindo das opções `no/yes` e da condição `inputs.confirm_staging == 'yes'` no workflow versionado. A execução foi cancelada sem acionar o workflow. Corrigir o YAML, publicar a correção e verificar novamente o formulário antes de executar. O deploy autorizado publicará Web e regras Firestore no projeto `amigo-secreto-oculto`, enviará a imagem e criará/atualizará Cloud Run, podendo gerar custos. Depois, validar os smoke checks e o fluxo real com dados fictícios.

**Verificação:** inspeção estática dos arquivos listados acima; `git status` mostrou a branch `main` sincronizada com `origin/main` em `7ab143a`. CI Verify #1 foi mostrado pelo usuário como concluído com sucesso. O formulário do GitHub foi aberto no Chrome e exibiu opções `false/true`; foi cancelado antes de disparar o workflow. Nenhum teste, comando Cloud ou deploy foi executado.

## 63. Correção da confirmação do workflow de staging — 2026-11-14

A interface do GitHub renderizou as opções sem aspas `[no, yes]` como valores booleanos `false/true`, enquanto a condição do job compara o input com a string `yes`. A lista foi ajustada para `options: ["no", "yes"]` e a descrição para “Select yes…”, de modo que a interface e a condição concordem. A autorização explícita de staging já foi concedida pelo usuário; ainda não houve publicação.

**Resultado:** após publicar a correção, o formulário mostrou `no/yes` e o usuário autorizou explicitamente a execução em staging. O workflow #1 foi iniciado na branch `main`, commit `775484f3f48747cbf4d483d9381ebbb1f85aeca3`. Autenticação WIF, build/push da imagem e deploy Cloud Run passaram; a revisão `amigo-secreto-api-staging-00001-f8h` passou a servir 100% do tráfego, com URL `https://amigo-secreto-api-staging-833149683923.southamerica-east1.run.app`. O build Web falhou antes da publicação no Hosting e das regras/smoke checks, com `/bin/sh: 2: flutter: not found`.

## 64. Corrigindo o shell do build Web de staging — 2026-11-14

O log da primeira tentativa mostrou que o workflow executava `/bin/sh -lc` dentro da imagem `flutter-toolchain`. O shell de login alterava o `PATH` definido pelo Dockerfile e não encontrava Flutter em `/opt/flutter/bin`. O comando foi alterado para `/bin/sh -c`, preservando o `PATH` da imagem. Naquele momento, a API já estava publicada em staging; Hosting e regras Firestore ainda não.

**Próxima ação à época:** revisar e publicar a correção no `main`, repetir o workflow e conferir build Web, Hosting, regras e smoke checks. Essa ação foi concluída na seção 65; resta validar manualmente login e fluxo online com dados fictícios. Produção não está autorizada.

**Verificação à época:** diagnóstico confirmado pelo log do GitHub Actions e correção registrada no commit `ad6a9dd`; o resultado do novo build e da publicação está na seção 65.

## 65. Deploy de staging concluído — 2026-11-14

Após a correção do shell em `ad6a9ddf1b783aff2536650f0a3324deb1275e63`, o workflow manual `Deploy staging (manual) #2` concluiu com sucesso em 3m39s: [execução #2](https://github.com/Alanpss/AmigoSecretoFlutter/actions/runs/43615524371). O build Flutter Web terminou, a imagem da API foi publicada no Artifact Registry e a revisão Cloud Run foi atualizada. A publicação Firebase liberou `firestore.rules` e o Hosting concluiu a versão no site `https://amigo-secreto-oculto.web.app`. O smoke test HTTP da API respondeu `{"status":"ok"}`; o job completo ficou verde.

**Estado:** API staging disponível em `https://amigo-secreto-api-staging-833149683923.southamerica-east1.run.app`; Web em `https://amigo-secreto-oculto.web.app`; regras Firestore publicadas. A Fase 8 continua parcial porque ainda precisa da validação manual do login Google real, persistência após recarga e do fluxo online com evento/dados fictícios. Não publicar em produção sem nova autorização explícita.

**Próxima ação:** orientar o usuário a recarregar o Hosting em Chrome, entrar com Google e repetir o sorteio do evento que estava testando. Depois, validar persistência, revelação individual e revogação de link com um evento fictício. Confirmar que a tela do organizador não mostra os pares; não enviar convites reais. Registrar o resultado dessas validações antes de marcar a Fase 8 aceita.

**Verificação executada:** resultado observado no GitHub Actions #2: workflow sucesso; build Web sucesso; implantação Cloud Run sucesso; `firestore.rules` compiladas e liberadas; Firebase Hosting release completo; smoke check API com status `ok`. Não foi feita validação manual do navegador após esse deploy nesta entrega.

## 66. Diagnóstico da rejeição do sorteio no staging — 2026-11-14

Por solicitação do usuário, abri o app no Chrome. O organizador está autenticado e a tela do evento mostra 29 participantes ativos; não acionei o sorteio novamente para evitar persistir um resultado sem autorização específica. A mensagem mostrada pela UI corresponde ao tratamento do cliente para HTTP 400. A inspeção local, sem registrar nomes ou telefones, identificou ao menos uma entrada de telefone com espaços/pontuação. O formulário sugere esse formato, mas a API exige E.164 sem separadores; antes da correção, o cliente encaminhava o texto como digitado. A validação de quantidade mínima não explica o erro observado.

**Correção implementada:** o `OnlineDrawClient` agora usa o parser de telefone compartilhado antes de montar a requisição. Formatos comuns com espaços, parênteses e hífens são enviados como E.164; números inválidos e incompletos são bloqueados localmente. A tela menciona telefone na orientação para dados rejeitados. Foi criada cobertura unitária para número brasileiro formatado, telefone ausente, entrada inválida e campo opcional vazio.

**Verificações de implementação:** teste novo isolado passou (4 testes); `flutter analyze` sem issues (57,8 s); `flutter test` com 96 testes passando; `dart format --output=none --set-exit-if-changed .` verificou 120 arquivos sem mudanças; `git diff --check` sem erros (apenas avisos LF/CRLF); `flutter build web --release` concluído em 84 s. A primeira tentativa de executar dois comandos `flutter test` simultaneamente causou `PathExistsException` em `build/native_assets/windows/native_assets.json`; repetição sequencial passou integralmente.

**Commit e publicação:** a correção foi commitada e enviada a `main` como `32e1be4 fix: normalize online draw recipient phones`. Com a autorização de staging já concedida, o workflow `Deploy staging (manual) #3` concluiu com sucesso em 4m06s: [execução #3](https://github.com/Alanpss/AmigoSecretoFlutter/actions/runs/43620085534). O job completo publicou a API Cloud Run, compilou a Web, publicou o Firebase Hosting e as regras Firestore e passou os smoke checks configurados. Verificações adicionais por `curl.exe` retornaram HTTP 200 para `https://amigo-secreto-oculto.web.app/` e HTTP 200 com `{"status":"ok"}` em `/health` da API. Uma tentativa de `Invoke-WebRequest` para o Hosting foi encerrada pelo host remoto; a repetição com `curl.exe` passou. Uma tentativa separada de baixar `main.dart.js` para inspecionar o texto compilado teve conexão resetada, então essa inspeção do artefato não foi concluída. O Chrome abriu o Hosting atualizado, mas a tela desta sessão mostrou a lista vazia; não foi feito login, criado evento ou iniciado sorteio.

**Próxima ação:** pedir ao usuário que recarregue o app (`Ctrl+F5`), entre com Google e tente novamente. O agente não deve confirmar o sorteio no evento real. Se passar, registrar os cenários manuais restantes com evento fictício (persistência, revelação individual, revogação e ausência de pares na tela do organizador). A Fase 8 segue parcial até as validações manuais; produção não está autorizada.

## 67. Proposta de melhoria da experiência online — 2026-11-16

O status de bloqueio descrito nesta seção refletia a situação antes da confirmação de staging do usuário; consulte a seção 69 para o estado atual.

O usuário pediu para manter os modos local e online, mas aproximar o online da tela local de participante mostrada na imagem: relações rápidas sem perder o formulário, destinatário próprio por padrão com responsável opcional, lista compacta e visão geral do evento. Também pediu uma página individual de resultado mais clara e informou que não consegue criar evento local “através do online”. A intenção exata desse último caminho deverá ser reproduzida/confirmada; a proposta não pressupõe conversão automática nem remoção do modo local.

A leitura dos fluxos existentes mostra que o cadastro local já oferece seleção/criação rápida de responsável e de grupo. No online, participantes são cartões altos com destinatário e telefone em campos separados; o workspace tem quatro abas, mas não há visão geral dentro do evento. A página de revelação atualmente exibe apenas um título, mensagem e ícone.

As mudanças foram registradas como **Fase 9 autorizada, mas bloqueada pelo aceite pendente da Fase 8**, em `docs/PLANO_IMPLEMENTACAO.md`: visão geral com contagens/pendências, lista compacta e operações em lote seguras, participante como destinatário padrão, escolha/criação opcional de contato responsável, relações rápidas com grupos e redesenho responsivo da revelação. O modo local permanece e eventos locais/online não serão misturados. Requisitos de comportamento serão atualizados junto da implementação.

**Verificação desta atualização:** comparação somente de documentação e leitura dos widgets atuais; não houve alteração de código, testes, deploy, login, criação de evento ou sorteio. `git diff --check` passou sem erros; Git exibiu apenas aviso de normalização LF/CRLF no Windows. O ponto de retomada continua sendo o teste manual da correção de telefone no staging; a Fase 9 está autorizada pelo usuário, mas não iniciada por depender do aceite da Fase 8.

## 68. Autorização da Fase 9 e impedimento de sequência — 2026-11-16

Este registro descreve a situação antes da resposta do usuário e foi superado pela seção 69: o usuário confirmou que o teste do sorteio em staging passou, liberando o início da Fase 9.

O usuário autorizou implementar as melhorias planejadas para a experiência online. A autorização está registrada na tabela e na seção 15 de `docs/PLANO_IMPLEMENTACAO.md`. Ainda não houve alteração de código.

A Fase 8 permanece parcial: após o deploy #3 da correção de telefone, falta o usuário recarregar o staging, entrar com a conta Google e confirmar o resultado da tentativa de sorteio. A sessão do Chrome observada pelo agente mostrava uma lista vazia, então não foi possível validar a conta/evento nem acionar um sorteio seguro. Pelo portão definido no `AGENTS.md`, a Fase 9 não pode começar até a Fase 8 ser aceita, salvo orientação explícita do usuário para dispensar essa sequência.

**Próxima ação naquela etapa:** o usuário deveria abrir `https://amigo-secreto-oculto.web.app/`, atualizar com `Ctrl+F5`, entrar com a mesma conta Google e repetir a validação pendente. Essa ação foi concluída, conforme a seção 69.

## 69. Implementação inicial da Fase 9 — 2026-11-16

Depois do registro anterior, o usuário confirmou que recarregou o staging, refez o teste do sorteio e ele passou. Isso encerra o bloqueio do hotfix de telefone da Fase 8. Em seguida, iniciou-se a Fase 9 autorizada.

**Implementado nesta etapa:**

- A lista online oferece ações separadas para criar evento online e local.
- O workspace agora inclui uma visão geral com estado, contagens, pendências e atalhos; nenhuma área do organizador mostra pares.
- Participantes aparecem em cartões expansíveis, com busca, filtro ativo/inativo, seleção e ações em lote de ativação e associação/remoção de grupo, com confirmação.
- O próprio participante e seu telefone são o destinatário padrão. Contato alternativo é opcional; seleção copia um contato local para o rascunho, enquanto o cadastro rápido online permanece somente naquele rascunho e não altera o cadastro compartilhado.
- É possível criar grupo a partir do detalhe do participante e incluí-lo nele sem perder os campos atuais. A lista de grupos mantém edição de membros e restrições.
- Rascunhos antigos continuam compatíveis; novos salvamentos mantêm os campos resolvidos legados para builds anteriores. A cópia online → local preserva telefone próprio e destinatário alternativo.
- A página individual de resultado agora distingue carregamento, sucesso, link inválido/revogado e falha temporária com nova tentativa.

**Verificação executada:** `dart format` nos oito arquivos Dart alterados concluiu sem alterações pendentes após a formatação; `flutter analyze` passou sem issues; `git diff --check` passou sem erros (somente avisos de normalização LF/CRLF do Git no Windows); o build final `flutter build web --release` concluiu com sucesso (111,2 s, com os avisos informativos de dry-run Wasm e tree-shaking). Nenhum teste automatizado foi executado nesta etapa. O roteiro manual está em `docs/TESTES.md`, seção “Validação manual — Fase 9”.

**Estado e limites:** Fase 9 está parcialmente implementada; ainda faltam o resultado final do build, validação visual/interativa no Chrome, testes automatizados da fase e revisão dos critérios em viewport móvel/desktop. Nenhum deploy, sorteio em dados do usuário ou envio WhatsApp foi feito nesta etapa.

**Próxima ação:** validar os cenários fictícios da seção “Validação manual — Fase 9” em `docs/TESTES.md` e executar os testes da fase. A publicação em staging exige autorização específica para esta versão.

## 70. Correção dos atalhos da visão geral e campos expandidos — 2026-11-16

O usuário relatou que os quatro atalhos da visão geral (“Dados do evento”, “Participantes”, “Grupos” e “Ver links”) não navegavam e que os campos de nome de participante e grupo ficavam altos/largos demais ou cortavam o rótulo ao expandir os cartões.

**Correções:** a visão geral agora recebe o `BuildContext` descendente do `DefaultTabController`, permitindo que os atalhos selecionem a aba correta. Os formulários expandidos ganharam espaço acima dos campos; os campos de nome foram limitados a uma linha, com largura máxima de 640 px e espaçamento interno mais compacto. O contador de caracteres do nome do participante foi ocultado para reduzir ruído visual.

**Verificação executada:** `dart format lib/features/online_draw/presentation/online_draw_page.dart` concluiu sem alterações pendentes; `flutter analyze` terminou sem issues; `flutter build web --release` concluiu com sucesso (78,2 s; avisos informativos de dry-run Wasm e tree-shaking); `git diff --check` passou. Nenhum teste automatizado foi executado nesta correção. A compilação foi local; não houve deploy.

**Estado e próxima ação:** a Fase 9 continua parcial até a conferência visual/interativa no Chrome. Usando evento e dados fictícios, clicar nos quatro atalhos a partir da visão geral e expandir cartões de participante e grupo, conferindo navegação, rótulos sem corte e campos proporcionais em desktop e celular. A publicação em staging requer autorização específica para esta versão.

## 71. Limite de altura dos campos expandidos — 2026-11-16

Após a correção anterior, o usuário enviou uma captura em que a área de edição do nome ainda aparecia como um bloco muito alto. A correção anterior limitava a largura, mas não a altura máxima do campo.

**Correção:** os campos de nome do participante e do grupo agora têm altura máxima de 88 px, além de largura máxima de 640 px, `maxLines: 1` e `expands: false`. Os demais campos do formulário não foram alterados.

**Verificação executada:** `dart format lib/features/online_draw/presentation/online_draw_page.dart` formatou o arquivo; `flutter analyze` passou sem issues; `flutter build web --release` concluiu com sucesso em 72,2 s (avisos informativos de dry-run Wasm e tree-shaking); `git diff --check` passou. Nenhum teste automatizado ou conferência visual no navegador foi executado. Nenhum deploy foi feito.

**Próxima ação:** reconstruir/atualizar o app local e conferir no Chrome os campos de nome de participante e grupo com dados fictícios. Se a área continuar alta, capturar o cartão inteiro para diagnosticar os outros campos e seus limites. A Fase 9 permanece parcial; deploy em staging requer autorização específica.

## 72. Contêiner Web local atualizado — 2026-11-17

Ao investigar o relato de que o campo permanecia gigante, foi confirmado que `docker compose up --build --detach` construiu a imagem Web nova, mas manteve o contêiner anterior (criado 22 horas antes) em execução. Portanto, a tela local ainda não estava servindo a imagem atual.

**Ação e verificação:** `docker compose up --detach --force-recreate --no-deps web` recriou somente o serviço Web; API e volumes dos Emulators foram preservados. O ID da imagem do contêiner passou a corresponder à imagem recém-construída, o Web ficou `healthy` e `curl.exe http://127.0.0.1:8081/` retornou HTTP 200. Nenhum teste automatizado ou conferência visual no Chrome foi feito; não houve deploy.

**Próxima ação:** atualizar `http://127.0.0.1:8081/` no Chrome com `Ctrl+F5` e conferir os campos com dados fictícios. O endereço de staging continua na versão anterior até uma publicação autorizada desta versão.

## 73. Estabilidade dos campos online e máscara telefônica — 2026-11-17

O usuário informou que os campos de nome e telefone continuavam difíceis de ler/editar e que alterar o nome congelava a tela. Também pediu máscara para telefone.

**Implementado:** o salvamento automático deixou de reconstruir o workspace inteiro por tecla; indicadores, visão geral e resumo do participante atualizam em subárvores separadas, preservando o campo ativo. Os campos de participante, destinatário alternativo e cadastro rápido aplicam máscara a números brasileiros (`(DD) 99999-9999` para celular e `(DD) 9999-9999` para fixo) e mantêm entrada internacional iniciada por `+`. Telefones reabertos de rascunhos e contatos são exibidos formatados. A cópia online → local agora normaliza esses valores para E.164 antes de validar/gravar, preservando o contrato do evento local. Nenhuma dependência foi adicionada.

**Verificação executada:** `dart format` nos quatro arquivos Dart alterados formatou sem mudanças; `dart format --output=none --set-exit-if-changed .` verificou 123 arquivos sem diferenças; `flutter analyze` passou sem issues; `docker compose build web` compilou o Flutter Web release com sucesso em 80,7 s (avisos informativos de dry-run Wasm e tree-shaking); `docker compose up --detach --force-recreate --no-deps web` recriou somente o contêiner Web, mantendo API e Emulator; `docker compose ps web` mostrou `healthy`; `curl.exe --fail --silent --show-error http://127.0.0.1:8081/ -o NUL` retornou sucesso/HTTP 200; `git diff --check` passou (o Git exibiu apenas avisos de normalização LF/CRLF). Nenhum teste automatizado foi executado. A inspeção visual no Chrome não ocorreu: o controle do navegador interrompeu a tentativa antes de navegar porque não conseguiu determinar com segurança a URL da aba externa ativa; nenhuma permissão foi concedida. Nenhum deploy foi feito.

**Estado e próxima ação:** Fase 9 permanece parcial. O container local já serve a versão atualizada em `http://127.0.0.1:8081/`; atualizar com `Ctrl+F5` e verificar, usando dados fictícios, edição repetida de nome sem travamento, máscaras de celular/fixo, telefone internacional com `+`, restauração do rascunho e cópia para evento local. A publicação em staging exige autorização específica.

## 74. Barra superior compacta e avisos de erro — 2026-11-17

O usuário relatou que o cabeçalho em cartão consumia espaço e que mensagens de erro, incluindo a falha ao refazer sorteio, eram grandes demais.

**Implementado:** nome do evento, estado da sessão e salvamento foram movidos para o título compacto da AppBar; voltar à lista e sair da conta ficam como ações explícitas na mesma barra. A cópia para evento local permanece no menu de ações. Os erros agora aparecem em uma linha, com detalhes completos em diálogo sob demanda e opção de dispensar. A mensagem de serviço indisponível não presume que o organizador esteja usando o terminal local: orienta separadamente Docker e staging.

**Diagnóstico e verificação:** no ambiente local, `docker compose ps` mostrou API, Emulator e Web saudáveis. `curl.exe http://127.0.0.1:8090/health` retornou `{"status":"ok"}`; a pré-verificação CORS para `POST` com origem `http://127.0.0.1:8081` retornou HTTP 204 e `access-control-allow-origin: *`. A falha do sorteio não foi reproduzida com uma requisição autenticada, portanto sua causa específica ainda não está confirmada. `dart format --output=none --set-exit-if-changed .` verificou 123 arquivos sem diferenças; `flutter analyze` passou sem issues; `docker compose build web` concluiu o build Flutter release em 78,2 s (avisos informativos de dry-run Wasm e tree-shaking). `docker compose up --detach --force-recreate --no-deps web` recriou somente o Web, preservando API e Emulator; o Web ficou `healthy` e respondeu HTTP 200. `git diff --check` passou com apenas avisos de normalização LF/CRLF. Nenhum teste automatizado, conferência visual no Chrome ou deploy foi feito.

**Estado e próxima ação:** Fase 9 segue parcial. Atualizar `http://127.0.0.1:8081/` com `Ctrl+F5` e conferir o cabeçalho compacto e o erro recolhido. Repetir o sorteio com dados fictícios; se persistir a falha, registrar se está no endereço local ou no staging e consultar os detalhes do aviso antes de diagnosticar a API.

## 75. Implementação parcial do relatório de auditoria online — 2026-12-02

O usuário informou que pretende usar sorteios online em produção e quer gerar um arquivo para enviar à conversa, para conferirmos destinatários alternativos, cobertura de participantes, duplicatas, regras e funcionamento dos links.

**Análise de escopo:** a Fase 9 ainda está em andamento e seu limite proíbe expor resultados ao organizador. A exportação de pares altera essa fronteira de privacidade e pertence à nova Fase 10. Depois que a proposta foi registrada, o usuário respondeu “pode implementar”; a autorização da Fase 10 foi registrada sem alterar o estado de aceite da Fase 9.

**Escopo autorizado:** seção 16 de `docs/PLANO_IMPLEMENTACAO.md`. Relatório JSON versionado com pares/contatos codificados por referências pseudônimas, revisão, grupos/restrições e estado individual dos links. O arquivo exclui nomes reais, telefones, URLs bearer, tokens e credenciais; ainda contém os pares do sorteio e é sensível. Falha de rede deve aparecer como “não verificado”, separada de link inválido/revogado.

**Implementado nesta etapa:**

- Novo endpoint `POST /v1/events/{eventId}/audit`: exige autenticação, confirma propriedade/revisão e retorna apenas IDs de participante/destinatário e estados de link ao proprietário. Tokens são enviados no corpo da requisição para conferir hashes ativos; não são gravados nem devolvidos pela API.
- Resultados novos guardam `receiverId`; para dados antigos sem esse campo, a reconciliação só acontece quando o nome identifica uma única pessoa no roster enviado.
- O rascunho local mantém um snapshot dos participantes/grupos no instante do sorteio. Ele não é acrescentado ao backup local.
- A ação autenticada **Exportar auditoria** valida pares, cobertura, destinatários, grupos, links e alcance da origem de hospedagem. Baixa JSON versão 1 com referências P/C/G, sem nomes, telefones, IDs internos, tokens, hashes ou URLs individuais. A origem pública é incluída como domínio. O diálogo alerta que o arquivo revela a estrutura dos pares e é sensível; quando há alterações posteriores, informa a revisão incluída antes da confirmação.
- A interface organiza as ações de exportação/refazer abaixo do resumo de links para evitar apertos em telas estreitas. Links associados a participante ausente/inativo, destinatário inexistente, duplicidade ou associação divergente não podem resultar em aprovação.
- ADR-008, arquitetura, requisitos, roteiro de validação, plano e README foram atualizados.

**Verificação executada:** `dart format` nos arquivos Dart alterados concluiu sem erros; `git diff --check` passou (Git apenas avisou que normalizará LF/CRLF no Windows). Na primeira tentativa do usuário, o build API falhou porque `OnlineDrawAccessException` não estava declarada no serviço. A classe foi adicionada e a API agora converte esse caso em HTTP 403. Em seguida, `docker compose up --build --detach --force-recreate` compilou a API (`dart compile exe`) e a Web (`flutter build web --release`, 71,2 s) com sucesso; `docker compose ps` mostrou API, Web e Emulators `healthy`; `curl.exe` confirmou `http://127.0.0.1:8090/health` com `{"status":"ok"}` e a Web em `http://127.0.0.1:8081/` respondeu HTTP 200. Nenhum teste automatizado, `flutter analyze` ou validação manual da exportação foi executado; não declarar esses critérios aprovados.

**Privacidade e limite da checagem:** a rota de auditoria expõe os pares apenas ao proprietário autenticado para gerar o arquivo explícito. O arquivo continua confidencial. O estado “link válido” significa que o token corresponde ao resultado atual no backend; o teste da hospedagem faz GET apenas à origem pública e não abre nem revela o resultado por cada link. Ainda falta validar o fluxo completo no Emulator/staging fictício e confirmar no navegador.

**Estado e próxima ação:** Fase 10 permanece parcial até validação automatizada e roteiro manual da seção “Validação manual — Fase 10” em `docs/TESTES.md`. O ambiente local atualizado está ativo em `http://127.0.0.1:8081`; validar ali com evento fictício. A pendência de aceite da Fase 9 continua aberta e não foi alterada. Não houve deploy, acesso a sorteio de produção, envio de WhatsApp, commit ou push.

## 76. Contraste explícito nos campos de participantes — 2026-12-02

O usuário informou que a tela de participantes ainda aparece quebrada no Chrome. A captura local mostrou o conteúdo dos campos de nome e telefone em cinza claro, com rótulos quase invisíveis, embora o tema Flutter defina cores escuras para a decoração do campo.

**Correção implementada:** nos quatro campos do cartão de participante (nome, telefone próprio e contato alternativo), o texto, cursor, rótulos, dicas e preenchimento agora declaram cores derivadas explicitamente do tema atual. Isso evita depender apenas dos estilos herdados para legibilidade em tema claro/escuro.

**Verificação executada:** `dart format lib/features/online_draw/presentation/online_draw_page.dart` terminou sem alterações; `git diff --check` passou sem erros (avisos de normalização LF/CRLF). `flutter analyze` terminou com código 1 por dois avisos informativos preexistentes em `lib/features/online_draw/domain/online_draw_audit_report.dart` (linhas 120 e 265, regra `use_null_aware_elements`); não apontou issue no widget alterado. `docker compose build web` compilou a Web em 82,5 s; somente o contêiner Web foi recriado com `docker compose up --detach --force-recreate --no-deps web`, ficou `healthy` e `curl.exe` retornou HTTP 200. Nenhum teste automatizado foi executado.

**Limite da validação manual:** o Chrome aberto em `http://127.0.0.1:8081/` confirmou visualmente o cinza antes da alteração. A automação não conseguiu focar os campos e digitou somente na barra de endereço; o endereço foi restaurado sem alterar participantes. Após o recarregamento, a lista de eventos apareceu vazia, então não foi possível confirmar o novo estilo nem a edição no cartão. Nenhum evento foi criado ou sorteado e nenhum dado de participante foi alterado.

**Estado e próxima ação:** a correção local está compilada e disponível no Docker, mas a legibilidade e a edição ainda precisam de validação visual/interativa com um evento fictício aberto. Investigar separadamente por que a lista local apareceu vazia após recarregar. A Fase 9 e a Fase 10 permanecem parciais; não houve deploy, commit ou push.

## 77. Rolagem dos campos no cartão de participante — 2026-12-02

Após o usuário abrir um evento fictício no Chrome, a expansão do cartão ainda lançava `TypeError: true: type 'bool' is not a subtype of type 'double?'`. O Flutter restaurava a posição de rolagem interna do `TextField` a partir do `PageStorage`, que também armazena o booleano de expansão do cartão.

**Correção implementada:** os quatro campos de texto de cada participante agora usam `ScrollController` próprio com `keepScrollOffset: false`. Os controladores são descartados junto com `_ParticipantInput`, impedindo que esses campos tentem ler do `PageStorage` o estado booleano da expansão. O cartão continua mantendo sua chave de expansão.

**Verificação executada:** `dart format lib/features/online_draw/presentation/online_draw_page.dart` não precisou alterar o arquivo; `git diff --check -- lib/features/online_draw/presentation/online_draw_page.dart` passou, com apenas o aviso de normalização LF/CRLF. `flutter analyze` terminou com código 1 por dois avisos informativos preexistentes em `online_draw_audit_report.dart:120` e `:265` (`use_null_aware_elements`), sem issue no widget alterado. O build Web release pelo Docker concluiu em 89,2 s; o contêiner `web` ficou `healthy` e a página em `http://127.0.0.1:8081/` respondeu HTTP 200. No Chrome com evento fictício, digitar um nome de teste atualizou o título/resumo do cartão, e o erro específico de `bool`/`double` não reapareceu na expansão após a correção. Nenhum sorteio ou envio de WhatsApp foi realizado.

**Limites da validação:** a captura do Chrome apresenta uma camada cinza sobre a área de edição, sem permitir avaliar a altura real nem o contraste que o usuário vê; a própria captura não é prova de que o campo esteja cinza na interface. Também foram observadas exceções Flutter genéricas/minificadas durante foco/animação, sem mensagem que permitisse determinar sua origem. A automação não confirmou que o valor fictício usado no teste ficou limpo no rascunho; revisar o primeiro participante do evento fictício antes de continuar a validação. Nenhum dado de outros participantes foi editado intencionalmente.

**Estado e próxima ação:** o problema de restauração `bool`/`double` foi corrigido e a edição do nome foi observada no Chrome, mas a apresentação visual dos campos e as exceções genéricas ainda precisam de confirmação na janela normal do usuário. Fase 9 e Fase 10 permanecem parciais. `flutter analyze` mantém os dois avisos acima; nenhum teste automatizado foi executado. Não houve deploy, commit ou push.

## 78. Pedido de publicação em produção — 2026-12-02

O usuário autorizou o commit e solicitou publicar em produção para testar a aplicação Web.

**Verificação do destino:** o repositório não contém `.firebaserc` nem workflow de produção; o único fluxo de deploy é `.github/workflows/deploy-staging.yml`, que publica no ambiente `staging`. A documentação identifica `amigo-secreto-oculto` como staging. `firebase projects:list --json` não pôde autenticar porque o Firebase CLI desta sessão não está conectado. Portanto, não foi possível identificar/configurar um destino completo de produção (Firebase Hosting, Cloud Run e Firestore) nem confirmar credenciais para publicação.

**Estado:** a publicação em produção está autorizada, mas não foi executada; não substituir o ambiente de staging por produção. A Fase 9 e a Fase 10 continuam parciais, com as pendências de validação já descritas acima. O próximo passo é obter/confirmar o projeto Firebase e GCP de produção, configurar seu serviço Cloud Run e workflow/variáveis de deploy, e então publicar após a configuração estar pronta. Nenhum dado real foi acessado.

## 79. Cobertura automatizada das Fases 9 e 10 — 2026-12-02

Para concluir as validações pendentes, foram adicionados testes ao relatório de auditoria e à página de revelação.

**Correção encontrada pelos testes:** o botão “Tentar novamente” da revelação passava uma expressão que devolvia `Future` ao `setState`. O callback agora atualiza o estado de forma síncrona; o teste reproduz o primeiro erro temporário e confirma sucesso na tentativa seguinte.

**Validação executada:** `dart format --output=none --set-exit-if-changed .` verificou 127 arquivos sem mudanças; `flutter analyze` passou sem issues; `flutter test` passou com 104 testes. Os 8 testes direcionados do relatório e da página de revelação também passaram. No servidor, com `FIRESTORE_EMULATOR_HOST=127.0.0.1:8080` e `GOOGLE_CLOUD_PROJECT=demo-amigosecreto`, `dart analyze` e `dart test` passaram; os testes de integração do Emulator deixaram de ser pulados e cobriram regras anônimas, 200 resultados, leitura de auditoria, propriedade e revogação. `docker compose build api web` compilou a API e concluiu `flutter build web --release` em 135,6 s; apenas avisos informativos de Wasm dry-run/tree-shaking foram exibidos.

**Estado naquela etapa:** o navegador local chegou ao login simulado do Firebase Auth Emulator. O login fictício e a validação manual parcial foram concluídos depois; ver seção 80. Nenhum dado real foi acessado.

**Estado e próxima ação:** as regressões automatizadas conhecidas estão corrigidas e cobertas, mas Fases 9 e 10 ainda não podem ser aceitas. O login fictício foi concluído e a validação manual parcial está registrada na seção 80; completar os critérios restantes antes de alterar o estado. A publicação em produção segue separada: este repositório não tem workflow nem alvo de produção configurados.

## 80. Validação manual parcial das Fases 9 e 10 — 2026-12-02

O usuário concluiu o login fictício no navegador interno. A sessão usou o Web/API locais e Auth/Firestore Emulators; não acessou produção nem enviou mensagens.

**Fase 9 — evidência observada:**

- Evento fictício com quatro participantes ativos e um grupo de família restrito com duas pessoas. A tela de grupo mostrou exatamente esses dois membros e a restrição ativa.
- O sorteio foi concluído e a tela do organizador mostrou quatro links e a indicação de que os pares permaneciam ocultos. O cartão exibiu apenas participante e destinatário, sem o resultado sorteado.
- Um token inventado abriu a página “Este link não está disponível”, sem exibir resultado.
- O campo de telefone mostrou a máscara brasileira `(11) 90000-0000` para o valor de teste de 11 dígitos.
- O botão **Preparar WhatsApp** não abriu uma nova aba no navegador interno. Nenhuma mensagem foi enviada; não foi possível confirmar se houve tentativa de abrir um aplicativo externo.

**Pendência da Fase 9:** durante a entrada automatizada do contato fictício, o resumo do destinatário ficou concatenado mesmo após o campo apresentar outro valor. Como a ferramenta de entrada pode não ter reproduzido digitação normal do Flutter Web, não foi possível atribuir a causa à aplicação; esse cartão não conta como aprovado. Continuam pendentes o teste com teclado normal, atalhos da visão geral, filtros e ações em lote, cópia online → local, revelação válida/reaberta, erro transitório e retentativa, escala móvel/desktop e os detalhes de contraste/foco/zoom. Nenhuma alteração foi feita no evento local.

**Fase 10 — exportação manual:** o primeiro JSON baixado foi verificado localmente sem imprimir nem compartilhar o conteúdo. O relatório informou estado `pass`, quatro participantes ativos, quatro resultados/links, quatro participantes e destinatários únicos, zero autoatribuições, zero violações do grupo restrito, quatro links válidos e nenhum link inválido. A configuração foi identificada como capturada no sorteio, sem mudança posterior. A verificação estrutural não encontrou campos sensíveis nem nomes/telefones fictícios conhecidos; o arquivo continha apenas referências pseudônimas e a origem local do Emulator.

Depois de revogar um único link fictício, uma segunda exportação informou estado `fail`, três links válidos, um inválido e nenhuma falha classificada como “não verificado”; o relatório não aprovou o caso parcial. Esses arquivos de teste permanecem na pasta Downloads e não foram adicionados ao repositório. A tela de confirmação avisou que a exportação contém os pares pseudonimizados e é sensível.

**Pendência da Fase 10:** falta a execução manual com destinatários alternativos compartilhados, participantes inativos e nomes duplicados; conferir alteração após sorteio e revisão capturada; simular falha temporária da API/Firestore; e completar a reconciliação manual dos links. Os testes automatizados anteriores cobriram autorização/posse, erro temporário e lote de 200 participantes, mas não substituem esses casos manuais ainda previstos no roteiro.

**Estado e retomada:** as duas fases permanecem parciais. O evento fictício continua no Emulator, com quatro participantes e um link revogado. Retomar em `http://127.0.0.1:8081/`, sem reutilizar qualquer dado de produção. Nesta validação não houve publicação, commit, push nem exclusão dos arquivos locais de auditoria.

## 81. Publicação atualizada em staging — 2026-12-02

Após o usuário executar manualmente o workflow de staging, a [execução #4](https://github.com/Alanpss/AmigoSecretoFlutter/actions/runs/46933271042) na branch `main` e no commit `17cb863` ficou como **Skipped** em 3 segundos. O formulário oferece `confirm_staging=no` por padrão, enquanto o job exige `yes`; nenhuma etapa de deploy foi iniciada nessa execução.

O usuário havia iniciado a publicação desta revisão para staging. O agente abriu o mesmo workflow no Chrome, selecionou `main` e `confirm_staging=yes` e iniciou a [execução #5](https://github.com/Alanpss/AmigoSecretoFlutter/actions/runs/46933767266). O GitHub marcou o job como **Success** em 4m16s para `17cb863`: validação da configuração, autenticação federada, build e publicação da imagem da API, deploy no Cloud Run, build Flutter Web, publicação do Hosting e regras Firestore e smoke test. O log do smoke test retornou `{"status":"ok"}` para `/health`; a raiz do Hosting também passou na verificação HTTP do workflow. No Console do Firebase, a versão ativa do Hosting mudou de 14/11/2026 às 14h19 para **02/12/2026 às 14h37**. No Console do Cloud Run, `amigo-secreto-api-staging` estava disponível com última atualização em **02/12/2026 às 14h34**.

**Limites e retomada:** `git diff --check` passou após o registro documental (apenas avisos de normalização LF/CRLF no Windows). Não houve execução local de testes nesta etapa nem validação manual de login, sorteio, revelação ou auditoria no staging atualizado. As Fases 9 e 10 permanecem parciais conforme a seção 80; validar seus cenários restantes com dados fictícios. A publicação em produção continua autorizada, porém sem destino e workflow configurados; esta execução afetou apenas `amigo-secreto-oculto`. Nenhum evento real ou resultado foi acessado, e nenhuma mensagem foi enviada.

## 82. Seleção de destinatário entre participantes online — 2026-12-02

O usuário informou que **Escolher contato** não mostrava participantes do próprio evento online e que preencher o nome de um destinatário alternativo não trazia seu telefone. A leitura do código confirmou que o seletor consultava somente o cadastro local compartilhado, enquanto os participantes online pertencem ao rascunho do evento. Os campos de telefone também ocupavam toda a largura do cartão, diferentemente dos nomes, e faltava espaço entre os botões de escolha e o rótulo do destinatário.

**Correção:** o seletor agora oferece os demais participantes do evento online, contatos já usados nesse rascunho e pessoas do cadastro local, indicando a origem e o telefone ou encaminhamento manual. A escolha de outro participante grava `alternateRecipientParticipantId` no rascunho; nome e telefone do destinatário acompanham as edições do participante vinculado e ficam somente para leitura enquanto o vínculo existir. Remover a pessoa de origem preserva os valores copiados, desfaz o vínculo e pede revisão. Os campos de telefone próprio/alternativo agora têm a mesma largura máxima dos campos de nome, com ajuda fora do campo e espaço antes do rótulo alternativo. Nenhum dado de evento real foi editado.

**Verificação executada:** `dart format --output=none --set-exit-if-changed .` verificou 129 arquivos sem mudanças; `flutter analyze` passou sem issues; `flutter test` passou com 106 testes, incluindo os dois novos testes de widget do seletor; `git diff --check` passou, com apenas avisos de normalização LF/CRLF no Windows. `docker compose build web` concluiu `flutter build web --release` em 136,3 s, com avisos informativos do Wasm dry-run e de tree-shaking. `docker compose up --detach --force-recreate --no-deps web` recriou somente o contêiner Web local. No Chrome, com Auth/Firestore Emulators e dois participantes fictícios num rascunho novo, o seletor mostrou o outro participante e seu telefone; após escolhê-lo, o resumo e os campos exibiram o contato correto. Alterar o telefone da pessoa vinculada atualizou o outro resumo imediatamente; após recarregar a página e reabrir o rascunho, o vínculo e o telefone atualizado permaneceram. Visualmente, os campos de telefone ficaram alinhados aos nomes e o rótulo do destinatário ficou legível abaixo dos botões. Não houve sorteio, envio de mensagem ou acesso ao evento real do usuário.

**Estado e próxima ação:** o evento existente no staging não é modificado automaticamente: será necessário escolher o participante correto na versão atualizada e, se já houve sorteio, revisar e refazê-lo para que novos links usem o destinatário atualizado. A publicação em staging desta correção está registrada na seção 83. As Fases 9 e 10 seguem parciais; retomar os demais critérios manuais listados em `docs/TESTES.md`, especialmente viewport móvel, operações em lote, revelação válida e cenários de auditoria pendentes.

## 83. Publicação da correção de destinatário em staging — 2026-12-02

O commit `b880eb1` foi enviado à branch `main`. Com a autorização anterior do usuário para staging, o workflow manual [Deploy staging #6](https://github.com/Alanpss/AmigoSecretoFlutter/actions/runs/46938937649) foi iniciado com `confirm_staging=yes`. A API do GitHub confirmou `completed/success` para o commit `b880eb1f3480e23c50fd5cf76ee9d966e92d5909`; os passos de build e publicação da imagem da API, build Flutter Web, publicação do Hosting e regras Firestore e smoke test também ficaram como `success`. `curl.exe -sS -L -o NUL -w "HTTP=%{http_code} URL=%{url_effective} SIZE=%{size_download}" https://amigo-secreto-oculto.web.app/` retornou HTTP 200, URL final da raiz do Hosting e 1607 bytes. Uma tentativa anterior com `Invoke-WebRequest` falhou na conexão de transporte neste terminal; a segunda checagem com `curl.exe` passou. Nenhum evento real foi aberto ou alterado, e nenhum link individual foi acessado.

**Estado e próxima ação:** a correção está publicada em staging, mas ainda falta a conferência manual no evento existente pelo organizador: selecionar o destinatário entre os participantes e verificar o telefone. Um nome digitado anteriormente como texto não cria o novo vínculo automaticamente. Se o evento já foi sorteado, revisar e refazer o sorteio para que os links novos usem o destinatário corrigido. Não houve publicação em produção. As Fases 9 e 10 permanecem parciais pelos critérios manuais já registrados.
