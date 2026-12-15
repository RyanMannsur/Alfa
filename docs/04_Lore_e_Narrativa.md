---
tags:
  - lore
  - narrativa
  - fantasia-sombria
  - olyra
status: historia-arco-1-completo
---

# 04 — Lore e Narrativa (Fantasia Sombria)

> [!INFO] Premissa Central
> Em **Olyra**, um jogo de **Fantasia Sombria** (inspirado em *Hollow Knight* e *Castlevania*), a protagonista **Olyra** — uma guardiã poderosa que dormiu por séculos — acorda sem memória com uma adaga cerimonial e uma marca ardendo no peito. Sem ela, os prisioneiros antigos não conseguem quebrar os Faróis; aproveitando-se da amnésia dela, **Malakor** (o primeiro dos Cinco Prisioneiros) se disfarça de guia para fazê-la abrir seus selos.
>
> **Identidade nos Diálogos:** Embora o título do jogo já seja **Olyra**, nos diálogos da Fase 1 o nome dela aparece como **`???`**, pois ela ainda não lembra quem é — o nome verdadeiro será revelado gradualmente em fases futuras.

---

## 1. Regras do Mundo e Motivação do Vilão

- **A Regra dos Selos:** Os Faróis (portais azuis) foram forjados com a essência da linhagem da protagonista. O vilão não consegue quebrá-los sozinho; apenas a presença dela autoriza a abertura de cada selo.
- **Por que ele se disfarça:** Preso no altar mais profundo, o vilão projeta ecos fracos ao lado dos portais (o *Viajante Encapuzado* na Fase 1, outros disfarces nas próximas fases) fingindo ser aliado.
- **A Verdade sobre os Inimigos:** Os *Blood Monsters* e *Demons* não servem ao vilão — são antigos guardiões da prisão corrompidos pelo tempo tentando impedir que a Chave alcance os portais.
- **As 3 Iscas de Manipulação:**
  1. **Urgência no corpo:** Ele afirma que a marca no peito vai transformá-la em fera se ela não cruzar os portais para se "purificar".
  2. **Alívio falso:** Ao abrir cada portal, a dor realmente diminui (porque o selo drena energia para longe dela e solta uma corrente do vilão).
  3. **Inversão de culpa (Fase 2+):** Ele faz a protagonista acreditar que os antigos guardiões a traíram e a prenderam ali.

---

## 2. Estrutura em 3 Atos + Duelo Final

| Fase / Ato | Bioma | Personagem no Portal | Papel na Trama |
| :--- | :--- | :--- | :--- |
| **Fase 1 (Implementada)** | *Campos Estrelados* (`Stringstar Fields`) | **Viajante Encapuzado** (`StoryNPC`) | Desperta de um longo sono sem memória; o Viajante se passa por outro preso e aponta os Faróis como alívio para a marca. |
| **Fase 2 (Implementada)** | *As Ruínas Esquecidas* (`Final`) | **Disfarce do Vilão** (`StoryNPC` no portal) | Reconhece o símbolo de sua adaga nas estátuas antigas e nota a fúria dos guardiões perto dos portais. |
| **Fase 3 (Implementada)** | *Cavernas do Abismo* (`PixelFantasy_Caves_1.0`) | **Malakor** (`StoryNPC` no 3º portal) | Ao ver seu nome no 3º Farol, Olyra lembra que selou a prisão; **Malakor** (1º dos Cinco) revela que ela dormiu por séculos. |
| **Fase 4 — Duelo Final (Implementada)** | *Câmara do Altar* | **Boss: Malakor** (`PrisonerBoss`) | Duelo direto contra Malakor. O Escudo do Selo a deixa imune enquanto brilha. Qualquer dano num prisioneiro (grupo `boss`) devolve 1 de vida; a regra fica na barra do boss, fora dos diálogos. Ao ser selado, Malakor revela que outros quatro já sentiram os Faróis caírem. |

---

## 3. Eventos Implementados na Fase 1

1. **Abertura (`_on_level_intro` em `Level_01.gd`):**
   - A protagonista inicia **deitada no chão** (`Player.set_lying_down(true)`), desperta com 2 falas sobre a perda de memória e a marca queimando no peito, e então se levanta (`Player.stand_up()`) antes de liberar os controles.
2. **Encerramento no Portal (`_before_level_complete` em `Level_01.gd`):**
   - Ao alcançar o Farol azul, encontra o **Viajante Encapuzado** (`assets/sprites/npcs/hooded_guide_idle.png`, `4,73 KB`), que solta as primeiras meias-verdades de suspense e avisa que vai *"logo atrás"* antes de exibir a tela de conclusão da Demo.

---

## 4. Referências Cruzadas

- [[01_GDD_Resumo]] — Pilares e escopo da Fase 1.
- [[02_Arquitetura_Godot]] — Estrutura técnica (`DialogueUI`, `StoryNPC`, hooks de `BaseLevel`).
- [[03_Roadmap_Fases]] — Cronograma e log de entregas.
