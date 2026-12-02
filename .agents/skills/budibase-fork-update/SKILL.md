---
name: budibase-fork-update
description: Обновление форка Budibase (akrasnov87/budibase) с оригинала (upstream = Budibase/budibase). Использовать при git pull/merge upstream/master, при разрешении конфликтов после обновления, после merge — для проверки, что фирменные фичи форка не потеряны, и для post-merge ритуала (версионирование, CHANGELOG, сборка образа, smoke-тесты).
---

# Budibase Fork Update

Форк `akrasnov87/budibase` на базе Budibase **v4.3.0** со своими доработками.
Remotes: `origin` = github.com/akrasnov87/budibase, `upstream` = github.com/Budibase/budibase.

Цель скилла: не потерять фирменные изменения при обновлении с upstream и корректно завершить merge.

## 1. Фирменные изменения форка (сохранять при каждом merge)

Маркеры в столбце «grep» — строки, которые обязаны оставаться в коде после любого merge.

| # | Фича | Файлы | grep-маркеры |
|---|------|-------|--------------|
| A | **Elasticsearch `_include2source`** — доп. поля (напр. `_id`) в результате запроса | `server/src/integrations/elasticsearch.ts` | `_include2source` |
| B | **Расширенный login** — тело запроса `permissionInfo=true` → ответ `username, status, _id, groups[], apiKey` | `worker/src/api/controllers/global/auth.ts`, `worker/src/api/routes/global/auth.ts`, `types/src/api/web/auth.ts` | `permissionInfo`, `getGroups` |
| C | **Offline-активация лицензии** — `GET /api/global/license/offline/activate` | `worker/src/api/controllers/global/license.ts`, `worker/src/api/routes/global/license.ts`, `types/src/api/web/global/license.ts`, `builder/src/settings/pages/upgrade.svelte` | `getOfflineLicenseActivate`, `offline/activate` |
| D | **Группы в builder** — binding `Group.<name>`, `user.groups`, поле `description` у пользователя | `builder/src/stores/builder/groups.ts`, `builder/src/dataBinding.ts`, `builder/src/stores/builder/index.ts`, `server/src/constants/index.ts` (USERS_TABLE_SCHEMA) | `getGroupBindings`, `groupsEnabled` |
| E | **Компоненты client** — Image: `title`+`onClick`; Map: `markerType`; SidePanel: `containerWidthPanel` | `client/manifest.json`, `client/src/components/app/Image.svelte`, `EmbeddedMap.svelte`, `SidePanel.svelte`, `client/src/stores/sidePanel.js` | `markerType`, `containerWidthPanel` |
| F | **Nginx** — таймауты 300s (proxy read/connect/send, client_header/body, keepalive), повышенный rate-limit | `hosting/single/nginx/nginx-default-site.conf` | `proxy_read_timeout 300s` |
| G | **Docker single-image** — aliyun pypi-зеркало для prisma, minio 2022 из `scripts/resources/minio`, `EXPOSE 9001`, ca-certificates+git | `hosting/single/Dockerfile` | `mirrors.aliyun.com`, `EXPOSE 80 9001` |
| H | **Сборка образа / версионирование** — `build:docker:single:my <version>` (версия обязательна, пишется в lerna.json) | `scripts/build-single-image.sh`, `scripts/clear.sh`, `scripts/getPackageVersion.sh`, `change-version.js`, root `package.json` | `--my` |
| I | **Worker env** — `FRIEND_MODE`, `SUPPORT_EMAIL` | `worker/src/environment.ts`, `worker/src/api/controllers/system/environment.ts`, `types/src/api/web/system/environment.ts` | `FRIEND_MODE`, `SUPPORT_EMAIL` |
| J | **Tooling** — pre-push выключен (lint + git-lfs закомментированы), `.yarnrc.yml` (nodeLinker: node-modules, enableScripts), `.gitignore`/`.dockerignore` расширены, RU-CHANGELOG, README | `.husky/pre-push`, `.yarnrc.yml`, `.gitignore`, `.dockerignore`, `CHANGELOG.md` | `#git lfs pre-push` |

