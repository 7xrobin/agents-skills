# factory-ai

Um loop de desenvolvimento com agentes, reutilizável em qualquer projeto. Nasceu do
projeto instaffo (nov/2026) e da pesquisa sobre "software factory". **Nenhum script por
projeto:** tudo é agente, skill e configuração.

**Estado:** definido, ainda não testado num projeto do zero. O primeiro projeto novo é o
teste. Depois do teste, corrija este README com o que mudou.

## O loop

```
CHARTER.md (humano, uma vez por projeto): regras do produto, caminhos protegidos, limites
   │
1 Scope     /scope        product-lead → PRODUCT.md (epics, features, "Done when")
                                                              ◀ G1: humano aprova o epic
2 Spec      /build-epic   /spec + /harden → critérios de teste do epic (em main)
3 Plan                    /planc → um card por feature, lanes por arquivo (em main)
4 Build                   /exec → cards em worktrees paralelos, sonnet, teste primeiro
5 Evaluate                evaluator + design-judge + candidate em paralelo
                          → TODOS os achados numa ÚNICA rodada de correção (developer)
6 PR                      PR + review (CodeRabbit) + triage, uma rodada de correção
                                                              ◀ G2: demo + merge (humano)
```

- **Aprovação na conversa.** O humano diz "E2 is approved". O orquestrador muda o status e
  cita as palavras no log do `PRODUCT.md`. Nenhum subagente muda status.
- **Decisão nunca para o build.** Ponto sem resposta vira uma linha `assumed` com
  recomendação, e o build segue com ela. O PR lista todas as linhas `assumed` para o humano
  confirmar no G2. Só para uma feature: mudança num caminho protegido do charter.
- **Limite de autonomia.** O charter define `max_assumed`. Acima disso o orquestrador para
  e pergunta.
- **Rodar sem o humano:** `/goal "E3 com PR aberto e testes verdes, ou pare após 40 turnos"`.

## Quem faz o quê

| Papel | Arquivo | Modelo | Pode escrever? |
|---|---|---|---|
| Orquestrador | sessão principal + `skills/build-epic` | opus | sim |
| product-lead | `agents/product-lead.md` | opus | só `PRODUCT.md` e decisões, nunca status |
| developer | `agents/developer.md` | sonnet | sim, uma feature ou uma rodada de correção |
| evaluator | `agents/evaluator.md` | sonnet | não (read-only), tem memória de projeto |
| design-judge | `agents/design-judge.md` | sonnet | não (read-only) |
| candidate | `agents/candidate.md` | sonnet | não, usa o app como uma pessoa |

`/spec`, `/harden`, `/planc` e `/exec` vêm do `claude-config` (submodule em `Agents/`).
Esta pasta só **chama** essas skills e nunca copia o texto delas, porque duas cópias
divergem.

## Onde cada coisa mora

| O quê | Onde | Por quê |
|---|---|---|
| Agentes e skills do loop | `Agents/factory-ai/` (aqui) | Uma cópia só para todos os projetos |
| Regras do produto | `<projeto>/CHARTER.md` | Muda por projeto, só o humano edita |
| Epics, features, status | `<projeto>/docs/product/PRODUCT.md` (ou Linear, ver abaixo) | A fonte do que construir |
| Decisões | `<projeto>/docs/decisions.md` | Linhas `open` / `assumed` / `decided` |
| Gate de testes + caminhos protegidos | `<projeto>/.claude/settings.json` | JSON, não script |
| Comando de teste | `<projeto>/CLAUDE.md` (seção `## Commands`) | O agente lê de lá, não precisa de `justfile` |

## Começar um projeto novo

1. Na pasta do projeto, rode `/factory-init`. A skill copia `templates/` para o projeto
   (nunca sobrescreve) e liga os agentes e skills desta pasta em `.claude/`.
2. Preencha `CHARTER.md` (10 min). Sem charter o loop não começa.
3. Escreva o comando de teste em `CLAUDE.md`.
4. `/scope` → leia o `PRODUCT.md` → "E1 is approved" → `/build-epic E1`.

