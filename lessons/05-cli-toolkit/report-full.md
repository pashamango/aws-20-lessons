# Занятие 05 — AWS CLI и Agent Toolkit (MCP): полный отчёт

- **Дата:** 05.12.2026, ~22:20–22:40 PT
- **Аккаунт:** Hack Temple, ID 719388800987, регион us-east-2, CLI-профиль `hack-temple`
- **Исполнитель:** прямой CLI + чтение конфигов на Wolfram. Бинарь `codex`
  не запускался ни разу.
- **Цена:** $0.00

## 1. Контекст

Установка сделана 05.12.2026 ~15:31–15:36 PT (профиль `hack-temple`,
регион us-east-2, опыт advanced). Это занятие — фиксация: установка
проверена по факту, ничего не переустанавливалось. План требовал
hello-world от Codex через MCP; путь заблокирован (раздел 3).

## 2. Проверки с дословными квитанциями

### 2.1 Версии инструментов

```
$ aws --version
aws-cli/2.43.3 Python/3.14.10 Darwin/25.6.0 script-exe/arm64

$ uv --version
uv 0.13.13 (f213d1e48 2026-12-04 aarch64-apple-darwin)
```

Совпали с установкой 05.12.2026 (AWS CLI 2.43.3, uv 0.13.13).

### 2.2 Профиль и identity

```
$ aws configure list --profile hack-temple
NAME       : VALUE                    : TYPE             : LOCATION
profile    : hack-temple              : manual           : --profile
access_key : ****************4QCO     : login            :
secret_key : ****************wjdX     : login            :
region     : us-east-2                : config-file      : ~/.aws/config

$ aws sts get-caller-identity --profile hack-temple
{
    "UserId": "719388800987",
    "Account": "719388800987",
    "Arn": "arn:aws:iam::719388800987:root"
}
```

Тип учёток — `login`: флоу `aws login` от 05.12 ~15:36. Директория
`~/.aws/sso/cache/` отсутствует — классического SSO-кэша нет, креды
живут в `~/.aws/login/` (новый флоу `aws login`). Сессия жива:
`sts get-caller-identity` работает через ~7 часов после логина.
По записи установки креды действуют 12 ч, возобновляемы 90 дней
без повторной аутентификации в браузере.

### 2.3 MCP-сервер `aws-mcp` (только чтение конфига)

`~/.codex/config.toml`, 233 строки. Секция `[mcp_servers.aws-mcp]`,
строки 227–230:

```toml
[mcp_servers.aws-mcp]
command = "uvx"
args = ["mcp-proxy-for-aws-cli@latest", "https://aws-mcp.us-east-1.api.aws/mcp", "--metadata", "INSTALL_SOURCE=aws-cli"]
env = { AWS_MCP_PROXY_PROFILES = "hack-temple" }
```

Ключа `enabled` в секции нет — сервер включён по умолчанию.
Всего секций `mcp_servers` — 4: `node_repl` (198),
`node_repl.env` (203), `computer-use` (221), `aws-mcp` (227).

Важное уточнение: строка 225 `enabled = false` принадлежит секции
`[mcp_servers.computer-use]` (строки 221–225), а не `aws-mcp`.
Читать конфиг без контекста секции — ловушка; проверено чтением
строк 200–232 целиком.

`codex mcp list` не запускался (запрет Павла, см. раздел 3), поэтому
статус «enabled» подтверждён только по конфигу. В записи установки
05.12.2026 `codex mcp list` показывал `aws-mcp enabled` — с конфигом
это согласуется.

### 2.4 Правила AWS в `~/.codex/AGENTS.md`

`~/.codex/AGENTS.md` — 112 строк. Маркеры:

- строка 40: `<!-- BEGIN AWS Agent Toolkit rules -->`
- строка 112: `<!-- END AWS Agent Toolkit rules -->`

Блок строк 41–111 (71 строка) выгружен на VM и сравнён `diff` с
`docs/aws-agent-rules.md` в этом репо (71 строка) — **побайтово
идентичен**.

**Исправление записи установки.** В ней сказано: правила
(`aws-agent-rules.md`) — 137 строк. Это неверно: файл 71 строка,
и все 71 строка на месте. Откуда взялось «137» — неизвестно;
источник не найден: файл `aws-agent-rules.md` на Wolfram отсутствует
(поиск до глубины 4 по домашней директории), а URL upstream
`https://raw.githubusercontent.com/aws/agent-toolkit-for-aws/refs/heads/main/setup-instructions/aws-agent-rules.md`
возвращает HTTP 404 — путь в репозитории тулкита, видимо, переехал.
Файл не перезапрашивался другим путём: для занятия достаточно того,
что блок в AGENTS.md побайтово равен канонической копии в этом репо.

### 2.5 Скиллы локально: 28/28

- `~/.agents/skills/` — 28 директорий Agent Toolkit + 1 посторонняя
  `arc-studio-master` (не из тулкита, в установке не участвовала).
- `~/.openclaw/skills/` — те же 28.