Удалённые фичи (больше в форке нет, при merge не восстанавливать):
- **RU-локализация** (`packages/budibase-locales`, `initJSLocales`/`initSvelteLocales`, `DEFAULT_LOCALE`, COPY locales в Dockerfile) — удалена.
- **Filer API** (`server/.../api/controllers/filer.ts`, `api/routes/filer.ts`, `frontend-core/src/api/filer.js`, `EXPLORER_DIR`) — удалён.

Детали, которые легко потерять:
- `worker/src/api/controllers/global/auth.ts`: `// bt-ignore` комментарии на `events.auth.login(...)` — намеренные, не удалять.
- `backend-core/src/logging/pino/logger.ts`: `pinoInstance: any` — намеренное ослабление типа.
- `lerna.json`: `"version": "<фиксированная версия>"` (в upstream — `"independent"`); версия образа определяется явно командой сборки (раздел 6).
- `server/src/api/routes/dev.ts`: `/api/dev/version` намеренно переведён в `publicRoutes` (версию читает login-страница без авторизации).
- `server/src/integrations/elasticsearch.ts`: декларация `let include2source: any = (json["_include2source"] || []).slice()` + `delete json["_include2source"]` в `read()` — при merge-конфликте легко теряется (уже терялась при merge v4.3.0), без неё `yarn check:types` падает.
- `.dockerignore`: строка `!.node_modules` — не относится к локализации, оставлять.

## 2. Зоны конфликтов (порядок риска при merge)

Upstream активно правит эти файлы; форк-правки в них сидят прямо:

1. `packages/worker/src/api/controllers/global/auth.ts` — login/SSO-callback'ы правятся часто.
2. `packages/worker/src/api/controllers/global/license.ts` — offline licensing развивается.
3. `packages/server/src/integrations/elasticsearch.ts` — upstream рефакторил `read()` (getClient); форк-декларация `_include2source` теряется при конфликте.
4. `packages/server/src/index.ts`, `packages/worker/src/index.ts` — bootstrap-код.
5. `packages/server/src/environment.ts`, `packages/worker/src/environment.ts` — добавление env-переменных в upstream.
6. `hosting/single/Dockerfile`, `hosting/single/nginx/nginx-default-site.conf`, `hosting/single/runner.sh` — infra.
7. `packages/client/manifest.json` — большой JSON, частые правки компонентов.
8. `packages/builder/src/dataBinding.ts`, `packages/builder/src/stores/builder/index.ts`.
9. `packages/server/src/constants/index.ts` (USERS_TABLE_SCHEMA).
10. `packages/types/src/**` (auth, license, environment, user) и производные от них объекты — напр. initialState в `packages/client/src/stores/environment.ts`: при добавлении полей в `GetEnvironmentResponse` их надо добавить и туда.
11. `yarn.lock`, `package.json` — почти всегда конфликтуют.
12. `CHANGELOG.md`, `README.md` — upstream не ведёт RU-CHANGELOG, но файл общий.
13. `lerna.json` — upstream возвращает `"independent"`, в форке фиксированная версия.

Безопасные (новые файлы форка, upstream их не знает): `groups.ts`, `clear.sh`, `getPackageVersion.sh`, `change-version.js`, `.yarnrc.yml`.

## 3. Алгоритм обновления с upstream

```bash
# 0. Индекс должен быть чистым: закоммитить или откатить висящий merge
git status --short
test -f .git/MERGE_HEAD && git merge --abort   # если висящий merge не нужен

# 1. Взять свежий upstream
git fetch upstream
git log --oneline HEAD..upstream/master | wc -l   # сколько вливается

# 2. Merge (не pull! pull на origin тянет лишнее)
git merge upstream/master

# 3. Конфликты: разрешать по правилам раздела 4

# 4. Зависимости
yarn install

# 5. Сборка и типы
yarn build
yarn check:types

# 6. Тесты ключевых пакетов
cd packages/server && yarn test
cd ../../packages/backend-core && yarn test

# 7. Коммитить merge, затем post-merge ритуал (раздел 6)
```

