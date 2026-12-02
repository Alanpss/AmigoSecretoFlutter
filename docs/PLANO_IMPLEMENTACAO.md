# Plano de implementação

Este documento é a fonte de verdade para a **sequência de implementação**, o escopo de cada fase e os critérios para avançar. Regras de comportamento estão em `docs/REQUISITOS.md`; decisões técnicas, em `docs/ARQUITETURA.md` e nos ADRs.

## 1. Regras do processo

- A fase atual e o ponto de retomada ficam em `docs/PROGRESSO.md`.
- **Nenhuma fase começa sem autorização explícita do usuário.** Uma fase concluída não autoriza a seguinte.
- Trabalhar apenas no escopo da fase autorizada. Se uma necessidade pertencer a outra fase, registrar o impedimento e pedir autorização.
- Cada fase termina com um **portão de aceite**: critérios observáveis demonstrados, testes executados e documentação atualizada.
- Se algum critério não for atendido, a fase é declarada **parcial**; não é permitido declarar conclusão falsa.
- Não há estimativa de prazo neste plano. O esforço é relativo e será recalibrado com os resultados reais.
- O MVP é a soma das Fases 1 a 5. Publicação, deploy e envio de mensagens reais exigem autorização separada.

## 2. Visão geral

| Fase | Objetivo | Entrega principal | Depende de | Situação |
| --- | --- | --- | --- | --- |
| 0 | Planejar sem implementar | Documentação, decisões e ambiente mapeado | — | Concluída em 2026-11-03 |
| 1 | Preparar ambiente e fundação | Flutter instalado, projeto Web executável, banco e navegação básicos | Fase 0 + confirmação da plataforma | Concluída em 2026-11-03 |
| 2 | Cadastro e organização | Eventos, pessoas, participantes, responsáveis e grupos funcionando | Fase 1 | Aceita em 2026-11-03 |
| 3 | Sorteio e integridade | Sorteio válido, persistido, retomável, bloqueável e invalidável | Fase 2 aceita; autorização do usuário em 2026-11-03 | Aceita em 2026-11-03 |
| 4 | WhatsApp e acompanhamento | Mensagens, links, fila e estados de envio | Fase 3 aceita; autorização do usuário em 2026-11-03 | Liberada para transição; link aberto com dado fictício, mas emojis apareceram como caractere de substituição após redirecionamento |
| 5 | Acabamento e recuperação | Backup, acessibilidade, responsividade, regressão e build final | Fase 4; transição autorizada pelo usuário em 2026-11-03 | Aceita pelo usuário em 2026-11-05; automação não validou Edge/leitor de tela/zoom |
| 6 | Sorteio online com links individuais | Eventos online, serviço Dart/Cloud Run, Firestore, login Google, links individuais e envio manual pelo WhatsApp | Fase 5 aceita pelo usuário; autorização em 2026-11-05 | Aceita pelo usuário em 2026-11-12 |
| 7 | Cópia e gestão de eventos online | Conversão local ↔ online e vários eventos online independentes, persistidos e reabríveis | Fase 6 aceita; autorização “pode iniciar a próxima fase” em 2026-11-12; ampliação pedida em 2026-11-12 | Aceita pelo usuário em 2026-11-12 |
| 8 | Ambiente Docker e automação de publicação | Compose local para Web/API/Emulators e pipeline preparado para Firebase Hosting e Cloud Run | Fase 7 aceita e commitada; autorização do usuário em 2026-11-12 | Aceita pelo usuário em 2026-11-16 após confirmar que o sorteio corrigido funcionou no staging |
| 9 | Experiência online alinhada ao fluxo local | Visão geral do evento online, cadastro compacto com relações rápidas, destinatário próprio por padrão e página de resultado mais clara | Fase 8 validada no staging; autorização explícita do usuário em 2026-11-16 | Em implementação; verificação visual e testes pendentes |
| 10 | Auditoria do sorteio online | Relatório JSON pseudonimizado com conferência autenticada dos pares, configuração, grupos e links | Autorização explícita do usuário em 2026-12-02 | Autorizada; implementação parcial, validação pendente; não publicar sem autorização |

## 3. Fase 0 — Planejamento (concluída)

**Objetivo:** definir escopo, regras, arquitetura, ambiente, fases e critérios antes de instalar qualquer ferramenta.

**Entregas:**

- `README.md` e `AGENTS.md`;
- `docs/CONTEXTO.md`, `docs/REQUISITOS.md`, `docs/ARQUITETURA.md`;
- `docs/PLANO_IMPLEMENTACAO.md`, `docs/PROGRESSO.md`, `docs/AMBIENTE.md`, `docs/TESTES.md`;
- ADRs em `docs/decisions/`.

**Checklist:**

- [x] Inventariar sistema, disco, Git, navegadores, VS Code e ausência de Flutter/Dart/Java/Android.
- [x] Consultar documentação oficial do Flutter, das dependências e do WhatsApp.
- [x] Definir escopo, regras, arquitetura, persistência, sorteio, envio e privacidade.
- [x] Definir fases, critérios de aceite, riscos e portões.
- [x] Registrar o ponto de retomada e as decisões pendentes.
- [x] Verificar que nenhuma ferramenta foi instalada e nenhum código foi criado.

**Arquivos:** somente Markdown em `README.md`, `AGENTS.md` e `docs/`.

**Critérios de aceite observáveis:**

- [x] Todos os documentos obrigatórios existem e têm finalidade explícita.
- [x] Os links relativos entre documentos resolvem.
- [x] As decisões técnicas têm ADR ou justificativa na arquitetura.
- [x] As fases têm escopo, checklist, arquivos, critérios, testes, riscos e portão.
- [x] `docs/PROGRESSO.md` registra o estado real e o próximo passo.
- [x] Nenhum dado pessoal real, segredo ou backup foi incluído.
- [x] Nenhuma instalação, build ou publicação foi executada.

**Verificação:** revisão manual, conferência de links relativos e `git status --short`. Não há testes de aplicativo nesta fase.

**Riscos:** documentação excessiva ou desatualizada; mitigação é manter `docs/PROGRESSO.md` como fonte de verdade e atualizar os documentos afetados em cada fase.

**Fora do escopo:** instalar Flutter, criar projeto, escrever código de aplicativo, publicar ou enviar mensagens.

**Portão:** documentação revisada e decisão de plataforma confirmada pelo usuário. A confirmação da plataforma é necessária para iniciar a Fase 1.

---

## 4. Fase 1 — Ambiente e fundação

**Objetivo:** deixar o ambiente reprodutível e o esqueleto do aplicativo executando na Web, sem funcionalidades de negócio.

**Dependências:** Fase 0 concluída; usuário confirmou Flutter Web como plataforma inicial; autorização explícita para instalar ferramentas.

### 4.1 Escopo incluído

1. Instalar o Flutter SDK no escopo do usuário, conforme `docs/AMBIENTE.md`.
2. Verificar versão, integridade, PATH, navegadores e `flutter doctor`.
3. Criar o projeto Flutter Web preservando a documentação existente.
4. Configurar dependências, lint, formatação e localização pt-BR.
5. Implementar o shell do aplicativo: tema Material 3, rotas iniciais, layout responsivo e estados de erro.
6. Abrir o banco Sembast antes da interface, com `schemaVersion = 1` e tela de falha segura.
7. Criar a base de testes e o primeiro teste de fumaça.

### 4.2 Fora do escopo

- CRUD de eventos, pessoas, participantes ou grupos;
- sorteio, mensagens, WhatsApp, backup;
- Android, iOS, backend, autenticação ou publicação.

### 4.3 Checklist

