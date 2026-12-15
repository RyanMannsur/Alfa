---
tags:
  - roadmap
  - planejamento
  - milestones
status: jogo-completo-implementado
---

# 03 — Roadmap de Desenvolvimento e Fases

## Passo 1 — Inspeção, Organização de Assets e Planejamento (Concluído)
- [x] Inspeção dos insumos em `C:\projetos\Alfa\Assets\`.
- [x] Seleção da linha **Pixel Art** enxuta em `c:\projetos\Alfa\alfa\assets\` (**108,64 KB**).
- [x] Criação e atualização do vault Obsidian em `docs/`.

## Passo 2 — Fundação e Menu Inicial (Concluído)
- [x] `project.godot` configurado (`640×360`, filtro `Nearest`, landscape, Physics Layers, inputs e `emulate_touch_from_mouse=true`).
- [x] `GameState.gd` (Autoload) e `HealthComponent.gd` criados.
- [x] `MainMenu.tscn` implementado e definido como `run/main_scene`.

## Passo 3 — Protagonista e Controles Mobile (Concluído)
- [x] `Player.tscn` / `Player.gd` implementados com *coyote time*, *jump buffer*, pulo variável e ataque com `dagger_slash.png`.
- [x] `TouchControls.tscn` / `TouchControls.gd` implementados com `TouchScreenButton` e `passby_press`.

## Passo 4 — Inimigos, Objetos e UI de Fluxo (Concluído)
- [x] `EnemyBase.gd`, `EnemyPatrol.tscn` (**Blood Monster**) e `EnemyChaser.tscn` (**Demon**) implementados.
- [x] `LevelGoal.tscn` (`waypoint_beacon.png`) e `KillZone.tscn` criados.
- [x] `GameHUD.tscn`, `LevelCompleteUI.tscn` e `GameOverUI.tscn` criados.

## Passo 5 — Montagem da Fase 1 e Validação (Concluído em Código)
- [x] `BaseLevel.tscn` e `Level_01.tscn` montados com `StringstarMapBuilder.gd` e `ParallaxBackground`.
- [x] Todas as referências `res://` validadas sem arquivos ausentes.
- [ ] **Pendente (Teste no Editor Godot):** Abrir o projeto na Godot, executar `MainMenu.tscn` -> `Level_01.tscn` e validar na prática o *feel* dos saltos, alcance da adaga, velocidade dos inimigos e ergonomia dos botões touch.

---

## O Que Falta / Próximos Passos (Pós-Validação da Fase 1)
- [x] **Áudio (Fase 1):** Trilhas sonoras em loop (`bgm_menu.wav`, `bgm_level1.wav`) e 9 efeitos sonoros (`sfx_*.wav`) sintetizados e integrados via `AudioManager.gd` (facilmente substituíveis no futuro mantendo os nomes).
- [x] **Fase 2 (`Level_02.tscn`):** Importados apenas os insumos necessários do pacote `Final` (`res://assets/tilesets/forgotten_ruins/`), criadas plataformas móveis (`MovingPlatform`) e que caem (`FallingPlatform`), sintetizada a trilha `bgm_level2.wav` e cadastrada a cena em `GameState.LEVELS`.
- [x] **Fase 3 (`Level_03.tscn`):** Importados apenas os insumos necessários de `PixelFantasy_Caves_1.0` (`res://assets/tilesets/abyss_caves/`), criadas armadilhas (`SpikeTrap`, `FallingStalactite`), sintetizada a trilha `bgm_level3.wav` e cadastrada a cena em `GameState.LEVELS`.
- [x] **Fase 4 — Duelo Final (`Level_04.tscn`):** Arena dedicada (`AltarMapBuilder`) com o Boss **Malakor** (`PrisonerBoss`, `BossBolt`, `BossShadowSpike`), barra de vida no `GameHUD`, trilha `bgm_boss.wav` e encerramento aberto para os outros quatro prisioneiros em `GameState.LEVELS`.
- [x] **Duelo — escudo e cura:** Escudo ativo anula dano de combate. Qualquer dano em quem está no grupo `boss` devolve 1 de vida. A regra aparece só no rótulo da barra do boss. O menu mostra o nome e as teclas. `JOGAR` começa na Fase 1.

---

## Log de Entregas
- **13/12/2026 (Passo 1):** Auditoria dos insumos e documentação inicial criada em `docs/`.
- **13/12/2026 (Passos 2–5 — MVP Fase 1):** Implementação completa da Fase 1 funcional (`MainMenu`, `Player`, `TouchControls`, `EnemyPatrol`, `EnemyChaser`, `LevelGoal`, `KillZone`, `GameHUD`, `LevelCompleteUI`, `GameOverUI`, `BaseLevel` e `Level_01`), mantendo `res://assets/` enxuto em **108,64 KB** e todas as referências `res://` validadas.
- **13/12/2026 (Refinamento Pós-Teste da Fase 1):**
  - Corrigido o `flip_h` da protagonista em `Player.gd` (spritesheet original olha para a esquerda).
  - Adicionados ataques reais aos inimigos: investida com `AttackHitbox` no `BloodMonster` e ataque corpo a corpo + `EnemyProjectile.tscn` à distância no `Demon`.
  - Fase 1 triplicada para `6144 px` (`384` tiles em 5 setores) com **12 inimigos** (8 `BloodMonster` + 4 `Demon`), chão rebaixado para `y = 320 px` (`limit_bottom = 368`) e `DecorMap` com árvores, arbustos, pedras, flores e cipós luminosos.
  - Adicionado **pisão na cabeça (*stomp*)**: pular sobre os inimigos iniciais (`stomp_vulnerable = true`) os elimina instantaneamente e impulsiona a protagonista para cima (`bounce_from_stomp`).
  - Corrigida colisão frontal vs pisão: bloqueado o stomp acidental durante o recuo (*knockback*) de dano (`_stomp_blocked_until_land`) e exigida queda real no ar (`not is_on_floor()` e `velocity.y > 40.0`).
  - **Sistema de Áudio Completo (`AudioManager.gd`):** Sintetizadas 2 trilhas sonoras em loop (`bgm_menu.wav`, `bgm_level1.wav`) e 9 efeitos sonoros (`game_start`, `jump`, `attack`, `stomp`, `enemy_hit`, `enemy_attack`, `player_hurt`, `level_complete`, `game_over`), mantendo `res://assets/` em **1.364,06 KB**.
  - **Narrativa da Fase 1 (`04_Lore_e_Narrativa.md`):** Criada `DialogueUI.tscn`, `StoryNPC.tscn` (`hooded_guide_idle.png`, `4,73 KB`), abertura com a protagonista deitada levantando do chão (`set_lying_down` / `stand_up`) e encontro de suspense com o **Viajante Encapuzado** no portal final.
  - **Identidade Oficial (`Olyra`):** Atualizado `project.godot` e `MainMenu.tscn` para **OLYRA** e ocultado o nome da protagonista como `???` nos diálogos da Fase 1 até a revelação na história.
- **15/12/2026 (Ajuste do Duelo):** Escudo imune a dano de combate. Qualquer dano no grupo `boss` devolve 1 de vida; o aviso fica só na barra do boss. O menu mostra o nome e as teclas J/K/L. `JOGAR` volta a abrir a campanha pela Fase 1.