Важно: merge upstream — это **merge, не rebase** (история форка содержит множество `Merge tag 'v3.x'`). Не переименовывать merge-коммит в rebase-цепочку.

## 4. Правила разрешения конфликтов

Принцип: **базу брать от upstream, поверх накладывать форк-маркеры из раздела 1**.

По конкретным файлам:

- **`worker/.../global/auth.ts`**: сохранить (1) `const permissionInfo = ctx.request.body.permissionInfo`, (2) fetch групп через `userSdk.db.getGroups(dbUser?.userGroups)`, (3) ветку `if(permissionInfo == 'true')` с `generateDevInfoID`/`tenancy.getGlobalDB()`/`devInfo.apiKey`, (4) `// bt-ignore` на `events.auth.login`. Новое тело логина upstream — вставлять в ветку `else`.
- **`worker/.../global/license.ts`**: сохранить `getOfflineLicenseActivate` + импорты `jwa`/`crypto` вверху + `GetOfflineActivateResponse` в импортах типов. Текст `readme` — обычная строка (i18n в форке больше не используется).
- **`environment.ts` (server/worker)**: в worker сохранить `FRIEND_MODE`, `SUPPORT_EMAIL` — добавлять рядом, не трогая новые переменные upstream. В server форк-переменных нет.
- **`hosting/single/nginx/nginx-default-site.conf`**: таймауты **300s** (не 120s/60), повышенный rate-limit; остальное — upstream.
- **`hosting/single/Dockerfile`**: aliyun-зеркало в `pip install`, `COPY scripts/resources/minio`, `EXPOSE 80 9001`, `ca-certificates ... git` в apt-get, `yarn install` до `--production --frozen-lockfile`.
- **`client/manifest.json`**: в Image — `title`+`onClick`, в Map — `markerType`, в SidePanel — `containerWidthPanel`; JSON-структуру upstream не ломать.
- **`builder/dataBinding.ts`**: `getGroupBindings()` в `getBindableProperties` + `schema["groups"]` в `getUserBindings` (защита `licensing.groupsEnabled`).
- **`builder/stores/builder/index.ts`**: экспорт `groups` + `groups.fetch()` в `refreshBuilderData`.
- **`server/constants/index.ts`**: поле `description` в `USERS_TABLE_SCHEMA`.
- **`types/**`**: `permissionInfo` в `LoginRequest`, `GetOfflineActivateResponse`, `supportEmail`/`friendMode` в `GetEnvironmentResponse`, `UserStatus` в user — мерджить объявления, не заменяя целиком.
- **`yarn.lock` / `package.json`**: после merge всегда `yarn install` (пересоздаёт lock). Не вручную смешивать lock-файлы. Версии devDependencies upstream (svelte/eslint/jest) — брать upstream'овские; fork не пинит их отдельно. `i18n` в worker/package.json — сохранять.
- **`lerna.json`**: при конфликте оставить форк-структуру с фиксированной версией (не `"independent"`); конкретное значение версии задаёт команда сборки.
- **`CHANGELOG.md`**: верх — RU-записи форка, ниже — upstream'овский; при конфликте склеивать обе части.
- **`.husky/pre-push`**: если upstream «вернул» lint/lfs — в форке оставлять закомментированный (раздел 1, J). Не «чинить».

## 5. Чек-лист верификации после merge

Прогнать; каждый grep обязан что-то найти:

