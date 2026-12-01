# Plano de Desenvolvimento: Demo Jogável

> **The Last Keeper** · Início 2026-11-10 · Plano revisto em 2026-11-12 · **Estado conferido em 2026-12-01 (terça, início da S3)**
> **Lançamento da demo no itch.io: quinta 07/01/2027** · Build final congelado: segunda 04/01/2027 · RC1: segunda 28/12/2026
> Plataformas: Web, Windows, Linux e **Android (APK, HUD de toque, meta de 30 fps num celular intermediário)**. O Android passa por um portão de performance em 06/12 (ver `SPRINTS.md`).
> Ritmo: o código, as cenas e os modelos são feitos por agentes de IA. **O gargalo é a revisão e o playtest humano.** Hipótese de capacidade humana: 6–8 h/semana (revisar, jogar, decidir); 2–3 h nas semanas de Natal e Ano-Novo. Se a capacidade real for de 3–5 h/semana, aplique a linha de corte já na sprint 3. Não há semana de folga entre o congelamento e o lançamento: qualquer atraso sai da linha de corte, não da data.

**A demo é o MVP do GDD (§12):** uma noite completa, do anoitecer ao amanhecer, com lâmpada, gerador, rádio e dois navios (um regular, um anômalo), no visual PS1, publicada no itch.io. Tudo o que não serve a essa noite está abaixo da linha de corte.

**Como ler as estimativas:** "d" = dias de trabalho de agente (incluindo o teste headless). Cada tarefa precisa de uma revisão humana curta (15–45 min) antes de ser marcada como pronta. Não abra mais de 6 tarefas de revisão por semana.

---

## Histórico (o que já está pronto)

### Semana 1: base técnica ✅ (2026-11-10)
- Projeto 320×240, shaders PS1 (jitter, afim, mar, dithering 15-bit), jogador em primeira pessoa, interação (apertar/segurar), ilha *greybox* com rampa em espiral, `tests/smoke_test.gd`.

### Semana 2: sistemas e UI ✅ (2026-11-10 a 2026-11-12, além do plano original)
- Puzzles: gerador com válvulas, disjuntores (capacidade 2), rádio fixo com navios que mentem sobre a carga, cadeado 8-3-5 com pistas, maré, tambor de óleo, baú.
- Relógio 17:30 → 06:00 (~15 min reais), `progress()`/`tension()`, céu dia-noite, resumo da noite.
- Console da lâmpada (queimador de vapor, GDD §4.1.1) e console dos disjuntores.
- Rádio portátil (GDD §4.8), inventário de 32 slots estilo Minecraft (§4.9), vida/sede/fome (§4.10).
- HUD limpo, tema de latão, abertura VKS Games + Porto Indie, menu principal, pausa, opções (`user://settings.cfg`), controle PS4.
- Saves em 3 slots com autosave, cutscene de abertura ("A travessia", `docs/CUTSCENE_ABERTURA.md`).
- Trilha adaptativa em 4 estágios com textura lo-fi PS1 e visual PS1 reforçado; todo o áudio é procedural.

### Semana 2b: S0 e S1 e boa parte da S2 ✅ (2026-11-12, tudo num dia)
- HUD de toque (`ui/touch_controls.gd`), presets de export Web/Windows/Linux/Android, guia do Android, controles de PS2/Xbox/PS4.
- Navios no mar (`world/ship.gd`, cargueiro de `assets/navios/`): esperam ao largo durante a chamada e atracam, passam ou encalham nos recifes. *Santa Aurora*, barqueiro e tráfego no horizonte.
- Chamadas de rádio de 30 s com toque de telefone, atender/autorizar pelo portátil; navios que mentem a partir da meia-noite na noite 1.
- Telas de desfecho (morte por causa, farol falhou) com registro de vigias; resumo do amanhecer com "Continuar".
- NPCs e Lavados com modelos PSX (`assets/personagens_psx/`), combate (machado, pistola, espingarda), invasão em 3 ondas às 02:30, cenas de história (`ui/story_scene.gd`).
- Noites 2+ com `night_factor()`; ilha orgânica com fábricas de óleo/combustível, coleta, pesca, oficina, horta, torre de vigia, cerca e cenas de tutorial.

