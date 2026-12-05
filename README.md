# S.T.A.L.K.E.R.: Clear Sky — ART & Avatars (`tentacle.pink`)

Официальный арт-репозиторий для проекта **STALKER HARDMATCH · sunny zone** (`https://tentacle.pink`): аватары КПК, баннеры карточек игроков, фоны и графические ассеты для сайта и личных кабинетов.

> **Как заказать аватарку, фон или арт для сайта?**
> Перейдите во вкладку **[Issues → New issue](../../issues/new/choose)** и выберите нужный шаблон запроса.

---

## Правила и арт-стандарт (Art Direction — см. [`references/README.md`](references/README.md))

- **Только тематический контент**: все аватары и арты создаются **исключительно на основе реальных игровых скриншотов S.T.A.L.K.E.R.: Чистое Небо** (бережный ремастер с 1-в-1 сохранением экипировки, позы и локации).
- **Анти-пафос (по референсам FE Lead в PR #1 / Issue #2)**: спокойный полевой свет Зоны вместо эпичных кино-постеров, Выбросов и гипер-HDR; **без вшитых рамок, уголков и логотипов** (интерфейс КПК обрамляет портрет сам).
- **Пары `АРТ / ИГРА` (1-в-1)**: для личного профиля КПК выдаём пару одного и того же кадра (`*_game.jpg` — чистый исходник без HUD, `*_art.jpg` — спокойный ремастер той же позы и локации).
- **Технические требования `tentacle.pink`**:
  - **Карточка / профиль КПК**: горизонтальный прямоугольник **`4:3`** (`640×480` / `800×600`, без вшитых рамок, с запасом над головой под `object-fit: cover` и квадратные миниатюры `64×64`), `JPG / PNG / WebP`, **до 2 МБ**.
  - **Баннер / фон страницы**: `16:9` (`1920×1080`), спокойная атмосфера Зоны, свободные зоны под текст.

---

## Готовые паки

### `Tentacle` — Снайпер у костра (КПК-рамка `sunny zone`)
| Превью | Файл | Формат |
| :---: | :--- | :--- |
| <img src="Tentacle/tentacle_sniper_pda_avatar.png" width="180" /> | `Tentacle/tentacle_sniper_pda_avatar.png` | `512×512` PNG, КПК-рамка |

### `Крош[MISERY]` — Булат с зелёными нарукавниками
| Ремастер | Выброс | Силуэт | Концепт-арт | Баннер 16:9 |
| :---: | :---: | :---: | :---: | :---: |
| <img src="Krosh_MISERY/01_avatar_remaster_watchtower.jpg" width="150" /> | <img src="Krosh_MISERY/02_avatar_emission_storm.jpg" width="150" /> | <img src="Krosh_MISERY/03_avatar_silhouette_dusk.jpg" width="150" /> | <img src="Krosh_MISERY/04_avatar_concept_art.jpg" width="150" /> | <img src="Krosh_MISERY/05_banner_player_card_wide.jpg" width="220" /> |

### `Patron` — Оранжевый экзоскелет
| Ремастер у костра | Крупный портрет | Концепт-арт |
| :---: | :---: | :---: |
| <img src="Patron/01_avatar_campfire_remaster.jpg" width="180" /> | <img src="Patron/02_avatar_portrait_closeup.jpg" width="180" /> | <img src="Patron/03_avatar_concept_art.jpg" width="180" /> |

### `Гинеколог` — Костюм «Чистого Неба»
| Ремастер у костра | Крупный портрет ЧН | Концепт-арт |
| :---: | :---: | :---: |
| <img src="Ginecolog/01_avatar_campfire_remaster.jpg" width="180" /> | <img src="Ginecolog/02_avatar_portrait_closeup.jpg" width="180" /> | <img src="Ginecolog/03_avatar_concept_art.jpg" width="180" /> |

---

## Структура репозитория

```text
ART_and_Avatars/
├── .github/ISSUE_TEMPLATE/   # Шаблоны заявок на аватары, фоны и арты
├── Tentacle/                 # Аватары для Tentacle
├── Krosh_MISERY/             # Аватары и баннер для Крош[MISERY]
├── Patron/                   # Аватары для Patron
├── Ginecolog/                # Аватары для Гинеколог
└── README.md
```