```bash
cd <repo>
grep -rn "_include2source" packages/server/src/integrations/elasticsearch.ts
grep -rn "permissionInfo" packages/worker/src/api/controllers/global/auth.ts packages/worker/src/api/routes/global/auth.ts packages/types/src/api/web/auth.ts
grep -rn "getOfflineLicenseActivate" packages/worker/src/api/controllers/global/license.ts packages/worker/src/api/routes/global/license.ts
grep -rn "getGroupBindings" packages/builder/src/dataBinding.ts
grep -n "proxy_read_timeout 300s" hosting/single/nginx/nginx-default-site.conf
grep -n "EXPOSE 80 9001" hosting/single/Dockerfile
grep -n "mirrors.aliyun.com" hosting/single/Dockerfile
grep -rn "FRIEND_MODE\|SUPPORT_EMAIL" packages/worker/src/environment.ts
grep -n "markerType\|containerWidthPanel" packages/client/manifest.json
grep -n "friendMode" packages/client/src/stores/environment.ts
grep -n '"--my"' package.json
test -f scripts/clear.sh && test -f change-version.js && test -f .yarnrc.yml
# удалённые фичи не должны возвращаться:
! grep -rn "budibase-locales\|initJSLocales\|EXPLORER_DIR" packages/*/src hosting 2>/dev/null | grep -v node_modules
```

Smoke-тесты (после `yarn dev`, логин `local@budibase.com` / `cheekychuckles`):
1. `POST /api/global/auth/default/login` с `{"permissionInfo": "true"}` → в ответе `groups`, `apiKey`, `_id`.
2. `GET /api/global/license/offline/activate` → 200.
3. Interфейс builder: Settings → Users (поле description), data binding категории `Group`.

## 6. Post-merge ритуал форка

1. Сборка образа — **версия обязательно передаётся в команде**, она же пишется в `lerna.json`:
   ```bash
   yarn build:docker:single:my <version>    # например: yarn build:docker:single:my 4.3.1
   ```
   Без версии скрипт падает с `Version is required`. `lerna.json` — источник версии для тега `akrasnov87/budibase:<version>` и `BUDIBASE_VERSION` в образе.
   `yarn build:docker:single` (без аргументов) — локальная dev-сборка `budibase:latest` без версии.
2. Добавить запись в `CHANGELOG.md` (RU, секция Created/Fixed) с новой версией и датой.
3. Коммит: изменения `lerna.json` (от сборки) + CHANGELOG + всё остальное.
4. `git push origin master` — только после успешных шагов 4-5 раздела 3.

## 7. Подводные камни

- **Висящий merge**: в форке часто индексе лежит незакоммиченный merge upstream (staged). Перед новым `git merge upstream/master` его нужно завершить (`git commit`) или откатить (`git merge --abort`). Проверять `test -f .git/MERGE_HEAD`.
- **Upstream уходит вперёд**: merge-цель может устареть за 1-2 дня. Перед merge всегда `git fetch upstream` и сверить `git log HEAD..upstream/master`.
- **Docker**: `sudo dockerd` с fuse-overlayfs, `chmod 666 /var/run/docker.sock`; `yarn dev` поднимает стек сам (CouchDB 4005, Redis 6379, MinIO 4004, Nginx 10000).
- **Не принимать «авто-решения» IDE/lint по `.husky/pre-push`** — в форке hook намеренно выключен (lint на push тормозит, git-lfs не нужен).
- **`.yarn/install-state.gz` закоммичен** — при конфликтах по бинарным файлам брать любой вариант, `yarn install` пересоздаст.
- **Node**: версия из `.nvmrc` (v22.x), yarn 1.22.22. `yarn build` требует `NODE_OPTIONS=--max-old-space-size=4096` (уже в скриптах).
- **Тесты server**: `cd packages/server && yarn test <файл>`, для datasource-тестов можно `DATASOURCE=<имя>` из `DatabaseName` в `src/integrations/tests/utils/index.ts`.
- **Security-PR'ы форка** (VULN-144, plugin isolation, unauth init, zip-symlink, OpenAPI import) уже в upstream — если конфликт по этим местам, upstream-версия не хуже форк-овой.