### Semanas 3 e 4: feedback do alpha, trailer e idiomas (2026-11-17 a 2026-11-25)
- Alpha Web jogado por 2 testadores externos; fases 1, 2 e 3 do feedback feitas (som no Web, WASD, trilhas, lanterna, rampa com atalho, legibilidade, contagem/nível de óleo, hotbar 1–8, mãos por item, contraste da noite, dicas junto dos puzzles, stamina). Roteiro do alpha 2 escrito (`ROTEIRO_TESTE_ALPHA2.md`).
- Easter egg do Portinho (1 em 100 jogos novos), textura listrada do farol, caixa de suprimentos.
- Teaser trailer em inglês com cartelas VKS/Porto Indie e chamada para o **Catarse (meta de R$ 20 mil)** (`build/TheLastKeeper-trailer.mp4`).
- **Idiomas (sem commit):** tradução nativa do Godot em `locale/translations.csv`, 619 chaves preenchidas em pt_BR, en, es, fr, ru, zh_CN, ar e ja; seletor nas Opções; fontes de fallback árabe e CJK; `tests/i18n_test.gd`.
- Contrato de sound designer redigido (`docs/contratos/`).
- **21 testes headless passando** sem `SCRIPT ERROR` (conferido em 01/12).

---

## Estado das sprints em 01/12

✅ pronto · 🟡 parcial · ❌ não feito · ❔ não conferido