- [x] Confirmar por escrito a plataforma inicial Web (autorização da Fase 1 com escopo Web).
- [x] Baixar o Flutter 3.47.9 stable do endereço oficial e conferir o SHA-256.
- [x] Extrair em `%USERPROFILE%\development\flutter` (sem espaços e sem exigir administrador).
- [x] Adicionar `...\flutter\bin` ao `PATH` do usuário e validar em terminal com o caminho atualizado.
- [x] Executar `flutter --version`, `flutter doctor -v`, `flutter devices` e `flutter config --enable-web`.
- [x] Registrar versões, avisos e ações manuais em `docs/AMBIENTE.md`.
- [x] Gerar o projeto em pasta temporária e incorporar somente os arquivos necessários, sem sobrescrever `README.md`, `AGENTS.md` ou `docs/`.
- [x] Adicionar as dependências da Fase 1 e garantir que `pubspec.lock` seja gerado e versionável.
- [x] Configurar `analysis_options.yaml`, formatação e regras de lint.
- [x] Configurar `MaterialApp.router`, tema, localização pt-BR e `go_router`.
- [x] Implementar shell responsivo com `NavigationBar`/`NavigationRail` e rota inicial vazia.
- [x] Implementar abertura do banco, store `meta` e tela de erro com opção de tentar novamente (a importação de backup fica na Fase 5).
- [x] Criar teste de fumaça do app e teste de abertura/transação do banco em memória.
- [x] Executar `flutter pub get`, formatação, `flutter analyze`, `flutter test` e `flutter build web --release`.
- [x] Atualizar `docs/PROGRESSO.md` com comandos e resultados reais.

### 4.4 Arquivos e módulos previstos

```text
pubspec.yaml
analysis_options.yaml
.gitignore
web/
lib/main.dart
lib/app/app.dart
lib/app/router.dart
lib/app/theme.dart
lib/app/bootstrap.dart
lib/core/database/app_database.dart
lib/core/database/database_factory.dart
lib/core/database/database_factory_io.dart
lib/core/database/database_factory_web.dart
lib/core/database/migrations.dart
lib/core/errors/app_error.dart
lib/shared/layout/app_shell.dart
lib/shared/widgets/empty_state.dart
test/app/app_smoke_test.dart
test/core/database/app_database_test.dart
```

### 4.5 Critérios de aceite observáveis

- [x] `flutter --version` informa Flutter 3.47.9 e Dart 3.13.7.
- [x] `flutter doctor -v` foi executado; ausências opcionais (Android/Visual Studio) estão registradas como não bloqueantes.
- [x] O app executa na Web sem erro no console. A execução foi validada em `http://127.0.0.1:8080` com `-d web-server` e no Chrome em `--web-port 8081` (a porta 8080 estava ocupada pelo servidor web).
- [x] A tela inicial carrega em pt-BR, com tema Material 3 e layout adaptável (verificado em 1280×900 e 390×844).
- [x] Recarregar a página mantém a mesma origem e o banco abre novamente.
- [x] Uma falha simulada de banco mostra tela de erro compreensível, sem apagar dados (testes de widget).
- [x] `flutter analyze` não reporta erros; formatação verificada.
- [x] `flutter test` passa, incluindo o teste de banco (6 testes).
- [x] `flutter build web --release` conclui.
- [x] Nenhuma funcionalidade de negócio foi implementada.

### 4.6 Testes e comandos

```powershell
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter build web --release
flutter run -d chrome --web-port 8080
```

**Testes obrigatórios (executados):**

- abertura do banco em memória e leitura/gravação no store `meta`;
- transação que falha não deixa registro parcial;
- widget de fumaça com `ProviderScope` e rota inicial;
- widget de layout compacto com `NavigationBar`;
- tela de falha do banco e ação de nova tentativa;
- verificação manual de recarga da página e persistência da origem.

### 4.7 Riscos e limitações

| Risco | Mitigação |
| --- | --- |
| Instalação exigir administrador | Usar pasta do usuário e `PATH` de usuário; não usar `Program Files`. |
| PATH não atualizar no terminal atual | Abrir terminal novo e validar `Get-Command flutter`. |
| `flutter create` sobrescrever documentação | Gerar em pasta temporária e copiar seletivamente. |
| IndexedDB vinculado à porta | Usar sempre a porta 8080 durante o desenvolvimento. |
| Avisos de Android/Visual Studio | Registrar como opcionais; não instalar sem necessidade. |
| Antivírus/Developer Mode atrasarem builds | Documentar a ação manual; não desativar segurança global. |

### 4.8 Portão de saída

A Fase 1 foi aceita em 2026-11-03: o app vazio executa na Web, o banco abre e persiste, os comandos acima passam e `docs/PROGRESSO.md` registra versões, resultados e limitações. A Fase 2 foi autorizada pelo usuário em 2026-11-03 e está em andamento.

---

## 5. Fase 2 — Eventos, pessoas, participantes, responsáveis e grupos

**Objetivo:** permitir organizar completamente um evento em rascunho, sem sorteio.

**Dependências:** Fase 1 aceita.

### 5.1 Escopo incluído

1. CRUD de eventos com nome, data opcional, país padrão e modelo de mensagem inicial.
2. Lista de eventos com busca, situação e quantidade de participantes ativos.
3. Cadastro reutilizável de pessoas e participação por evento.
4. Formulário único de participante: nome, apelido, telefone, responsável, grupos e situação ativa.
5. Criação inline de família/casal/outro grupo sem perder os dados do formulário.
6. Seleção de responsável que participa ou não do evento, com resolução direta do telefone.
7. Grupos com nome único, tipo, membros e restrição ativa/inativa.
8. Busca, filtro, edição e remoção de participantes; remoção não apaga a pessoa.
9. Avisos de nome/telefone duplicado sem bloqueio; bloqueio de participação duplicada.
10. Incremento de `pairingRevision` em qualquer mudança que afete o pareamento.
11. Estados vazios, confirmações de exclusão e mensagens de erro claras.

### 5.2 Fora do escopo

- executar sorteio ou validar viabilidade;
- criar entregas, mensagens ou links;
- backup;
- bloqueio pós-sorteio (depende da Fase 3).

### 5.3 Checklist

- [x] Implementar modelos e repositórios de `Event`, `Person`, `Participant` e `Group`.
- [x] Implementar validação de nome, apelido, telefone e unicidade de grupo.
- [x] Implementar busca de pessoa existente e prevenção de participação duplicada.
- [x] Implementar formulário de participante com criação inline de grupo.
- [x] Implementar resolução direta de responsável, sem cadeia.
- [x] Implementar lista de eventos e visão geral do evento.
- [x] Implementar lista de participantes com busca e filtro ativo/inativo.
- [x] Implementar tela de grupos com edição de membros e restrição.
- [x] Implementar avisos de duplicidade e confirmações de remoção.
- [x] Implementar revisão básica de pendências (sem sorteio).
- [x] Cobrir repositórios, validações e formulários com testes; critérios visuais pendentes foram verificados manualmente.
- [x] Atualizar `docs/PROGRESSO.md`.

**Estado em 2026-11-03:** implementação e testes da fase concluídos; persistência, busca/filtro, duplicidade, responsável externo e layout foram verificados manualmente em navegador com dados fictícios. A Fase 2 foi aceita antes do início da Fase 3.

### 5.4 Arquivos e módulos previstos

```text
lib/features/events/domain/event.dart
lib/features/events/data/event_repository.dart
lib/features/events/presentation/event_list_page.dart
lib/features/events/presentation/event_form_page.dart
lib/features/events/presentation/event_overview_page.dart
lib/features/participants/domain/person.dart
lib/features/participants/domain/participant.dart
lib/features/participants/domain/guardian_resolver.dart
lib/features/participants/data/person_repository.dart
lib/features/participants/data/participant_repository.dart
lib/features/participants/presentation/participant_list_page.dart
lib/features/participants/presentation/participant_form_page.dart
lib/features/groups/domain/group.dart
lib/features/groups/data/group_repository.dart
lib/features/groups/presentation/group_list_page.dart
lib/features/groups/presentation/group_form_page.dart
lib/shared/widgets/confirm_dialog.dart
lib/shared/widgets/duplicate_warning.dart
test/features/...
```

### 5.5 Critérios de aceite observáveis

- [x] Criar, editar, listar e excluir evento com confirmação.
- [x] Evento aparece como “Rascunho” e mantém dados após recarregar.
- [x] Cadastrar participante com todos os campos na mesma tela.
- [x] Criar grupo inline e salvar sem perder nome, apelido ou telefone digitados.
- [x] Reutilizar pessoa existente sem duplicar participação no mesmo evento.
- [x] Cadastrar responsável externo e responsável que também participa.
- [x] Telefone do responsável é resolvido diretamente; não há cadeia.
- [x] Criar família, casal e outro grupo; editar nome, tipo, membros e restrição.
- [x] Nome de grupo duplicado é bloqueado com mensagem clara.
- [x] Pessoa em vários grupos é aceita; a restrição é a união dos grupos ativos.
- [x] Nome/telefone repetido gera aviso e permite salvar.
- [x] Remover participante não apaga a pessoa reutilizável e o remove dos grupos.
- [x] Busca por nome, apelido ou telefone e filtro ativo/inativo funcionam.
- [x] Alterações em participantes, pessoas ou grupos incrementam a revisão de pareamento.
- [x] Layout funciona em 360×800 e em desktop.