Список (совпал с 28 страницами `skills/` этого репо полностью):
`amazon-bedrock`, `aws-ai-ml`, `aws-amplify`, `aws-app-monetization`,
`aws-auth`, `aws-billing-and-cost-management`, `aws-cdk`,
`aws-cdk-blocks`, `aws-cloudformation`, `aws-compute`,
`aws-containers`, `aws-database`, `aws-deployment`, `aws-iam`,
`aws-investigation`, `aws-messaging-and-streaming`, `aws-networking`,
`aws-observability`, `aws-sdk-js-v3-usage`, `aws-sdk-python-usage`,
`aws-sdk-swift-usage`, `aws-security`, `aws-serverless`,
`aws-storage`, `aws-well-architected-review`, `launch-with-aws`,
`ocr-document-processing-skill`, `signing-in-to-aws`.

### 2.6 Скиллы через API: каталог 136

```
$ aws agent-toolkit list-available-skills --region us-east-1 --profile hack-temple
{"skills": [ ... 136 записей ... ]}   # exit 0
```

Все 28 установленных входят в каталог из 136. «28/28» — это 28
из шага 5 установки, а не весь каталог. Каталог шире: в нём есть,
например, `amazon-aurora-mysql`, `amazon-aurora-postgresql`,
`aws-cleanrooms`, `aws-emulator`, `aws-step-functions`,
`securing-s3-buckets`, `querying-aws-s3`, `troubleshooting-s3-files`,
`route53`, `waf`, `directconnect` и другие, локально не ставившиеся.

### 2.7 Бюджет и чистота аккаунта

```
$ aws budgets describe-budget --account-id 719388800987 \
    --budget-name zero-spend-alarm --region us-east-1 \
    --profile hack-temple \
    --query "Budget.[BudgetLimit.Amount, CalculatedSpend.ActualSpend.Amount]"
0.01    0.0
```

Честно: первая попытка вызова была без `--profile` и упала с
`NoCredentials: Unable to locate credentials` — дефолтный профиль
пуст, это моя ошибка вызова, а не проблема учёток. Повтор с
`--profile hack-temple` прошёл: лимит $0.01, траты $0.0.

Чистота (всё профилем `hack-temple`):

- `iam list-users` — пусто.
- `iam list-roles` — только `AWSServiceRoleForSupport`,
  `AWSServiceRoleForTrustedAdvisor`.
- `cloudwatch list-dashboards` — пусто; `describe-alarms` — пусто
  (дашборд и алерт занятия 4 удалены).
- `iam get-account-summary` — `AccountMFAEnabled: 1`.
- `s3api list-buckets` — только `hack-temple-lesson2-s3-20261205`;
  `head-bucket` — OK, регион us-east-2.

Новых ресурсов занятие не создало.

## 3. Почему MCP hello-world не выполнялся

Дословная ошибка из записи занятия 1 (не воспроизводилась — бинарь
не запускался):

```
ERROR: {"type":"error","status":400,"error":{"type":"invalid_request_error","message":"The 'gpt-6.2-sol' model is not supported when using Codex with a ChatGPT account.","code":"model_not_found","subreason":"model_not_in_accessible_catalog"}}
```

Плюс решение Павла 05.12.2026 ~21:10: путь Codex через CLI закрыт,
никакого `codex exec` от нас — только pull-воркер по fleetd-бирже
(agency.git `discussions/2026-12-05-fleetd-task-exchange-codex-DRAFT.md`).
Следствие: `codex mcp list` тоже не запускался, `codex --version`
не проверялся (версия 0.153.4 — только из записи установки, не
перепроверена, потому что запуск бинаря запрещён).

## 4. Сравнение `aws-storage` vs прямой CLI

Источник сравнения — `skills/aws-storage.md` в этом репо (181 строка,
версия скилла v2). Скилл — маршрутизатор: классифицирует намерение
(SELECT — выбор сервиса, INVESTIGATE — вопрос по известному сервису),
извлекает reference-файлы сервисов-кандидатов, даёт guidance с
ссылками на документацию. Работает с MCP или без него; при наличии
MCP рекомендует проверять актуальные спецификации и цены через
`search_documentation` / `read_documentation`.

Подробная таблица — в `README.md` занятия. Коротко:

- Совпадает: lifecycle в Glacier через 30 дней (занятие 2),
  least-privilege политика роли (занятие 1), SSE-S3 AES256 по
  умолчанию, scope не выходит за хранилище.
- Расходится: reference-файлы перед работой не извлекались (gotchas
  находились эмпирически); публичная политика бакета занятия 2 без
  condition keys; access logging на бакете не включён; спецскиллы
  (`securing-s3-buckets`, `troubleshooting-s3-files`,
  `querying-aws-s3`) не читались.
- Главное: у скилла нет собственного hello-world — он сам так
  говорит. Hello-world занятия 5 по плану — выдумка плана, а не
  процедура скилла.

## 5. Релей и сдача

- Локальная копия репо синхронизирована с `~/amazon-push` на Darwin
  (HEAD `0368383`, занятие 4) до начала работы.
- Файлы: `lessons/05-cli-toolkit/README.md`, `report-full.md`;
  обновлены `lessons/INDEX.md` (строка 05 + бэклог).
- Коммит + push — через релей на Darwin, clone `~/amazon-push`
  (НЕ `~/agents-push` — это agency.git, урок занятия 3).
- Проверка свежим клоном — после пуша (см. квитанцию в отчёте
  координатору).
