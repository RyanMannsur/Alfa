---
tags:
  - gdd
  - olyra
  - plataforma-2d
  - mobile
status: mvp-fase-1-implementado
fase_atual: Fase 1 (MVP)
---

# 01 — Resumo do GDD (Game Design Document)

> [!INFO] Visão Geral do Projeto
> **Olyra** é um jogo mobile de **plataforma 2D dividido por fases**, focado em **saltos de precisão** e **combate contra inimigos em áreas específicas**. A protagonista (cujo nome dá título ao jogo, mas permanece oculto como `???` durante a Fase 1 por conta da amnésia) segue em um estilo **Pixel Art** leve e enxuto (**1.374,24 KB** totais em `res://assets/`).

---

## 1. Pilares de Design

1. **Precisão Mobile-First:** Controles virtuais responsivos (`TouchScreenButton`) pensados para ergonomia em telas touch (polegar esquerdo para direção com deslizamento contínuo, polegar direito para pulo e ataque), mantendo suporte completo a teclado para testes no PC.
2. **Combate Corpo a Corpo Tático:** A protagonista empunha uma adaga/espada curta (`sample(idle&walk)`), realizando golpes rápidos com `dagger_slash` contra inimigos em zonas específicas.
3. **Progressão Modular por Fases:** Arquitetura baseada em `BaseLevel` e `GameState` pronta para receber novas fases sem retrabalho, mantendo em `res://assets/` apenas os insumos efetivamente usados pela fase atual.

---

## 2. Escopo Implementado — Fase 1 (MVP)

- **Menu Inicial (`MainMenu.tscn`):** Tela responsiva com fundo parallax de *Stringstar Fields* e botão **JOGAR** grande otimizado para toque.
- **Protagonista Feminina (`Player.tscn`):**
  - Movimentação 2D fluida com aceleração, atrito, gravidade de queda ampliada, corte de pulo variável, *coyote time* (`0.11s`) e *jump buffer* (`0.11s`).
  - Ataque corpo a corpo com adaga (`AttackHitbox` + VFX `dagger_slash.png`) e eliminação automática por pisão na cabeça (*stomp* estilo Mario com quique variável em inimigos com `stomp_vulnerable = true`).
  - Partículas de salto/pouso (`double_jump_ring.png`, `footstep_puff.png`) e sistema de vida (3 corações), recuo (*knockback*) e invulnerabilidade temporária (`0.8s`).
- **Fase 1 (`Level_01.tscn`):**
  - Bioma **Stringstar Fields** (`tileset.png` `16×16` + parallax em 3 camadas).
  - Percurso triplicado de `6144 px` (`384` tiles) dividido em 5 setores com chão rebaixado (`y = 320 px`) para maior visibilidade vertical, plataformas *one-way* suspensas, desfiladeiros de precisão e `DecorMap` com árvores, arbustos, pedras, flores e cipós luminosos.
  - 12 inimigos com ataques ativos:
    - **8× Blood Monster** (`EnemyPatrol`): patrulha plataformas respeitando bordas e realiza investida corpo a corpo telegrafada (`attack_01`).
    - **4× Demon** (`EnemyChaser`): persegue na zona de detecção, golpeia corpo a corpo (`attack_01`) e dispara projéteis (`EnemyProjectile` com `attack_02`) à distância.
  - Portal de chegada animado (`LevelGoal.tscn` com `waypoint_beacon.png`).
- **Fluxo de Fim de Fase e Derrota:**
  - **Vitória (Demo):** Ao atingir o portal, pausa o jogo e exibe **"Fase Concluída — Fim de Jogo (Demo)"** com **Reiniciar** e **Voltar ao Menu** (botão **Próxima Fase** já estruturado e controlado por `GameState.has_next_level()`).
  - **Derrota:** Ao zerar a vida ou cair em buraco, exibe **Game Over** com motivo específico e opções de **Reiniciar Fase** ou **Voltar ao Menu**.

---

## 3. Mapeamento Enxuto de Assets (`res://assets/` — 1.364,06 KB)

> [!TIP] Política de Leveza Mobile
> Os pacotes brutos (`.zip`, `.psd`, `.aseprite`, pacotes HD e biomas futuros como `Final` e `PixelFantasy_Caves_1.0`) permanecem armazenados em `C:\projetos\Alfa\Assets\` para não inflar o projeto mobile antes da hora.

| Categoria | Caminho em `res://assets/` | Especificação Técnica | Uso no MVP (Fase 1) |
| :--- | :--- | :--- | :--- |
| **Protagonista** | `sprites/player/idle.png` | `460×55` (10 frames de `46×55`) | Animação `idle` |
| **Protagonista** | `sprites/player/walk.png` | `180×348` (grid 4×6 = 24 frames de `45×58`) | Animação `walk` |
| **Protagonista** | `sprites/player/from_idle.png` | `90×58` (2 frames de `45×58`) | Animação `jump` |
| **Inimigo 1 (Patrulha)** | `sprites/enemies/blood_monster/` | `100×100` por frame (`idle`, `walk`, `attack_01/02`, `hurt`, `death`) | `EnemyPatrol.tscn` |
| **Inimigo 2 (Perseguidor)** | `sprites/enemies/demon/` | `100×100` por frame (`idle`, `walk`, `attack_01/02`, `hurt`, `death`) | `EnemyChaser.tscn` |
| **Fase 1 (Bioma)** | `tilesets/stringstar_fields/` | `tileset.png` (`288×176`, `16×16`) + `background_0/1/2.png` (`288×180`) | `Level_01.tscn` |
| **VFX** | `vfx/dagger_slash.png`, `hit_spark.png`, `death_poof.png`, `footstep_puff.png`, `double_jump_ring.png`, `waypoint_beacon.png` | Spritesheets leves em pixel art | Ataque, impactos, movimento e portal final |
| **Áudio (BGM & SFX)** | `audio/bgm_menu.wav`, `bgm_level1.wav`, `sfx_*.wav` (9 efeitos) | WAV 16-bit mono 22050 Hz sintetizado leve (~1,25 MB total) | Trilha sonora em loop + SFX de pulo, ataque, stomp, dano, ataques inimigos, início e fim de fase |
| **UI Mobile** | *(Gerado em memória)* | Texturas circulares via `ImageTexture` em `TouchControls.gd` | `TouchControls.tscn` (0 KB em disco) |

---

## 4. Referências Cruzadas

- [[02_Arquitetura_Godot]] — Arquitetura implementada, camadas de física, nós e sinais.
- [[03_Roadmap_Fases]] — Checklist do que foi entregue e pendências de testes/próximas fases.
- [[04_Lore_e_Narrativa]] — Enredo de Fantasia Sombria, motivações do vilão e diálogos da Fase 1.