### 5.6 Testes e comandos

```powershell
flutter analyze
flutter test
flutter test test/features/participants
flutter test test/features/groups
flutter build web --release
```

**Testes obrigatórios:**

- repositório: `(eventId, personId)` único; remoção em cascata de grupo; pessoa referenciada não é apagada;
- validação: nome/apelido/telefone; nome de grupo único sem diferenciar maiúsculas;
- formulário: criação inline de grupo preserva os campos;
- responsável: próprio, externo, participante, sem telefone e sem cadeia;
- duplicidade: nome e telefone geram aviso, não bloqueio;
- widget: busca, filtro, confirmação de exclusão e estado vazio;
- persistência: recarregar a página mantém os dados (verificação manual na Web).

**Resultado:** critérios aprovados em 2026-11-03. A tentativa de automatizar a busca/filtro com um teste isolado de widget ficou travada em `pumpAndSettle`; a mesma busca por apelido e o filtro de inativos foram conferidos manualmente no navegador. A limitação do harness está registrada em `docs/PROGRESSO.md`.

### 5.7 Riscos e limitações

| Risco | Mitigação |
| --- | --- |
| Formulário grande perder dados ao abrir grupo inline | Estado controlado e teste específico de preservação. |
| Ambiguidade entre pessoa e participante | UI sempre identifica pessoa e evento; modelo separado desde o início. |
| Telefone compartilhado parecer erro | Aviso explícito de que é permitido. |
| Grupo restrito usado como “proibição entre pares” | Deixar claro que grupos agrupam pessoas; pares específicos ficam fora do MVP. |
| Pessoa reutilizável apagada por engano | Bloquear exclusão quando houver vínculo; oferecer remover vínculos primeiro. |

### 5.8 Portão de saída

A Fase 2 foi aceita em 2026-11-03, após implementação, testes automatizados e verificações manuais. A Fase 3 foi autorizada pelo usuário em 2026-11-03; as Fases 4 e 5 continuam exigindo autorização própria.

---

## 6. Fase 3 — Sorteio, validação e persistência

**Objetivo:** realizar um sorteio correto, uniforme entre soluções válidas, persistido de forma atômica e protegido contra alterações silenciosas.

**Dependências:** Fase 2 aceita.

### 6.1 Escopo incluído

1. Verificação completa de viabilidade por matching máximo.
2. Diagnóstico legível para configurações impossíveis.
3. Amostragem uniforme entre correspondências perfeitas válidas.
4. Revisão final antes do sorteio.
5. Confirmação explícita e gravação transacional de sorteio, atribuições e entregas.
6. Revisão de pareamento (`pairingRevision`) e proteção contra conflito.
7. Tela de resultado com cartões ocultos e revelação individual.
8. Retomada do mesmo resultado ao reabrir.
9. Bloqueio de edição de pessoas, participantes, responsáveis e grupos após sorteio ativo.
10. Invalidação explícita com impacto e preservação do histórico.
11. Criação de entregas com snapshots de dono, destinatário, telefone e mensagem usando o modelo padrão do evento (sem abrir WhatsApp).

### 6.2 Fora do escopo

- editor de modelo de mensagem, fila e links do WhatsApp (Fase 4);
- backup (Fase 5);
- pares proibidos específicos e histórico de eventos anteriores.

### 6.3 Checklist

- [x] Implementar grafo bipartido e matching máximo (Hopcroft–Karp).
- [x] Implementar diagnóstico de impossibilidade e sugestões sem salvar alterações.
- [x] Implementar amostragem uniforme por caminhos alternados.
- [x] Implementar RNG injetável e testes determinísticos.
- [x] Implementar tela de revisão com pendências e botão “Sortear” condicionado à viabilidade.
- [x] Implementar confirmação explícita antes de gravar.
- [x] Implementar transação idempotente com verificação de revisão.
- [x] Implementar snapshots de entrega sem integração com WhatsApp.
- [x] Implementar resultado oculto por padrão e revelação individual.
- [x] Implementar bloqueios nos repositórios de edição para sorteios ativos.
- [x] Implementar invalidação no repositório e confirmação com impacto na interface.
- [x] Cobrir matching, diagnósticos, uniformidade, limite de 200, persistência, conflito, invalidação e histórico.
- [x] Atualizar `docs/PROGRESSO.md`.

**Estado em 2026-11-03:** implementação principal concluída. O fluxo foi conferido manualmente em navegador: confirmação, revelação individual, recarga com resultado oculto, bloqueio de edição com atalho para invalidação, confirmação/impacto da invalidação e viewport 360×800. Foram acrescentados testes isolados de widget para resultado oculto/revelação, nomes semânticos, alvo de toque, viewport 360×800 com texto ampliado e diagnóstico nominal de participante sem opção. O aceite final continua pendente da revisão manual de teclado, foco, leitor de tela e contraste.

### 6.4 Arquivos e módulos previstos

```text
lib/features/draw/domain/draw_engine.dart
lib/features/draw/domain/matching.dart
lib/features/draw/domain/draw_models.dart
lib/features/draw/domain/draw_diagnostics.dart
lib/features/draw/data/draw_repository.dart
lib/features/draw/presentation/review_page.dart
lib/features/draw/presentation/draw_page.dart
lib/features/draw/presentation/result_page.dart
lib/features/draw/presentation/invalidate_draw_dialog.dart
lib/features/delivery/domain/recipient_resolver.dart
lib/features/delivery/domain/message_template.dart
test/features/draw/...
test/features/delivery/message_template_test.dart
```

### 6.5 Critérios de aceite observáveis

- [x] Com 0 ou 1 ativo, o sorteio é bloqueado com explicação.
- [x] Todos no mesmo grupo restrito: impossível, sem relaxar regras.
- [x] Grupo restrito maior que a metade dos ativos: impossível, com sugestão.
- [x] Participante sem opção válida é identificado (teste do domínio e nome apresentado na tela).
- [x] Configuração válida gera exatamente uma saída e uma entrada por ativo.
- [x] Ninguém tira a si mesmo; nenhum par restrito aparece.
- [x] Múltiplos grupos e sobreposições são respeitados.
- [x] Vários ciclos são aceitos (teste determinístico encontra e aceita saída com mais de um ciclo).
- [x] Distribuição uniforme entre soluções válidas é demonstrada por teste estatístico com tolerância.
- [x] O sorteio é salvo antes de qualquer ação de envio.
- [x] Falha de revisão não deixa registros parciais (teste de transação).
- [x] Reabrir o app mostra o mesmo sorteio persistido; recarga manual voltou a mostrar todos os cartões ocultos.
- [x] Resultados ficam ocultos até revelação individual (confirmado manualmente).
- [x] Após o sorteio, editar pessoa/participante/responsável/grupo é bloqueado; formulário mostra atalho para invalidar.
- [x] Invalidação pede confirmação, mostra impacto e preserva o histórico (manual e teste de repositório).
- [x] Novo sorteio após invalidação cria novos registros.

### 6.6 Testes e comandos

```powershell
flutter analyze
flutter test test/features/draw
flutter test test/features/delivery/message_template_test.dart
flutter test
flutter build web --release
```

**Testes obrigatórios:**

- 0 e 1 ativo;
- todos no mesmo grupo restrito;
- grupo restrito com mais da metade dos ativos;
- múltiplos grupos sobrepostos e restrição desativada;
- participante isolado;
- 200 ativos com desempenho aceitável;
- uniformidade com RNG determinístico e tolerância estatística;
- todas as invariantes de saída;
- transação idempotente, conflito de revisão e falha sem estado parcial;
- retomada após recarregar;
- bloqueio de edição e invalidação com histórico.

### 6.7 Riscos e limitações