| # | Tarefa | Estado | Observação |
|---|---|---|---|
| 0.1 | Commitar o trabalho | 🟡 | Feito em 12/11, mas hoje há 45 arquivos alterados + `locale/`, fontes e `i18n_test` fora do git. `main` parou em 17/11; `fase1`, `fase2`, `fase3` e o trailer não estão em `develop`/`main` |
| 0.2 | Teste dos status | ✅ | `tests/status_test.gd` |
| 0.3 | Export Web e Windows | ✅ | Builds em `build/`; alpha Web jogado por testadores |
| 0.4 | Tabela de controles da GDD §8 | ❔ | |
| 0.5 | Decisões do humano na GDD §14 | ❌ | Perguntas continuam abertas na GDD. Na prática: 8 idiomas no jogo e APK gerado |
| 0.6 | HUD de toque | ✅ | Issue #53 pode fechar |
| 0.7 | Export Android de teste | 🟡 | APK em `build/android/`; FPS de base não registrado (#72) |
| 1.1 | `Ship` | ✅ | Sem `Path3D`: espera ao largo e segue até o destino |
| 1.2 | Consequência visível | ✅ | `ships_test.gd` |
| 1.3 | Navio anômalo pelas luzes | 🟡 | O anômalo mente pelo rádio; **não há luzes de navegação** (só uma `OmniLight3D` por navio), então não dá para distingui-lo olhando |
| 1.4 | Binóculo | 🟡 | Só a torre de vigia (noite 3+) anuncia o navio; o jogador não tem zoom |
| 1.5 | Sons do navio | ✅ | Buzina, motor e casco em `synth.gd` |
| 1.6 | Testes do navio | ✅ | |
| 2.1 | Roteiro da Noite 1 em `.tres` | ❌ | Chamadas geradas por código (`radio.gd`, `_anomaly_every()`); nada garante 1 regular + 1 anômalo na noite 1 |
| 2.2 | Textos das chamadas, livro e resumo | 🟡 | Navios, cenas e resumo têm texto; falta revisão final do humano |
| 2.3 | Corda em 0 → presença | ❌ | Só existe o texto de morte "Algo na escada". Os Lavados e a invasão das 02:30 podem ser reaproveitados |
| 2.4 | Primeiro balanceamento | 🟡 | Noite 1 balanceada no código (9b5ff10); tabela de valores fora da GDD e sem validar com as fábricas |
| 2.5 | Playtest de 1 noite inteira | 🟡 | 2 testadores externos jogaram trechos; ninguém relatou uma noite inteira (#61) |
| 2.6 | Correções do playtest | ✅ | Fases 1–3 do feedback do alpha |
| 3.1–3.4 | Style guide, props P0, lâmpada, texturas | ❌ | Personagens, navio, armas, mãos, keeper e Portinho já têm modelo; os props interativos (#64–#66) e as texturas (#67) não |
| 3.6 | Performance Web | ❌ | |
| 3.7 | Performance Android / portão M2b | ❌ | Celular de referência ainda não definido |
| 4.1 | Lavado modelado | 🟡 | Modelo PSX e combate prontos; falta ligar à corda em 0 (2.3) |
| 4.3 | Telas finais | 🟡 | Amanhecer, morte e farol falhou prontos; **não há créditos** |
| 4.4 | Polimento de áudio | ❌ | Contrato de sound designer pronto, não assinado/iniciado |
| 4.6 | Strings externalizadas | ✅ | Sem commit |
| 5.1 | Logo, capa e ícones | 🟡 | Logo, capa, banner e fundo em `itch/`; ícone do Windows, do APK e do PWA vazios em `export_presets.cfg` |
| 5.3 | Tradução EN | 🟡 | Coluna EN completa; falta revisão humana e conferir se cabe nos painéis |
| 5.2, 5.4–5.7 e S6–S8 | Beta, QA, página, RC, lançamento | ❌ | Dentro do prazo |

**Marcos:** M0 ✅ (sem o FPS do Android) · M1 🟡 (loop fecha, mas o anômalo não se vê) · M2 🟡 (falta a corda em 0 e o playtest de noite inteira) · M2b em risco (06/12, sem celular definido).

**Riscos novos desde 12/11**
- **Escopo cresceu fora do plano**: combate, invasão, noites 2+, expansão da ilha, 8 idiomas e trailer do Catarse entraram, enquanto Musts da S2 (2.1, 2.3) e toda a S3 ficaram parados. Daqui até 13/12 (conteúdo travado), nada novo entra além das tarefas do Kanban abaixo.
- **Idiomas não revisados**: es, fr, ru, zh_CN, ar e ja não têm revisor nativo; o árabe espelha o layout (RTL automático do Godot, tratado no menu principal), mas não foi conferido em tela. Recomendação: a demo mostra só PT e EN no seletor; os outros voltam quando houver revisão.
- **Arte P0 com 12 dias até o travamento**: aplicar já o *fallback* do plano (textura + silhueta em primitivas) nos props que não ficarem prontos até 06/12.
- **Noites 2+ na demo**: o "Continuar" após o amanhecer leva a conteúdo sem balanceamento nem revisão. Recomendação: a demo termina na noite 1 com uma tela de fim de demo (créditos + link do Catarse).

---

## Tarefas até a demo (Kanban)

Ordem de cima para baixo. "Você" = tarefa humana; o resto é de agente com revisão sua. O prazo é a data limite pelo `SPRINTS.md`.

### Esta semana (até dom 06/12)
| # | Tarefa | Quem | Prioridade | Pronto quando |
|---|---|---|---|---|
| K1 | Commitar o i18n em commits por tela; tirar `assets/personagem/__pycache__/` e pôr no `.gitignore` | agente + você | Must | `git status` limpo; 21 testes passando |
| K2 | Mergear `fase1` → `fase2` → `fase3` → trailer em `develop` e depois em `main` (PRs) | você | Must | `main` contém o trabalho até 25/11 |
| K3 | Responder a GDD §14: idiomas da demo, preço, celular de referência, origem da arte; demo termina na noite 1? | você | Must | 5 respostas escritas na GDD |
| K4 | Atualizar issues do GitHub: fechar #53/#54, corrigir datas antigas (#44–#51), criar issues das tarefas K* | agente | Should | Issues batem com este plano |
| K5 | Corda em 0 → presença na escada usando `LavadoBody` (2.3) | agente | Must | Corda em 0 por 20 s → algo aparece e causa dano; some quando a corda volta; morte "Algo na escada"; teste headless |
| K6 | Luzes de navegação nos navios; anômalo com luzes erradas (1.3) | agente | Must | Luzes *unshaded* visíveis na neblina; testador distingue o anômalo em 2 de 2 tentativas |
| K7 | Noite 1 com 1 navio regular e 1 anômalo garantidos, em tabela de dados (2.1) | agente | Must | Mudar um horário na tabela muda o evento; `night_test` cobre |
| K8 | Medir o FPS no celular de referência e registrar a linha de base (#72) | você | Should | Número anotado no plano |
| K9 | Style guide de 1 página + decidir quais props ficam no *fallback* (3.1) | agente + você | Must | Página aprovada |
| K10 | Portão do Android: otimizar e decidir em 06/12 (3.7) | agente + você | Should | ≥ 30 fps médios ou Android fora do lançamento |

### Até o conteúdo travado (dom 13/12)
| # | Tarefa | Quem | Prioridade | Pronto quando |
|---|---|---|---|---|
| K11 | Props P0: disjuntores e caixa de fusíveis (#64) | agente | Must | Modelo ou *fallback* com silhueta própria; `puzzle_test` passa |
| K12 | Props P0: tambor, latas de óleo/combustível e baú (#65) | agente | Must | Idem |
| K13 | Props P0: gerador, rádio, cadeado e livro (#66) | agente | Must | Idem |
| K14 | Lâmpada e mecanismo visíveis: chama segue a pressão, cabeça gira com a corda (3.3) | agente | Must | Critérios "Mundo 3D" do GDD §4.1.1 visíveis |
| K15 | Texturas 128 px no lugar dos materiais cinza (#67) | agente | Should | Nenhum cinza liso do píer ao topo |
| K16 | Tela de créditos + tela de fim de demo (link do Catarse) após o amanhecer da noite 1 | agente | Must | Os 3 desfechos levam a tela própria e voltam ao menu |
| K17 | Ícones do jogo: Windows, APK (192 e 432 px) e PWA (5.1) | agente | Must | `export_presets.cfg` sem ícone vazio |
| K18 | Seletor de idioma só com PT e EN; revisar o EN e conferir se cabe em 320×240 (5.3) | agente + você | Should | Jogo inteiro em EN sem corte de texto |
| K19 | Conferir os bugs #62 (válvula emperra) e #63 (interativos difíceis de achar) depois das fases 2–3 | agente | Must | Fechados ou corrigidos |
| K20 | Polimento de áudio: mar em camadas, vento, rangido do mecanismo (4.4) | agente ou sound designer | Should | Parar a corda é perceptível só pelo som |
| K21 | Você joga uma noite inteira no build exportado e anota 5 linhas (#61) | você | Must | Lista de bugs priorizada |

### Beta (até dom 20/12)
| # | Tarefa | Quem | Prioridade | Pronto quando |
|---|---|---|---|---|
| K22 | Performance Web: 60 fps num notebook comum, zip < 60 MB (3.6) | agente | Must | Medido e anotado |
| K23 | Página privada no itch com Web + Windows + APK de release assinado; backup da keystore (5.2, 5.7) | agente + você | Must | Você abre como visitante e baixa tudo |
| K24 | Checklist de QA: teclado, controle, toque, saves, morte, 3 desfechos, PT/EN, 4 plataformas (5.5) | agente | Must | Checklist em `docs/` marcado |
| K25 | Corrigir os bloqueantes do checklist (5.6) | agente | Must | Nenhum bloqueante aberto |
| K26 | Enviar o beta a 3–6 pessoas (≥ 1 com Android) com o formulário de 4 perguntas, qua 16/12 (5.4) | você | Must | Convites enviados |

### Natal e Ano-Novo (21/12 a 03/01)
| # | Tarefa | Quem | Prioridade | Pronto quando |
|---|---|---|---|---|
| K27 | Triar o feedback do beta em no máximo 10 "Must fix" e corrigir (6.1, 6.2) | agente + você | Must | Itens fechados |
| K28 | Balanceamento final da noite 1 com valores na GDD (7.1) | agente | Must | Tabela na GDD |
| K29 | Texto da página PT/EN com instalação do APK (7.3) | agente | Must | Checklist do GUIA marcado |
| K30 | RC1 seg 28/12 nas 4 plataformas + regressão (8.1, 8.2) | agente | Must | Zero bloqueantes |
| K31 | Playtest final de 1 noite no Web e no Android (8.3) | você | Must | Sem crash |
| K32 | Correções do RC1 e RC final dom 03/01 (8.4) | agente | Must | Builds finais na página privada |

### Lançamento (04/01 a 10/01)
| # | Tarefa | Quem | Prioridade | Pronto quando |
|---|---|---|---|---|
| K33 | Tag `v0.1.0-demo` seg 04/01; capturas 960×720 + GIF de 10 s por script (6.3) | agente | Must | Tag criada, imagens geradas |
| K34 | Textos de divulgação PT/EN com o link do Catarse e lista de onde postar (8.5) | agente + você | Must | Revisados |
| K35 | Checagem final da página como visitante no PC e no celular, ter 05/01 (9.1) | você | Must | Tudo conferido |
| K36 | Publicar qui 07/01 e postar a divulgação (9.2) | você | Must | Página pública |
| K37 | Janela de hotfix até dom 10/01 (9.3) | agente + você | Must | Crash relatado corrigido em até 48 h |

**Se atrasar, corte nesta ordem (de baixo para cima):** K20 áudio → K15 texturas → K10/K8 Android → K18 inglês. Nunca corte K5, K6 e K7: são o coração da noite.

---

## Sprints

O cronograma detalhado (calendário, marcos, tarefas por sprint, checagem semanal, linha de corte e riscos) está em [`SPRINTS.md`](SPRINTS.md). Cada tarefa tem uma issue no GitHub, com a sprint como milestone. O estado real de cada tarefa em 01/12 está na tabela acima.

## Backlog (pós-demo)

- ~~Expansão da ilha~~ ✅ (2026-11-12): terreno orgânico, fábricas de óleo/combustível, coleta, pesca, oficina, horta, torre de vigia, cerca e cenas de tutorial. Falta validar em jogo (FPS, navegação em declives, câmeras das cenas `tut_*`).
- Noites 2–7 (já jogáveis pelo "Continuar", sem balanceamento nem revisão).
- Idiomas es, fr, ru, zh_CN, ar e ja com revisão nativa (no árabe, conferir em tela o espelhamento RTL de todas as telas).
- Binóculo do jogador (zoom ×4), trailer de 60 s, propostas #74–#77.

## Como rodar os testes

```bash
for t in tests/*_test.gd; do godot --headless --path . --script res://$t; done
```

Os testes imprimem PASSED mesmo com erro de script: confira também se o log tem `SCRIPT ERROR`.
