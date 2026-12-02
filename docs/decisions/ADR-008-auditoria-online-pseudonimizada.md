# ADR-008 — Exportação pseudonimizada de auditoria online

- **Status:** Aceito
- **Data:** 2026-12-02
- **Decisores:** usuário e equipe do projeto
- **Relacionados:** ADR-006, `docs/REQUISITOS.md` (RF-ONL-21 a RF-ONL-25), `docs/ARQUITETURA.md` (seção 12)

## Contexto

O organizador precisa conferir sorteios online de produção e compartilhar um arquivo para análise de cobertura, destinatários, pares, grupos e funcionamento dos links. Os links atuais são credenciais bearer, e o modo online foi desenhado para não mostrar pares na interface normal do organizador.

## Decisão

- Adicionar uma ação explícita e autenticada para o proprietário gerar e baixar um relatório JSON de auditoria.
- A API confirma posse do evento, revisão e estado dos links; ela nunca devolve tokens ou hashes de token.
- A resposta autenticada de auditoria pode retornar IDs internos de participante/destinatário ao proprietário, somente para compor o arquivo local.
- O JSON usa referências pseudônimas (`P001`, `C001`, `G001`) e inclui os pares e estados verificados sem nomes, telefones, IDs internos/conta, credenciais, tokens ou URLs individuais bearer. A origem pública pode aparecer somente como domínio.
- A UI normal de sorteio e links continua sem exibir pares. O arquivo ainda é sensível porque contém toda a estrutura do sorteio; mostrar um aviso antes do download.
- A verificação de link distingue ativo, revogado/ausente e não verificado por falha temporária. Não apresentar falhas parciais como aprovação.
- Resultados antigos sem `receiverId` só podem ser reconciliados pelo nome se o roster do snapshot tiver correspondência única; caso contrário, marcar como não verificável.

## Consequências

- O serviço passa a persistir `receiverId` junto ao nome de revelação, e uma rota administrativa autenticada consulta resultados e links do evento.
- O rascunho local mantém snapshot dos participantes e grupos no momento do sorteio para validar a revisão histórica; continua excluído do backup local.
- O relatório pseudonimizado pode ser compartilhado para revisão estrutural, mas os códigos são apenas referências locais e não garantem anonimização contra qualquer correlação externa. O arquivo deve ser tratado como confidencial.
- A operação não envia mensagens, não altera resultados e não publica serviços.

## Alternativas consideradas

- Exportar as URLs dos links: rejeitado porque qualquer pessoa com o arquivo poderia abrir os resultados.
- Exportar nomes e telefones: rejeitado por exceder os dados necessários à verificação e aumentar a exposição no compartilhamento.
- Mostrar todos os pares na tela do organizador: rejeitado; a revelação fica restrita ao download explícito.
- Não criar relatório: manteria a verificação manual por links e não permitiria conferir cobertura/restrições com consistência.
