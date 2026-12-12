# Сборка форка WordCraft

Этот форк не хранит свою копию кода WordCraft. Сборка берёт свежий `main` оригинала
(`storytold/wordcraft`), накладывает патчи из [`patches/`](patches) по порядку имён и упаковывает
форк как **отдельную программу** `wordcraft-fork` ([`packaging/`](packaging)).

**Основная сборка — локальная.** Каждый день на ПК её запускает таймер systemd
`wordcraft-fork-update.timer`: скрипт `~/.local/bin/wordcraft-fork-update` берёт патчи из этого
репозитория, собирает форк и ставит его в домашнюю папку (`~/.local`), без root. Если ни upstream,
ни патчи не изменились, сборка пропускается. Журнал: `journalctl --user -u wordcraft-fork-update`;
вручную: `wordcraft-fork-update` (или `--force`, чтобы пересобрать без изменений).

**Сборка на GitHub** ([`.github/workflows/fork-build.yml`](../.github/workflows/fork-build.yml))
больше не запускается по расписанию. Она запускается при пуше в `main`, который меняет `fork/`,
и вручную: **Actions → Fork build → Run workflow** (галочка **force** пересобирает даже без
изменений). Она публикует `.deb` и `.tar.gz` как релиз `vX.Y.Z-beta.ГГГГММДД.N` и удаляет релизы
старше десяти последних.

## Отдельная программа рядом с официальным WordCraft

Форк ставится под собственными именами:

| | Официальный WordCraft | Форк |
|---|---|---|
| Пакет | `wordcraft` | `wordcraft-fork` |
| Команды | `wordcraft`, `wordcraft-cli` | `wordcraft-fork`, `wordcraft-fork-cli` |
| Ярлык в меню | WordCraft | WordCraft (форк) |
| Окно и иконка | `ai.storyteller.wordcraft` | `ai.storyteller.wordcraft-fork` |
| Обновления | ArtCraft Launcher | релизы этого форка |

Поэтому оба пакета ставятся одновременно, а ArtCraft Launcher не принимает форк за свой WordCraft
и не предлагает его «обновить». Настройки в `~/.config/wordcraft` у обеих программ общие.

## Патчи

| Файл | Что делает |
|---|---|
| `0001-linux-hide-app-title-bar.patch` | На Linux убирает собственную полосу заголовка приложения (AutoSave, панель быстрого доступа, название, поиск, аккаунт). Остаётся только заголовок окна от системы. |
| `0002-remove-comments-editing-share-buttons.patch` | Убирает кнопки «Примечания», «Редактирование» и «Поделиться» справа от вкладок ленты. |
| `0003-updates-from-fork-releases.patch` | «Проверить обновления» внутри программы смотрит релизы этого форка и ищет пакет `wordcraft-fork`, а не официальный WordCraft. |
| `0004-fork-window-id.patch` | Свой идентификатор окна `ai.storyteller.wordcraft-fork`: GNOME показывает форк отдельной иконкой со своим ярлыком. |

Новый патч: внесите правку в чистый upstream `main` и сохраните её через
`git diff > fork/patches/0005-описание.patch`.

Если upstream изменил код так, что патч больше не накладывается, сборка падает с ошибкой
«Patch no longer applies», и GitHub присылает письмо. Тогда патч нужно пересоздать на свежем `main`.

## Как получать сборки

- Установка на Ubuntu: `sudo apt install ./wordcraft-fork-<версия>-linux-x86_64.deb` из последнего релиза.
- Уведомления о новых сборках: **Watch → Custom → Releases** на странице форка.
- В самом форке: **Справка → Проверить обновления** предложит следующую сборку форка.
- Официальный WordCraft можно ставить и обновлять через ArtCraft Launcher как обычно, форк это не затронет.