| Risco | Mitigação |
| --- | --- |
| Algoritmo incorreto ou enviesado | Matching exato + testes exaustivos para n pequeno + teste estatístico. |
| Teste estatístico instável | Semente fixa, amostra ampla e tolerância documentada; não usar teste frágil em CI. |
| Sorteio salvo pela metade | Candidato fora da transação e gravação atômica idempotente. |
| Edição concorrente em duas abas | Revisão de pareamento detecta conflito; documentar uso em uma aba. |
| Invalidação apagar histórico | Nunca excluir draw/assignments/deliveries; apenas marcar como invalidado. |
| Usuário não entender bloqueio | Mensagem explica o motivo e oferece “Invalidar sorteio”. |

### 6.8 Portão de saída

A Fase 3 foi aceita em 2026-11-03, após testes automatizados e verificação manual de acessibilidade confirmada pelo usuário. A Fase 4 foi iniciada em seguida. Em 2026-11-03, o usuário pediu a implementação da próxima fase, autorizando a transição para a Fase 5; a revisão manual do click-to-chat da Fase 4 segue registrada como não demonstrada.

---

## 7. Fase 4 — WhatsApp e acompanhamento de entregas

**Objetivo:** transformar o resultado salvo em mensagens individuais, abrir a conversa correta e acompanhar o que o organizador confirma.

**Dependências:** Fase 3 aceita; decisão de usar link universal `wa.me` confirmada (já registrada no ADR-004).

### 7.1 Escopo incluído

1. Editor de modelo de mensagem por evento com as variáveis permitidas.
2. Validação de variáveis, chaves e limite de tamanho; prévia com dados fictícios.
3. Resolução de destinatário: próprio participante ou responsável direto.
4. Normalização de telefone e geração de link `wa.me` codificado.
5. Fila de entregas com dono, destinatário, número e mensagem.
6. Estados `Pendente`, `Conversa aberta` e `Envio confirmado pelo organizador`.
7. Ações: abrir WhatsApp, copiar mensagem, reabrir, marcar como enviado e filtrar pendentes.
8. Tratamento de falha ao abrir, pop-up bloqueado e entrega sem contato.
9. Confirmação manual com método `whatsapp` ou `manual`.
10. Mensagens separadas para várias pessoas com o mesmo responsável.
11. Atualização apenas de mensagens pendentes quando o modelo mudar.

### 7.2 Fora do escopo

- envio automático, API oficial, automação do WhatsApp Web ou confirmação de entrega/leitura;
- notificações, lembretes ou fila em background;
- backup (Fase 5).

### 7.3 Checklist

- [x] Implementar `MessageTemplate` com parser restrito e erros tipados.
- [x] Implementar prévia com dados fictícios.
- [x] Reutilizar a normalização para E.164 existente em `participants/domain/phone_number.dart`.
- [x] Reutilizar o resolvedor de destinatário direto, sem cadeia, existente em `participants/domain/guardian_resolver.dart`.
- [x] Implementar `WhatsAppLink` com `Uri.encodeComponent`.
- [x] Implementar `WhatsAppLauncher` injetável.
- [x] Implementar fila, cartões, filtro e estados.
- [x] Implementar copiar, reabrir, marcar como enviado e confirmação manual.
- [x] Implementar tratamento de falha e entrega sem contato.
- [x] Implementar atualização de mensagens pendentes após editar o modelo.
- [x] Cobrir link, telefone, modelo, destinatário e estados com testes automatizados.
- [x] Atualizar `docs/PROGRESSO.md`.

### 7.4 Arquivos e módulos previstos

```text
lib/core/phone/phone_number.dart
lib/features/delivery/domain/message_template.dart
lib/features/delivery/domain/recipient_resolver.dart
lib/features/delivery/domain/whatsapp_link.dart
lib/features/delivery/domain/delivery_status.dart
lib/features/delivery/data/delivery_repository.dart
lib/features/delivery/presentation/delivery_queue_page.dart
lib/features/delivery/presentation/delivery_card.dart
lib/features/delivery/presentation/message_template_page.dart
lib/features/delivery/presentation/whatsapp_launcher.dart
test/core/phone/...
test/features/delivery/...
```

### 7.5 Critérios de aceite observáveis

- [ ] O link abre a conversa do destinatário correto com a mensagem pronta.
- [ ] Em verificação manual, o link abre o destinatário correto com a mensagem pronta (sem enviar).
- [x] Números são normalizados; `+` é removido do link.
- [x] Acentos, emojis, quebras de linha e caracteres especiais são codificados corretamente.
- [x] Abrir a conversa muda para “Conversa aberta”, nunca para “Envio confirmado” (launcher fake).
- [x] “Marcar como enviado” pede confirmação e registra o método.
- [x] “Copiar mensagem” não altera o estado.
- [x] “Reabrir” preserva uma confirmação existente.
- [x] Filtro de pendentes mostra apenas pendentes.
- [x] Várias pessoas com o mesmo responsável geram entregas e mensagens separadas.
- [x] Entrega sem contato é identificada e pode ser confirmada como manual.
- [x] O app não exibe estados “entregue” ou “lido”.
- [x] Variável desconhecida ou chave não fechada gera erro de validação.
- [x] Mensagens abertas/confirmadas mantêm o conteúdo; pendentes podem ser atualizadas com ação explícita.
- [x] Falha ao abrir mantém a entrega pendente e oferece copiar.

### 7.6 Testes e comandos

```powershell
flutter analyze
flutter test test/core/phone
flutter test test/features/delivery
flutter test
flutter build web --release
```

**Testes obrigatórios:**

- telefones `(11) 90000-0001`, `+55 11 90000-0001`, `+1 202 555 0100` e inválidos;
- link com acentos, emojis e quebras de linha;
- modelo com cada variável, variável desconhecida, chave aberta e limite de 2.000;
- nomes contendo chaves não são reprocessados;
- destinatário próprio, responsável externo, responsável participante, sem telefone e sem cadeia;
- telefone compartilhado com mensagens separadas;
- transições de estado e falha do launcher;
- confirmação manual e reabertura;
- atualização apenas de pendentes.

### 7.7 Riscos e limitações

| Risco | Mitigação |
| --- | --- |
| WhatsApp Web não conectado | Avisar e oferecer copiar a mensagem. |
| Pop-up bloqueado | Usar navegação direta e oferecer cópia. |
| Número válido sem WhatsApp | Não prometer entrega; confirmar manualmente. |
| Codificação incorreta | Testar `Uri.encodeComponent` com acentos, emojis e quebras. |
| Responsável compartilhado causar confusão | Um cartão por participante, com dono e destinatário explícitos. |
| Interpretar abertura como envio | Estado separado e texto inequívoco. |

### 7.8 Portão de saída

A Fase 4 é aceita quando a fila permite abrir, copiar, confirmar e retomar entregas, com estados honestos e testes passando. A abertura externa no navegador não foi verificada manualmente; o usuário autorizou a transição para a Fase 5 em 2026-11-03, e essa limitação permanece registrada.

---

## 8. Fase 5 — Acabamento, backup e validação final

**Objetivo:** tornar o MVP recuperável, acessível, responsivo e pronto para uso real, sem publicar sem autorização.

**Dependências:** Fase 4 aceita; decisão de hospedagem definida antes de qualquer publicação.

**Autorização:** iniciada em 2026-11-03 após o usuário pedir a implementação da próxima fase. A revisão visual de click-to-chat da Fase 4 continua pendente e não será declarada como concluída.

### 8.1 Escopo incluído

1. Exportação e importação de backup JSON versionado, com validação e substituição atômica.
2. Avisos de sensibilidade e recomendação de backup após o sorteio.
3. Revisão de responsividade em celular e desktop.
4. Acessibilidade: foco, rótulos, contraste, escala de texto e navegação por teclado.
5. Estados vazios, mensagens de erro e confirmações em todo o fluxo.
6. Revisão de desempenho com 200 participantes.
7. Regressão completa e correção de defeitos.
8. Build Web release, manifesto PWA e instruções de publicação (sem publicar).
9. Documentação final e registro de limitações conhecidas.

### 8.2 Fora do escopo

- deploy, compra de domínio, publicação em loja ou envio real de mensagens sem autorização;
- Android/iOS;
- criptografia de backup, login ou sincronização.

### 8.3 Checklist

