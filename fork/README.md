# Сборка форка WordCraft

Этот форк не хранит свою копию кода WordCraft. Каждый день workflow
[`.github/workflows/fork-build.yml`](../.github/workflows/fork-build.yml):

1. берёт свежий `main` оригинала (`storytold/wordcraft`);
2. накладывает патчи из [`patches/`](patches) по порядку имён;
3. собирает и упаковывает форк как **отдельную программу** `wordcraft-fork`
   ([`packaging/`](packaging)): `.deb` и `.tar.gz` для Linux x86_64;
4. публикует их как релиз этого форка `vX.Y.Z-beta.ГГГГММДД.N` и удаляет релизы старше десяти последних.

Если ни upstream, ни патчи, ни упаковка не изменились, сборка пропускается. При пуше в `main`,
который меняет `fork/` или workflow, сборка запускается сразу. Вручную её можно запустить так:
**Actions → Fork build → Run workflow**. Галочка **force** пересобирает даже без изменений.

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
