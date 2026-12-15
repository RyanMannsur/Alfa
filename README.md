# Olyra

Plataforma 2D em pixel art, feita na Godot 4.8. A guardiã Olyra atravessa quatro fases até o duelo com Malakor.

## Como abrir

1. Instale a [Godot 4.8](https://godotengine.org/).
2. Abra esta pasta como projeto.
3. Rode a cena principal `scenes/main/MainMenu.tscn`.

**JOGAR** começa na Fase 1 e segue a campanha até o duelo final.

## Controles

| Ação | PC | Celular |
| :--- | :--- | :--- |
| Mover | A / D | Botões na tela |
| Pular | Espaço | PULO |
| Ataque | J | ATK |
| Escudo | K | ESC |
| Lança de luz | L | LUZ |

Escudo e lança só ficam disponíveis no duelo final. No PC, Z e F também atacam, Q ativa o escudo e E dispara a lança.

## Fases

1. **Campos Estrelados** — despertar sem memória e o Viajante Encapuzado.
2. **Ruínas Esquecidas** — plataformas que se movem e que caem.
3. **Cavernas do Abismo** — espinhos e estalactites.
4. **Câmara do Altar** — duelo contra Malakor, o primeiro dos Cinco Prisioneiros.

## Duelo

- Com o escudo ativo, Olyra não toma dano de combate. Cair no abismo continua letal.
- Qualquer dano que acerta um boss devolve 1 de vida. O aviso fica na barra do boss, no topo da tela.

## Documentação

O contexto de design fica em `docs/`:

- [Resumo do GDD](docs/01_GDD_Resumo.md)
- [Arquitetura Godot](docs/02_Arquitetura_Godot.md)
- [Roadmap das fases](docs/03_Roadmap_Fases.md)
- [Lore e narrativa](docs/04_Lore_e_Narrativa.md)