- [x] Implementar serialização versionada de todos os stores.
- [x] Implementar exportação com nome de arquivo sem dados pessoais.
- [x] Implementar importação com limite de tamanho, validação de schema/referências e prévia.
- [x] Implementar substituição atômica e reabertura dos providers.
- [x] Implementar avisos de backup sensível após o sorteio e durante a importação.
- [x] Revisar layout em 360×800, tablet (768×1024) e desktop (1280×900) no Chrome integrado.
- [ ] Revisar foco, semântica, contraste, toque e escala de texto; ordem de teclado e pares principais de contraste verificados, leitor de tela, toque físico e zoom manual em 200% pendentes.
- [x] Revisar estados vazios e textos em pt-BR nos fluxos de backup exercitados.
- [x] Executar regressão unitária/widget completa (87 testes; inclui sorteio com 200 participantes); integração Web tentada, mas runner pendente por limitação do ambiente.
- [x] Configurar manifesto/ícones PWA e gerar build release.
- [x] Atualizar README, PROGRESSO, AMBIENTE, TESTES e limitações.
- [x] Preparar instruções de publicação sem executá-las em `docs/DEPLOY.md`.

### 8.4 Arquivos e módulos previstos

```text
lib/features/backup/data/backup_service.dart
lib/features/backup/data/backup_schema.dart
lib/features/backup/presentation/backup_page.dart
lib/features/settings/...
lib/shared/layout/...
lib/shared/widgets/...
web/manifest.json
web/icons/
docs/...
```

### 8.5 Critérios de aceite observáveis

- [x] Exportar gera JSON com versão, metadados e todos os dados.
- [x] Importar backup válido mostra prévia e substitui os dados após confirmação.
- [x] Backup inválido é rejeitado sem alterar a base atual.
- [x] Após importar, sorteio ativo e entregas são restaurados.
- [x] O app avisa que o arquivo contém telefones e resultados.
- [x] Fluxo de backup funciona em 360×800 e desktop no Chrome integrado; tablet também inspecionado.
- [ ] Navegação por teclado e leitor de tela funcionam nos controles principais; ordem de foco observada, leitor de tela real pendente.
- [ ] Texto em 200% não corta ações essenciais; teste de widget passou, zoom manual do navegador pendente.
- [ ] Estados vazios orientam a próxima ação.
- [ ] Ações destrutivas pedem confirmação.
- [x] Medir sorteio de 200 participantes em execução de release e revisar fluidez da interface; uma execução no Chrome integrado mostrou a tela em aproximadamente 1,06 s após navegação.
- [x] `flutter build web --release` conclui e a página abre localmente; fluxos de backup e sorteio foram inspecionados no build release.
- [x] Documentação e limitações estão atualizadas.
- [x] Nenhuma publicação foi feita sem autorização.

### 8.6 Testes e comandos

```powershell
flutter analyze
flutter test
flutter build web --release
flutter run -d chrome --web-port 8080 --release
```

**Testes obrigatórios:**

- round-trip exportar/importar;
- backup com versão futura, campo ausente, referência quebrada e JSON inválido;
- importação atômica com falha simulada;
- restauração de sorteio ativo e entregas;
- widget responsivo e semântica;
- regressão de todas as fases;
- verificação manual em Chrome e Edge;
- verificação manual de teclado, leitor de tela e escala de texto.

**Estado em 2026-11-04:** implementação do backup, recuperação pela tela de falha, recomendação após sorteio, validações automatizadas e build estão concluídos. Chrome integrado validou exportação/importação, layouts e sorteio de 200 participantes. A Fase 5 continua parcial até a revisão com leitor de tela, zoom manual em 200% e fluxo de arquivo no Edge. A exibição de emojis no redirecionamento WhatsApp também segue em investigação; nenhum envio foi feito.

### 8.7 Riscos e limitações

| Risco | Mitigação |
| --- | --- |
| Backup sobrescrever dados bons | Prévia + confirmação + transação atômica + sugerir exportar antes. |
| Backup sensível compartilhado | Aviso explícito e nenhum envio automático. |
| IndexedDB limpo | Documentar e recomendar backup; não prometer persistência eterna. |
| Acessibilidade tratada no fim | Checklist por fase e revisão final com testes manuais. |
| Publicação acidental | Nenhum comando de deploy sem autorização explícita. |
| Regressão em fluxo longo | Integração ponta a ponta com dados fictícios e launcher falso. |

### 8.8 Portão de saída

A Fase 5 e o MVP são aceitos quando todos os critérios acima forem demonstrados, a documentação estiver atualizada e o usuário aprovar o resultado. **Publicação e uso com dados reais continuam exigindo autorização separada.**

---

## 9. Fase 6 — Sorteio online com links individuais

**Autorização:** usuário autorizou em 2026-11-05. O aceite da Fase 5 foi confirmado pelo usuário; a automação não conseguiu validar Edge, Narrator ou zoom manual e essa limitação permanece documentada.

**Objetivo:** permitir criar eventos online distintos dos locais, calcular e guardar o sorteio no servidor e distribuir resultados por links individuais. A tela do organizador recebe nomes, destinatários e links, sem receber os pares sorteados.

**Arquitetura escolhida:** Firebase Authentication com Google para o organizador; Firestore acessado exclusivamente pelo serviço Dart no Cloud Run; Firebase Hosting para o Flutter Web. O serviço reutiliza o motor Dart puro compartilhado em pacote. Regras de acesso do cliente negam leitura dos dados privados; o serviço verifica identidade e autorização do organizador. Nenhuma conta, projeto cloud ou deploy será realizado sem autorização específica.

**Comportamento:**

- eventos existentes continuam locais; o organizador escolhe local ou online ao criar evento;
- apenas o serviço online gera, valida e persiste os pares; a API do organizador nunca devolve os resultados;
- cada participante recebe um token aleatório de alta entropia; o link retorna apenas o resultado correspondente;
- links podem ser reabertos e revogados; mensagens de prévia não contêm o resultado;
- a área do organizador mostra participante, destinatário e link; WhatsApp abre com somente o link e exige envio manual;
- grupos online são configurados no próprio evento, com tipo, seleção de membros e restrição ativa/inativa; as regras ativas são aplicadas pelo motor compartilhado, sem importar automaticamente os grupos locais;
- refazer um sorteio exige confirmação, avança a revisão no servidor e invalida os links/resultados antigos antes de apresentar os novos;
- somente o organizador entra para administrar o evento; cada participante abre seu link individual sem login;
- backup local não exporta os resultados dos eventos online;
- link é bearer: qualquer pessoa que o obtenha pode abrir aquele resultado, inclusive o organizador, conforme escolha do usuário.

**Critérios de aceite:**

- motor de sorteio compartilhado entre Flutter e serviço sem divergência de regras;
- API exige login/posse do evento nas rotas do organizador e não retorna assignments;
- cada token revela somente um resultado; token inválido/revogado falha sem dados;
- transações preservam revisão, unicidade, restrições e estado ativo em concorrência/retry;
- testes incluem 200 participantes, evento impossível, violação de grupo, tokens, autorização e ausência de resultados na resposta do organizador;
- fluxo completo usa Firebase Emulator/serviço local e dados fictícios; nenhum envio WhatsApp é feito;
- documentação de privacidade, configuração e custos é atualizada; `flutter analyze`, format, testes e build passam.

**Implementação e aceite da Fase 6:**

- [x] Extrair o motor de sorteio para `packages/draw_engine` Dart puro, mantendo os imports do app por exports.
- [x] Criar `OnlineDrawService` testável que gera tokens, persiste hashes, retorna somente links e revoga tokens.
- [x] Cobrir revelação individual, invalidação de token, 200 participantes no motor e regressão do app.
- [x] Criar API HTTP, autenticação Firebase e persistência Firestore testável pelo Emulator.
- [x] Integrar tela online com grupos configuráveis, restrições ativas/inativas, login do organizador e links individuais.
- [x] Permitir refazer sorteio com confirmação, revisão nova e invalidação dos links antigos.
- [x] Validar regras, gravação de 200 resultados, concorrência, token inválido, restrições impossíveis e fluxo manual no Chrome.

Em 2026-11-12, o usuário confirmou as validações manuais restantes e aceitou a Fase 6. Nenhum projeto Firebase real foi criado e nenhum deploy foi executado; publicação exige autorização separada. A conversão entre modos está registrada no ADR-007 e não faz parte desta fase.

---

## 10. Fase 7 — Cópia de eventos entre modos