Depois que o loop funcionar em dois projetos, ligue os agentes no `~/.claude` global e
pare de ligar por projeto.

## Com Linear (opcional)

O `PRODUCT.md` pode ser substituído por um board do Linear:

- issue = feature, e a descrição tem o "Done when"; projeto ou view = epic ou goal
- **G1:** o humano move o card de Backlog para Todo. O agente só começa um card em Todo
- o agente pode mover para In Progress / In Review. **Done é só do humano**
- `assumed` e o resultado do evaluator viram comentários no card
- a spec liga o card no frontmatter: `linear: "[KYR-49]"`
- os momentos do pipeline vão para o Linear pela skill `/tracker` (precisa de `.claude/tracker.toml`)

## O que aprendemos no instaffo

**Funcionou**
- Opus só para planejar (orquestrador, spec, harden, plan). Sonnet para construir e revisar.
  O epic E5 levou 43 min e 1,1M tokens, da aprovação ao PR.
- Review uma vez por epic, com uma rodada de correção. Antes eram mais de 9 reviews por epic.
- Revisor sem ferramentas de escrita (`disallowedTools: Edit, Write`): ele não consegue
  "consertar" em vez de revisar.
- Linhas `assumed` em vez de perguntas: os agentes nunca ficaram parados esperando.
- Persona `candidate` usando o app: achou pontos confusos que os testes não pegam.
- Run log por epic (tempo, agentes, tokens): mostra onde o tempo vai.

**Não funcionou**
- Fluxo controlado por scripts (`features.json`, `just approve/go`): o humano perdia o
  controle do que acontecia fora da conversa, e ficou lento.
- Critic por feature + Opus em tudo: gastou a maior parte dos tokens sem achar mais bugs
  do que o CodeRabbit e os testes já achavam.
- Scripts por projeto (`check-on-stop.sh`, `protect-paths.mjs`, `cases.mjs`): funcionaram,
  mas cada projeto vira um sistema para manter. Aqui eles foram trocados por hook de tipo
  agent, `permissions.deny` e o agente `evaluator`.
- PR mergeado na branch errada: o código de um epic não chegou ao `main`. Regra: todo PR de
  epic tem base `main`.

**Armadilhas**
- O CodeRabbit só revisa sozinho PRs com base `main`. Em outra base, comente `@coderabbitai review`.
- Um `next dev` rodando bloqueia o webServer do Playwright no mesmo worktree. Use uma porta por lane.
- Agentes de `.claude/agents/` só carregam se o Claude Code abre **dentro** do repositório.
- "Out of the box, Claude is a poor QA agent" (Anthropic): o evaluator tende a aprovar.
  Ele é cético por prompt e guarda na memória o que deixou passar.

## A verificar no primeiro teste

- [ ] Hook `Stop` de `type: "agent"` no frontmatter do `developer` roda os testes e bloqueia
      o fim com teste vermelho (o hook do tipo agent está marcado como experimental na doc).
- [ ] `memory: project` do evaluator acumula lições entre epics.
- [ ] `permissions.deny` com `Edit(...)` bloqueia os caminhos protegidos, inclusive para subagentes.
- [ ] O custo de um epic fica perto do E5 do instaffo (cerca de 1M tokens, menos de 1 h).

## Fontes

- Anthropic, [Effective harnesses for long-running agents](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents)
- Anthropic, [Harness design for long-running apps](https://www.anthropic.com/engineering/harness-design-long-running-apps)
- [addyosmani/factory](https://github.com/addyosmani/factory): charter, gates, `STOP_IF`
- [Patrick Ellis, software factory](https://patrickellis.io/articles/turn-claude-code-into-a-software-factory)
- Claude Code docs: [subagents](https://code.claude.com/docs/en/sub-agents.md), [hooks](https://code.claude.com/docs/en/hooks.md), [/goal](https://code.claude.com/docs/en/goal.md)
- O projeto instaffo: `Projects/instaffo/instaffo-application-flow/docs/PROCESS.md` e `docs/decisions/technical.md` (T-15, T-18, T-19, T-24)
