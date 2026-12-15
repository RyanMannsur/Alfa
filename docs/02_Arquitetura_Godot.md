---
tags:
  - arquitetura
  - godot
  - gdscript
  - mobile
  - pixel-art
status: implementado-fase-1
---

# 02 — Arquitetura Técnica (Godot Engine)

> [!INFO] Configuração Aplicada em `project.godot`
> - **Nome do Projeto:** `Olyra` (`config/name="Olyra"`)
> - **Cena Principal:** `res://scenes/main/MainMenu.tscn`
> - **Autoloads:** `GameState` (`res://scripts/autoload/GameState.gd`) e `AudioManager` (`res://scripts/autoload/AudioManager.gd`)
> - **Viewport / Janela:** `640×360` (janela `1280×720` no PC), `stretch/mode="canvas_items"`, `stretch/aspect="expand"`, `handheld/orientation=0` (landscape)
> - **Renderização:** `renderer/rendering_method="mobile"`, `default_texture_filter=0` (**Nearest**)
> - **Inputs (`[input]`):** `move_left` (`A`/`Left`), `move_right` (`D`/`Right`), `jump` (`Space`/`W`/`Up`), `attack` (`J`/`Z`/`F`), `shield` (`K`/`Q`), `ranged_attack` (`L`/`E`) + `emulate_touch_from_mouse=true`
> - **Physics Layers 2D:** `1: world`, `2: player`, `3: enemies`, `4: player_attack`, `5: enemy_attack`, `6: triggers`

---

## 1. Estrutura Atual de Arquivos (`res://`)

```text
res://
├── assets/                          # Insumos da Fase 1 + Áudio leve (~1,36 MB total)
│   ├── audio/                       # bgm_menu.wav, bgm_level1.wav e 9 sfx_*.wav
│   ├── sprites/player/              # idle.png, walk.png, from_idle.png
│   ├── sprites/enemies/
│   │   ├── blood_monster/
│   │   └── demon/
│   ├── tilesets/stringstar_fields/  # tileset.png + background_0/1/2.png
│   └── vfx/                         # dagger_slash, hit_spark, death_poof, footstep_puff, double_jump_ring, waypoint_beacon
├── docs/                            # Vault Obsidian
├── scenes/
│   ├── main/MainMenu.tscn
│   ├── player/Player.tscn
│   ├── enemies/
│   │   ├── EnemyPatrol.tscn
│   │   ├── EnemyChaser.tscn
│   │   └── EnemyProjectile.tscn     # Projétil de ataque à distância do Demon
│   ├── objects/
│   │   ├── LevelGoal.tscn
│   │   └── KillZone.tscn
│   ├── ui/
│   │   ├── TouchControls.tscn
│   │   ├── GameHUD.tscn
│   │   ├── LevelCompleteUI.tscn
│   │   └── GameOverUI.tscn
│   └── levels/
│       ├── BaseLevel.tscn
│       └── Level_01.tscn
└── scripts/
    ├── autoload/
    │   ├── GameState.gd
    │   └── AudioManager.gd          # Trilhas em loop + pool de 8 SFX (PROCESS_MODE_ALWAYS)
    ├── components/HealthComponent.gd
    ├── utils/
    │   ├── SpriteSheetHelper.gd     # Fatiamento de spritesheets em SpriteFrames
    │   └── OneShotVfx.gd            # Efeitos animados temporários autodestrutivos
    ├── player/Player.gd
    ├── enemies/
    │   ├── EnemyBase.gd
    │   ├── EnemyPatrol.gd           # Patrulha + investida corpo a corpo
    │   ├── EnemyChaser.gd           # Perseguição + melee + projétil à distância
    │   └── EnemyProjectile.gd
    ├── objects/
    │   ├── LevelGoal.gd
    │   └── KillZone.gd
    ├── levels/
    │   ├── BaseLevel.gd
    │   └── StringstarMapBuilder.gd  # @tool builder (terreno 6144px + DecorMap + árvores)
    └── ui/
        ├── MainMenu.gd
        ├── TouchControls.gd
        ├── GameHUD.gd
        ├── LevelCompleteUI.gd
        └── GameOverUI.gd
```

---

## 2. Decisões Arquiteturais

- **`BaseLevel` + `GameState`:**
  - `BaseLevel.gd` centraliza a conexão por sinais entre `Player`, `LevelGoal`, `KillZone`, `GameHUD`, `TouchControls`, `LevelCompleteUI` e `GameOverUI`.
  - Para criar a Fase 2 no futuro, basta instanciar/herdar `BaseLevel.tscn` e cadastrar `"res://scenes/levels/Level_02.tscn"` no array `LEVELS` de `GameState.gd`. Quando `LEVELS` tiver mais de uma fase, `LevelCompleteUI` exibirá automaticamente o botão **Próxima Fase**.
- **`HealthComponent`:**
  - Reutilizado por `Player`, `EnemyPatrol`, `EnemyChaser` e `PrisonerBoss`, isolando lógica de HP, i-frames, cura (`heal`) e morte via sinais (`health_changed`, `damaged`, `died`).
  - Com o escudo ativo (`_shield_timer > 0`), `Player.apply_damage` ignora o golpe. Queda em abismo continua letal.
  - Qualquer dano que entra num corpo do grupo `boss` devolve 1 de vida à protagonista (`grant_life_on_hit`). Inimigos comuns não. A regra fica só no rótulo da barra do boss.
  - **Regra de commit:** `infinite_health` em `Player.tscn` deve sempre estar `false` antes de qualquer commit/push.
- **`SpriteSheetHelper` & `StringstarMapBuilder`:**
  - Evitam `.tscn`/`.tres` gigantes ou dados binários frágeis de `TileMapLayer`, mantendo os arquivos de cena curtos, legíveis e leves.
  - `StringstarMapBuilder` usa `@tool` para exibir o mapa `16×16` completo (incluindo plataformas *one-way*) tanto no editor quanto em execução.
- **`TouchControls`:**
  - Gera texturas circulares leves via `ImageTexture` em memória (0 KB em disco), com `passby_press = true` nos direcionais e ações mapeadas diretamente para `move_left`, `move_right`, `attack` e `jump`.

---

## 3. Referências Cruzadas

- [[01_GDD_Resumo]] — Escopo da Fase 1 e inventário de assets.
- [[03_Roadmap_Fases]] — Estado das entregas e próximos passos.