**Autorização:** o usuário autorizou iniciar a próxima fase após aceitar a Fase 6, em 2026-11-12. Escopo baseado na decisão aceita no ADR-007.

**Objetivo:** criar cópias independentes entre modos e permitir gerenciar vários eventos online no mesmo navegador. Cada evento tem seu rascunho, revisão e links; origem e outros eventos permanecem inalterados e nenhum par já sorteado é transferido.

### 10.1 Escopo incluído

1. Local → online: escolher evento local, apresentar prévia, confirmar preparação da cópia e exigir confirmação explícita de privacidade antes do primeiro envio de dados pessoais ao serviço.
2. Criar novo evento online gera ID e rascunho separados; não reutiliza nem sobrescreve outro evento e seus links.
3. Manter uma lista de eventos online locais, permitindo reabrir, editar, refazer sorteio, revogar links e copiar cada evento individualmente.
3a. Permitir sair da sessão Google e excluir evento online com confirmação; para evento sorteado, apagar resultados no servidor e rascunho local somente após confirmação de sucesso da API.
4. Persistir rascunho/links separados por ID de evento no mesmo navegador; migrar o registro legado `current` sem perder links. Dados seguem vinculados à origem do navegador e não são recuperados do Firestore em outro dispositivo.
5. Online → local: copiar o rascunho online selecionado deste navegador para um novo evento local, sem consultar/importar resultados do servidor e sem revogar links da origem.
6. Preservar participantes ativos/inativos, telefone disponível, destinatário direto, grupos, tipo e estado da restrição.
7. Criar identidades locais novas para a cópia; não mesclar cadastros existentes automaticamente. Repetições exatas de destinatário dentro da própria cópia podem compartilhar identidade dentro da cópia.
8. Manter toda cópia como rascunho sem sorteio. O organizador inicia um novo sorteio explicitamente no destino.
9. Validar antes de gravar; cada conversão local é transacional. Informar API indisponível, autenticação, falta de acesso, conflito, dados rejeitados e falha do servidor com mensagens acionáveis, sem expor pares, telefones completos ou tokens.

### 10.2 Fora do escopo

- Migrar, importar ou revelar pares de qualquer sorteio existente.
- Converter em lote eventos do Firestore ou recuperar o rascunho online em outro navegador/dispositivo.
- Revogar links da origem automaticamente.
- Mesclar pessoas da cópia com a agenda local existente.
- Publicar Hosting/Cloud Run, criar/configurar projeto Firebase real, domínio ou custos de infraestrutura.
- Sincronização entre dispositivos ou operação multiusuário.
- Recuperar cadastro/link bearer após limpar dados do navegador, trocar de perfil ou origem; Firestore não guarda a lista de participantes para esse fim.

### 10.3 Critérios de aceite observáveis

- [x] A conversão aparece como ação clara nos fluxos local e online.
- [x] É possível criar mais de um evento online, cada qual com ID, dados, revisão e links próprios.
- [x] A lista local de eventos online continua disponível após recarregar o mesmo perfil/origem e permite reabrir qualquer evento sem trocar seus links.
- [x] O registro antigo `current` migra para o novo armazenamento por ID sem perda de participantes ou links.
- [x] Um sorteio/refação/revogação em um evento não altera os demais.
- [x] Evento criado em nova sessão não sobrescreve rascunho nem links já existentes.
- [x] Prévia mostra evento, número/situação dos participantes, contatos/destinatários e grupos/restrições antes de confirmar.
- [x] Local → online exige confirmação clara de que os dados serão enviados ao serviço para criar um novo sorteio.
- [x] Cancelar a confirmação não altera origem nem destino.
- [x] Conversão cria um evento/cópia independente e preserva a origem byte a byte em seus dados de domínio.
- [x] Participantes ativos/inativos, contatos diretos e grupos (tipo/membros/restrição) mantêm a configuração.
- [x] A conversão não transfere sorteio, entregas, resultados, links bearer ou tokens.
- [x] Online → local funciona somente a partir do rascunho disponível neste navegador e explica quando ele não existe.
- [x] Cadastros duplicados na base local não são mesclados sem escolha; a cópia recebe novas identidades.
- [x] Testes automatizados e validação manual cobrem cópias nos dois sentidos, configuração preservada, evento sorteado de origem, cópia sem pares, falha/cancelamento, duplicidade, telefone ausente, rascunho inexistente e eventos online múltiplos.
- [x] `dart format`, `flutter analyze`, `flutter test`, `dart analyze` e `dart test` foram executados para os módulos aplicáveis; build Web release concluiu.
- [x] API desligada exibe mensagem específica informando endereço/porta e que o serviço Dart precisa estar ativo; respostas HTTP 400/401/403/409/500 exibem orientação correspondente.
- [x] Sair encerra a sessão Google na UI; excluir rascunho online remove somente aquele evento, e excluir evento sorteado invalida todos os links e resultados no servidor antes de limpar o rascunho local.

### 10.4 Verificação e portão

Automatizar a transformação e persistência de múltiplos rascunhos com bancos temporários e dados fictícios. Revisar no Chrome criação e retomada de dois eventos online, conversões nos dois sentidos, prévias/confirmar/cancelar, erro com API desligada e preservação isolada de origens/links. A API só é chamada após confirmação; não publicar nem abrir WhatsApp real.

**Riscos:** dados de contato serão enviados ao serviço na direção local → online; mostrar prévia antes da confirmação e não iniciar requisição antes dela. O rascunho online é local ao navegador; informar essa limitação antes de conversão.

**Portão de saída:** aceito pelo usuário em 2026-11-12 após confirmação de que todas as validações manuais pendentes no Chrome passaram. Testes automatizados, análise, formatação e build Web registrados em `docs/PROGRESSO.md`. Nenhum deploy ou serviço Firebase real foi usado. A Fase 8 continua planejada e só poderá iniciar mediante autorização explícita.

---

## 11. Fase 8 — Ambiente Docker e automação de publicação

**Situação:** autorizada pelo usuário em 2026-11-12 após o commit da Fase 7 (`b5b9b68`). Compose, imagens, CI e workflow manual de staging foram preparados. Validação conteinerizada local e CI foram executados; deploy autorizado de staging concluiu em 2026-11-14. Ainda faltam validações manuais no Chrome do fluxo visual local e do login/fluxo online no domínio de staging.

**Objetivo:** tornar o ambiente reproduzível com Docker para desenvolvimento/teste e preparar a compilação e publicação dos artefatos Flutter Web e API Dart nos serviços gerenciados Firebase Hosting e Cloud Run.

**Princípio:** Docker Compose executará os contêineres locais da aplicação, API e Firebase Emulators. Firebase Hosting, Authentication e Firestore são serviços gerenciados, não um serviço Firebase de produção dentro de um contêiner local. Em produção, o pipeline envia o artefato Web ao Hosting e a imagem da API ao Cloud Run. O Firebase Emulator Suite pode rodar em contêiner para desenvolvimento/CI.

### 11.1 Escopo planejado

1. Adicionar `compose.yaml` para API Dart, Flutter Web e Auth/Firestore Emulators, com configuração de ambiente demonstrativa, health checks, dependências e persistência/cache de emulador quando apropriado.
2. Criar fluxo de build repetível para `build/web` e para a imagem do serviço Dart; aproveitar e revisar `server/Dockerfile` existente.
3. Criar `.env.example` com valores fictícios e validar que `.env`, credenciais e chaves privadas não entram no Git ou nas imagens.
4. Preparar deploy de Hosting e regras Firestore com Firebase CLI/configuração versionada, incluindo fallback de SPA e aliases de projeto para evitar publicar no projeto errado.
5. Preparar deploy da imagem Dart no Cloud Run, com `PORT`, identidade de serviço e acesso mínimo ao Firestore; não embutir credenciais de serviço.
6. Adicionar pipeline de CI para format, análise, testes, build Web e imagem da API. Preparar publicação de preview/staging com aprovação ou acionamento manual antes de qualquer produção.
7. Documentar pré-requisitos de configuração inicial no Firebase/Google Cloud: projeto, plano/billing quando necessário, habilitação de APIs, Firestore, provedor Google do Authentication, IAM, domínio e segredos/identidades do pipeline.
8. Fornecer verificação de saúde e roteiro de teste pós-deploy com links fictícios e procedimento de reversão da versão.
9. Melhorar a experiência visual do organizador online com navegação por áreas independentes (evento, participantes, grupos e revisão/links), estado do rascunho visível e hierarquia visual consistente com o fluxo local.
10. Preparar o login Google real para Firebase: padrão de build sem emuladores/configuração demo, configuração cliente validada antes de inicializar Auth e erros de OAuth com orientação acionável.

