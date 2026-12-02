# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [4.3.0] - 02.12.2026

Created:

* обновление с главной ветки 3.50.0 -> 4.3.0 (upstream v4.3.0);
* `yarn build:docker:single:my <version>` теперь требует версию: она пишется в `lerna.json` и используется как тег образа;
* при любом сбое в `scripts/build-single-image.sh` (включая docker build) сборка завершается с ошибкой.

Fixed:

* LiteLLM Postgres инициализируется с кодировкой UTF8 (`initdb --encoding=UTF8`): устранён crash-loop LiteLLM на базах SQL_ASCII (BerriAI/litellm#52247);
* LiteLLM запускается через обёртку `start-litellm.sh` без pm2-переменных `NODE_CHANNEL_FD`/`NODE_CHANNEL_SERIALIZATION_MODE`: устранён crash-loop Prisma CLI (libuv assertion `uv__io_poll` в дочернем node);
* удалены русская локализация (`budibase-locales`, `DEFAULT_LOCALE`) и Filer API (`/api/filer/*`);
* исправлены ошибки типизации после мёрджа: elasticsearch `_include2source`, `supportEmail`/`friendMode` в environment store, `i18n` в license.ts.

## [3.34.11] - 30.03.2025

Created:

* Увеличен таймаут запросов до 300 секунд

## [3.21.1] - 21.10.2025

Created:

* добавлена переменная `ONLINE_MODE=true`, которая позволяет отображать шаблоны

## [3.20.11] - 10.10.2025

Fixed:

* обновлена сборка образа: процесс унифицирован;
* уменьшен размер образа до 2 Гб.

## [3.12.8] - 09.06.2025

Fixed:

* обновление с главной ветки 3.11.2 -> 3.12.8;
* при смене пароля указывается реальная требуемая длина, а не 12 символов по умолчанию;
* в `.vscode/launch.json` добавлен свойства для указания версии `node` по умолчанию при запуске.

## [3.11.2] - 24.05.2025

Created:

* обновление с главной ветки 3.9.5 -> 3.11.2;
* добавлена возможность вывода версии на странице авторизации;

## [3.9.5a - 3.9.5b] - 24.05.2025

Fixed:

* исправлена ошибка в выводом дружественого наименования приложения;
* добавлено новое поле в карточки пользователя - Description.

## [3.9.5] - 30.04.2025

Created:

* обновление с главной ветки 3.7.2 -> 3.9.5

Fixed:

* удалён submodule budibase-locals;
* в скрипт `build-single-image-undeground.sh`;

## [3.7.2] - 28.03.2025

Created:

* обновление с главной ветки 3.5.3 -> 3.7.2

## [3.5.3] - 12.03.2025

Created:

* обновление с главной ветки 3.4.5 -> 3.5.3

Fixed

* исправлен скрипт по загрузке и установке `minio` (добавлена локальная загрука)

## [3.2.13] - 28.11.2024

- исправлена ошибка `Refused to execute inline script because it violates the following Content Security Policy directive: "script-src 'self' 'unsafe-eval'`;
- обновление с главной ветки 2.33.2 -> 3.2.13

## [2.33.2]

Created:

- добавлена возможность для EmbeddedMap указывать цвет меток на карте: red, green, blue, fiolet;
- добавлено событие нажатия на изображение: onclick
- обновление с главной ветки 2.31.11 -> 2.33.2

## [2.31.6.0] - 05.09.2024

Created:

- добавлена возможность установки ширины для sidepanel.
- обновление с главной ветки 2.30.3 -> 2.31.6

## [2.30.3.0] - 15.08.2024

Created:

- создан API для авторизации внешних сервисов;
- добавлена настройка для указания почты технической поддержки;
- добавлена настройка скрывающая дружественную активацию;
- получены обновления 2.29.22 -> 2.30.3;

Fixed:

- скрыта информации об обновлении, если enterprise план;

## [2.29.22.0] - 22.07.2024

Created:

- добавлена возможность выбора группы для "Conditions" (только для Enterprise лицензии).

## [0.1.0] - 14.06.2024

Created:

- Создана собственная команда для сборки образа `single-undeground`