### 11.2 Fora do escopo sem autorização separada

- Criar projeto Firebase/Google Cloud real ou habilitar billing.
- Aplicar Terraform/IaC em conta real, criar recursos, conceder permissões ou cadastrar domínio.
- Fazer deploy real, abrir acesso público, enviar mensagens ou usar dados de participantes reais.
- Comitar tokens, chaves de serviço ou credenciais pessoais; o pipeline deverá usar identidades gerenciadas/federação ou segredos protegidos.

### 11.3 Critérios de aceite planejados

- [x] Em máquina com Docker, `docker compose up --build` inicia Web, API e Auth/Firestore Emulators usando somente configurações fictícias; os serviços locais ficaram saudáveis e responderam nos endpoints definidos.
- [x] O fluxo autenticado foi validado pelo usuário no staging ao confirmar um sorteio; API, regras e testes Firestore Emulator passaram no CI/local.
- [x] Build Web e imagem da API foram construídos; a API escuta `PORT` e passou o health check no contêiner.
- [x] O build Flutter usa configuração Firebase não secreta injetada por ambiente no momento de build; nenhum segredo ou dado pessoal é embutido em `build/web`.
- [x] O build genérico não aponta para o projeto demo nem liga emuladores por padrão; a configuração Firebase ausente ou inválida bloqueia o login com explicação, e erros Google comuns indicam como corrigir domínio, provedor, popup ou rede.
- [x] Configuração Firebase Hosting aponta para `build/web`, mantém fallback SPA e o workflow publica Hosting e regras Firestore apenas no projeto de staging configurado.
- [x] CI executou format/análise/testes/build; o workflow de deploy manual publicou somente no staging configurado após confirmação explícita `yes`. Não há fluxo de publicação de produção autorizado/configurado.
- [x] Identidade de execução Cloud Run usa a conta dedicada com `roles/datastore.user`; deploy usa Workload Identity Federation e não há chave privada de conta de serviço em arquivo/imagem, conforme configuração e revisão IAM registradas em `docs/DEPLOY.md` e `docs/PROGRESSO.md`.
- [x] `.gitignore`/`.dockerignore` excluem `.env`, credenciais, banco local, backups e artefatos locais.
- [x] Documentação contém setup inicial, comandos locais, secrets/configuração, deploy, smoke test e reversão.
- [x] `flutter analyze`, `flutter test`, `dart analyze`, `dart test`, build Web e build/execução de contêiner aplicáveis passaram localmente; os testes Dart passaram com o Firestore Emulator real.
- [x] Nenhum recurso de produção foi criado/publicado durante a implementação da fase sem autorização própria.
- Os critérios de visão geral, cadastro compacto e conferência visual da área online foram transferidos à Fase 9, que deverá validar esses fluxos em Chrome móvel e desktop.

**Verificação e portão:** Compose/CI com emuladores e deploy de staging foram executados. Em 2026-11-16, o usuário confirmou que recarregou o staging, autenticou e concluiu o sorteio após a correção do telefone. A Fase 8 foi aceita para este escopo; os ajustes visuais e a navegação que motivaram a Fase 9 serão verificados nos critérios desta fase. Produção exige autorização explícita separada.

**Estado da implementação (atualizado em 2026-11-16):** Compose, CI, deploy Cloud Run/Hosting e smoke checks foram validados. O usuário confirmou que o sorteio corrigido passou no staging; não foi confirmado nesta sessão que os links de revelação/revogação foram revalidados em produção de staging. A Fase 8 está aceita para o ambiente e a regressão corrigida. A Fase 9 agora concentra as melhorias visuais e ainda exige validação no Chrome com dados fictícios.

---

## 12. Critérios de conclusão de qualquer fase

Uma fase só é considerada concluída quando:

1. o escopo autorizado foi implementado e o que ficou de fora está registrado;
2. os critérios de aceite observáveis foram demonstrados;
3. os testes obrigatórios foram executados e passaram, ou as falhas estão documentadas com impacto;
4. `flutter analyze` e a formatação estão limpos;
5. `docs/PROGRESSO.md` contém comandos, resultados e o próximo passo;
6. a documentação afetada foi atualizada;
7. não há segredos, dados pessoais reais ou backups no repositório;
8. o usuário autorizou a fase seguinte, se houver.

## 13. Controle de mudanças

- Mudança de escopo dentro de uma fase: registrar em `docs/PROGRESSO.md` e pedir confirmação se alterar critérios de aceite.
- Mudança de arquitetura ou dependência: atualizar `docs/ARQUITETURA.md` e criar/atualizar um ADR.
- Mudança de regra de negócio: atualizar `docs/REQUISITOS.md` e os testes correspondentes.
- Descoberta de que uma fase anterior está incompleta: parar, registrar e corrigir antes de avançar, com autorização.
- Não usar `flutter clean`, apagar banco ou reverter trabalho do usuário para contornar problemas.

## 14. Decisões pendentes

| Decisão | Quando é necessária | Padrão recomendado |
| --- | --- | --- |
| Confirmar Flutter Web como plataforma inicial | Antes da Fase 1 | Web primeiro; Android depois |
| Android dentro do MVP | Antes da Fase 1 | Fora do MVP |
| Conversão local ↔ online | Decisão de produto registrada em ADR-007; implementação depende de fase futura autorizada | Copiar preservando a origem e sortear novamente no destino |
| Onde publicar a versão Web | Antes da Fase 5 | Definir somente com autorização |
| Limite de participantes para aceite | Antes da Fase 3 | 200 ativos |
| Exclusão definitiva ou arquivamento | Antes da Fase 2 | Exclusão com confirmação |
| Backup sem senha | Antes da Fase 5 | Aceitável no MVP, com aviso |

## 15. Fase 9 — Experiência online alinhada ao fluxo local

**Situação:** autorizada pelo usuário em 2026-11-16; implementação em andamento. Em 2026-12-02 houve validação manual parcial no Emulator (sorteio, quatro links, grupo restrito e token inválido); os critérios de responsividade, operações e edição ainda estão pendentes. A seção 80 de `docs/PROGRESSO.md` registra a evidência observada.

**Objetivo:** manter os modos local e online disponíveis e separados, levando para o online os padrões de cadastro rápido e organização que funcionam melhor no evento local. Reduzir rolagem e edição repetitiva, deixar claro quem participa e quem recebe o link, e tornar a página individual de resultado mais compreensível.

**Pontos levantados pelo usuário:**

- Não consegue criar um evento local a partir do caminho online; investigar se é uma falha ou expectativa de navegação entre modos.
- Prefere a tela local, onde pode criar participante, escolher/criar responsável e criar grupo sem descartar o formulário.
- No online, o destinatário do link hoje é preenchido separadamente; a maioria dos participantes deve usar seu próprio telefone, com responsável como opção excepcional.
- A tela online de participantes cresce muito e exige editar os cartões um a um; falta uma visão geral mais útil.
- O link individual revela o resultado em uma página básica, que pode deixar dúvidas para quem o abre.

**Escopo proposto:**

1. Reproduzir o caminho que falha para criar evento local e deixar explícita a escolha entre “Evento local” e “Evento online”. Manter ambos os modos; não converter, migrar ou misturar dados automaticamente.
2. Criar uma visão geral dentro do evento online no padrão da visão local: situação (rascunho/sorteado), participantes ativos e inativos, contatos próprios e alternativos, grupos/restrições e pendências, com atalhos para as áreas correspondentes. Nunca mostrar pares na área do organizador.
3. Trocar a pilha de cartões altos por uma lista compacta com busca, filtros e resumo por pessoa. Em tela larga, avaliar edição em linha ou painel lateral; em celular, usar cartões recolhíveis/detalhe sob demanda. Preservar salvar automático e indicar o estado do rascunho.
4. Permitir operações em lote seguras para participantes selecionados, como ativar/desativar ou associar/remover pessoas de um grupo, com resumo e confirmação. Nome e telefone permanecem editáveis por participante para evitar aplicar contato incorreto em massa. Alterações continuam bloqueadas após sorteio até a invalidação explícita existente.
5. No cadastro online, usar por padrão o próprio participante como destinatário do link e seu próprio telefone. Uma escolha explícita “Outra pessoa receberá o link” revela a seleção/criação rápida de responsável/contato e seu telefone. Não criar cadeia de responsáveis; o resultado continua pertencendo ao participante. Se não houver contato válido, permitir prosseguir para entrega manual com indicação clara.
6. Reproduzir no online os fluxos rápidos da tela de referência: selecionar pessoa cadastrada, criar contato responsável e criar/selecionar grupo sem sair do cadastro nem perder campos digitados. Na área de grupos, tornar a seleção de membros direta e permitir voltar à inclusão de participantes com o estado preservado.
7. Redesenhar a revelação individual com hierarquia clara: estado de carregamento, identificação de que a mensagem é o resultado pessoal, destaque para a pessoa sorteada e orientação curta para guardar o link. Para link inválido/revogado, explicar o que houve e pedir outro link ao organizador. A prévia de compartilhamento nunca deve expor o resultado.
8. Aplicar os componentes e a identidade visual Material 3 já existentes, com layout responsivo, foco visível, rótulos semânticos, contraste, escala de texto e áreas de toque de pelo menos 48×48. Antes de implementar, preparar esboços das telas de visão geral, lista/cadastro e revelação para validar a hierarquia.
9. Estabilizar os campos editáveis no Flutter Web para que o salvamento automático não reconstrua o formulário a cada tecla; manter dimensões compactas, texto legível e máscara brasileira para telefone, sem bloquear números internacionais iniciados por `+`.
10. Levar nome do evento, sessão e estado de salvamento para a barra superior; apresentar erros em uma linha com detalhes acessíveis sob demanda, sem empurrar o workspace para baixo.

**Hierarquia visual adotada para esta implementação:**

```text
Visão geral: nome e estado → métricas → pendências → atalhos para cada área
Participantes: busca e filtro → seleção/ações em lote → resumo compacto expansível
Detalhe de participante: identidade/telefone próprio → destinatário alternativo opcional → grupos → situação
Revelação: carregamento/erro seguro → saudação pessoal → resultado destacado → orientação para guardar o link
```

**Critérios de aceite:**

- O caminho para criar um evento local é reproduzível e compreensível; local continua independente e disponível ao lado do online.
- Em um evento online novo, um participante sem responsável usa o próprio nome e telefone como destinatário por padrão; marcar responsável muda somente o destinatário, não o participante do sorteio.
- É possível criar um participante e, no mesmo fluxo, selecionar/criar contato e criar/atribuir grupo sem perder os campos preenchidos.
- Uma lista de 200 participantes continua navegável; filtros, detalhe individual e operações em lote funcionam sem atualizar pessoas erradas.
- A visão geral apresenta contagens e pendências coerentes com as telas e oferece navegação direta; não exibe pares.
- Link válido mostra somente um resultado; links inválidos/revogados não mostram dados; a tela funciona em celular e computador.
- Campos de nome e telefone podem ser alterados repetidamente sem congelar a tela, apagar caracteres ou perder o foco; telefones brasileiros recebem máscara, números internacionais com `+` permanecem aceitos e o rascunho recarregado mantém os telefones utilizáveis.
- Cabeçalho compacto junto às ações de voltar/sair; erro visível em uma linha e orientação completa disponível no controle de detalhes.
- Testes cobrem padrões de destinatário, responsável opcional, vínculos rápidos, operações em lote, estados da visão geral e estados da revelação, além da regressão do sorteio e das restrições.
- `dart format`, `flutter analyze`, testes Flutter e fluxo no Emulator passam; a verificação visual é feita em Chrome móvel e desktop com dados fictícios. Nenhuma mensagem real é enviada.

**Limites:** não remover o modo local; não adicionar contatos ou grupos online a um cadastro compartilhado sem avaliar a privacidade e o escopo de cópia já definido; não alterar a regra de links bearer nem expor resultados ao organizador; não mudar a experiência do WhatsApp; não publicar em staging ou produção sem autorização correspondente.

---

## 16. Fase 10 — Relatório de auditoria do sorteio online

**Situação:** autorizada pelo usuário em 2026-12-02. Em 2026-12-02 a exportação foi validada manualmente de forma parcial no Emulator: primeiro relatório aprovado e segunda exportação reprovada após revogação de um link. Cenários de destinatários compartilhados, inativos, nomes duplicados, alteração do rascunho e falha temporária continuam pendentes; consultar seção 80 de `docs/PROGRESSO.md`. A Fase 9 também permanece parcialmente validada.

**Objetivo:** permitir que o organizador gere um arquivo para conferir um sorteio online de produção e compartilhar o relatório para análise, verificando cobertura, destinatários dos links, pares duplicados, restrições e disponibilidade dos links individuais.

**Privacidade por padrão:** exportar um relatório de auditoria com referências pseudônimas de participantes/contatos, pares codificados por referência, configuração de grupos necessária à validação e estado verificado de cada link. Não incluir telefones, URLs bearer, tokens, credenciais, IDs de conta ou nomes reais. A checagem de link deve ocorrer no serviço usando os links já disponíveis ao organizador, sem salvar ou devolver tokens no arquivo. O arquivo ainda contém a estrutura e os pares do sorteio e deve ser tratado como sensível; a interface deve avisar isso antes do download.

**Escopo proposto:**

1. Adicionar ação autenticada “Exportar relatório de auditoria” na área de revisão/links do evento online já sorteado.
2. Validar a revisão do sorteio contra a revisão atual do rascunho. Se os dados mudaram, explicar que o relatório corresponde ao sorteio anterior e exigir confirmação/identificação clara da revisão.
3. Gerar relatório JSON versionado, preferencialmente com referências determinísticas dentro do arquivo (`P001`, `P002`; contatos alternativos `C001` etc.), sem dados pessoais identificáveis ou tokens bearer.
4. Incluir todos os participantes ativos e inativos com situação e destinatário esperado (próprio/alternativo), resultados como referência participante→participante, grupos/membros/restrições, resumo de cobertura e unicidade, violações de restrição e estado da validação dos links (válido, revogado/inválido ou não verificável por falha temporária).
5. Verificar se cada participante ativo tem exatamente um resultado e link, se cada participante ativo aparece uma vez como destinatário, se nenhum par é proibido por grupo ativo e se cada link permanece válido. Erro de rede deve ser apresentado como “não verificado”, nunca como link inválido.
6. Manter o relatório restrito ao organizador autenticado que possui o evento. O fluxo público de revelação segue individual; o arquivo de auditoria não deve ser servido por uma URL pública.
7. Cobrir duplicidade de nomes, revisão desatualizada, responsável/telefone ausente, link revogado, falha parcial de rede, evento com até 200 participantes e ausência de tokens/telefones/nomes no arquivo.

**Critérios de aceite propostos:**

- O organizador autenticado consegue baixar o relatório somente para um evento seu e já sorteado.
- O relatório permite conferir cobertura, destinatário do link, pares únicos, restrições de grupo e situação dos links com dados de referência, sem depender de nomes ou telefones reais.
- Resultados podem ser reconciliados por referências estáveis dentro do mesmo arquivo; nomes iguais não são tratados como a mesma pessoa.
- Links bearer, tokens, telefones, credenciais e nomes reais não aparecem no arquivo nem em logs/erros.
- Links revogados são reportados como indisponíveis e falhas de rede como não verificadas; nenhuma falha parcial é apresentada como aprovação completa.
- Mudança de dados após o sorteio não é ocultada; revisão auditada e revisão atual ficam distintas.
- Testes Dart/Flutter cobrem a geração e validação do relatório, API autenticada, posse do evento, 200 participantes e todos os casos de privacidade acima.
- A validação manual usa evento fictício em staging ou Emulator, incluindo a tentativa de abrir a ação sem autenticação; nenhum resultado real ou link bearer é enviado durante testes.

**Portão:** o usuário autorizou explicitamente esta implementação em 2026-12-02. Manter a pendência da Fase 9 registrada separadamente; verificar localmente antes de qualquer publicação. Não fazer deploy de staging ou produção sem autorização específica.
