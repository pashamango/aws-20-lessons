# AWS Investigation

## Источник

- Путь исходника: `skills-src/aws-investigation/SKILL.md`
- Число строк: 75 (SKILL.md); всего в папке скилла — 6 файлов (SKILL.md, `.aws-skill-metadata`, 4 файла в `references/`)
- Версия скилла: 1 (`.aws-skill-metadata`: `{"version": "v1"}`)
- Имя скилла: `aws-investigation`

## Описание

> «Investigates what is happening in an AWS account from evidence already recorded there.»

Скилл отвечает на вопрос о том, что происходит в AWS-аккаунте, **только по уже записанным данным**. Каждое утверждение в ответе должно опираться на что-то прочитанное: развёрнутый артефакт, запись лога сервиса или результат запроса. Вывод из имён, описаний, newest stored version или взгляда одного сервиса на другой — это lead, никогда не evidence.

Дословно из Overview:

> «An investigation answers a question about what an AWS account is doing, and every claim in the answer must come from something you read: a deployed artifact, a service's own log record, or a query result. Inference from names, descriptions, the newest stored version or one service's view of another is a lead, never evidence.»

Скилл **не** предназначен:

- для захвата новых данных из работающего кода (снапшоты аргументов функции на живом сервисе, Dynamic Instrumentation — это зона `aws-observability`);
- для вопросов, на которые отвечает граф контекста CloudWatch Omni или service map Application Signals;
- для построения или изменения инфраструктуры.

## Когда применять (триггеры)

Применять, когда нужно:

- сделать триаж аларма, всплеска ошибок или failed request;
- проследить запрос через сервисы (trace a request across services);
- посчитать, разбить по категориям, извлечь или соединить (join) записи;
- прочитать deployment records вместо newest stored version: завершённые AppConfig-деплои, версия, на которую указывает алиас, текущий шаблон стека;
- пройти запрос через логи каждого сервиса (точные поля каждого слоя, уникальные failed requests в окне срабатывания аларма, граница потери события);
- ответить на вопрос из данных аккаунта: точные counts и breakdowns, покрытие запрошенного диапазона, точные фильтры и joins, правило, по которому записи failed или unmatched, дословные значения.

Таблица выбора референса из SKILL.md («Pick the reference»):

| Вопрос о | Читать |
|---|---|
| Что развёрнутая система сейчас делает, обслуживает или исполняет: live-конфигурация, feature flags, параметры, какой код работает, воспроизведение запроса кодового пути, первый data route, который заблокирован | `references/deployed-artifacts.md` |
| Запрос, аларм или инцидент, охватывающий несколько сервисов: трассировка одного запроса, подсчёт failed requests, где потерялось событие | `references/multi-service-logs.md` |
| Факты в данных аккаунта: где живут данные, точные counts и breakdowns, фильтрация, join или экспорт записей, правила failed/unmatched записей | `references/data-investigation.md` |
| Полнота находки и состоятельность root cause: поиск по всем регионам и scope, пагинация до подсчёта, покрытие диапазона дат, один entity vs вся затронутая популяция, согласованность root cause, чинит ли runbook причину, ответ на собственный вопрос пользователя | `references/completeness-and-root-cause.md` |

## Use cases

1. **Триаж аларма / всплеска ошибок / failed request** — что именно упало, сколько уникальных запросов, в окне аларма или шире.
2. **Трассировка запроса между сервисами** — caller → сервис → каждый downstream, исход каждого — из его собственных логов.
3. **Подсчёт и разбивка данных** — точные counts, breakdowns по категориям, exact aggregates из query engine.
4. **Чтение развёрнутого артефакта** — какая версия AppConfig реально live, какой код исполняет Lambda-алиас, какой шаблон реально крутит стек CloudFormation.
5. **Почему записи в exception / unmatched / failed** — поиск правил в конфигурации плюс данные.
6. **Проверка root cause** — подходит ли причина под все найденные факты, чинит ли её runbook.
7. **Извлечение и join записей** — полные строки по всем запрошенным полям, без «N/A» до попытки join.

## Процедуры и шаги

### Правила для каждого расследования (дословно, «Rules for every investigation»)

1. **Explore before you give up.** «Assume the credentials are the intended environment. Treat unfamiliar or internal terms (service nicknames, airport-code regions such as PDX = us-west-2, IAD = us-east-1) as search hints: list resources, log groups and data stores in the likely regions and search for the identifiers in the request before saying something cannot be done.»
2. **Separate evidence from inference.** Короткая provenance-заметка на каждое утверждение (`claim <- artifact, record or query`). Всё, что не прочитано, помечать как гипотезу или **UNVERIFIED** с перечислением проверенных маршрутов.
3. **Count exactly.** Агрегатные запросы в самом движке, scope — ровно то, что спрошено; уникальные сущности отдельно от сырых записей.
4. **Quote, don't paraphrase.** Идентификаторы, значения полей, коды и сообщения ошибок — ровно как выдал источник, включая `null` и пустые значения.
5. **Finish the task.** Выдать каждый запрошенный артефакт (файлы, таблицы, планы) и назвать сделанные допущения в финальном ответе.

### Процедура чтения развёрнутого артефакта (`deployed-artifacts.md`)

1. **Сначала назвать governing artifact** — то, к чему реально обращается runtime: версия, которую называет deployment record (не latest stored); конфигурация, обслуживаемая клиентам (не hosted store); исполняющий код (функция-исполнитель), а не карточка/схема/docstring; упакованный код живой версии/алиаса, а не HEAD репозитория.
2. **Получить артефакт и записать его происхождение** — provenance note: `claim <- artifact (identifier, version, timestamp)`.
3. **Явно проверить разрыв между proxy и артефактом** — если видели более новую версию, описание или спецификацию, сказать, live она, pending или только descriptive.
4. **Воспроизводить запросы дословно, не по интуиции** — скопировать из кода точный набор предикатов, сортировку и лимит; расхождение сверить до выводов.
5. **Когда маршрут заблокирован — пробовать альтернативы до вывода.** Только после провала всех маршрутов — пометить утверждение как *unverified*.
6. **Отделять staged и live.** Не выдавать undeployed-версию, черновик или descriptive-поле за живое поведение.

Ловушки proxy (дословно из таблицы):

| Proxy, к которому пришли первым | Почему это не evidence | Артефакт, который читать вместо |
|---|---|---|
| Latest hosted/stored configuration version | Создание версии не деплоит её; деплой — отдельный шаг на среду | Deployment history среды: `ConfigurationVersion` самого недавнего `COMPLETE`-деплоя или конфигурация, реально обслуживаемая клиентам |
| Repository HEAD, `$LATEST` или код ветки | Клиенты могут вызывать опубликованную версию или алиас, указывающий elsewhere | Пакет, привязанный к реально вызываемой версии или алиасу |
| Source template в репозитории | Работающий стек может отличаться | Шаблон, на котором работает стек (`GetTemplate` на стеке) |
| Description, tag, label, schema field, card, wiring definition | Descriptive, пока что-то это не enforces | Реализующий код, который читает значение и действует по нему |
| Собственный переписанный запрос («status = X») | Уже/шире предиката кода; другой порядок и лимит меняют «первый результат» и counts | Точный набор фильтров, направление сортировки и лимит кода |
| Один failed data route плюс пустой поиск по логам | Отсутствие evidence по одному маршруту — не evidence отсутствия | Другие маршруты или пометка unverified |

AWS-маршруты к governing artifact:

- **AppConfig** (control plane): `ListDeployments(ApplicationId, EnvironmentId)` — деплои в порядке убывания `DeploymentNumber`, с `ConfigurationProfileId`, `ConfigurationVersion`, `State`, `PercentageComplete`, `StartedAt`, `CompletedAt`; `GetDeployment(...)` добавляет `EventLog` и `VersionLabel`. `State`: `BAKING`, `VALIDATING`, `DEPLOYING`, `COMPLETE`, `ROLLING_BACK`, `ROLLED_BACK`, `REVERTED`. Живая версия профиля в среде — `ConfigurationVersion` самого недавнего деплоя этого профиля со `State` `COMPLETE`. `DEPLOYING`/`BAKING`/`VALIDATING` — частичный rollout: сообщить prior complete и in-flight с `PercentageComplete`. `ROLLED_BACK`/`REVERTED` — целевая версия не live, откат к предыдущему `COMPLETE`. Профиль с hosted-версиями, но без `COMPLETE`-деплоя в среде, не имеет там ничего live. Повторять по средам: история одной среды ничего не говорит о другой. Data plane: `StartConfigurationSession`, затем `GetLatestConfiguration` — конфигурация как её получают клиенты (может вернуть пустые данные, если у caller уже latest, — использовать fresh session).
- **Lambda**: клиенты обычно вызывают **алиас**, указывающий на опубликованную **версию**, опционально с весами через `RoutingConfig`. `GetFunction(FunctionName, Qualifier=<version or alias>)` возвращает конфигурацию версии и `Code.Location` — presigned URL (действителен 10 минут) на deployment package, либо `Code.ImageUri` и `ResolvedImageUri` для container images. Читать пакет за вызываемым qualifier, не за неквалифицированной функцией. `Configuration.CodeSha256` показывает, один и тот же ли код у двух версий или у версии и сборки.
- **CloudFormation**: `GetTemplate(StackName, TemplateStage=Original|Processed)` — шаблон, с которым стек создан/обновлён; `Processed` (default) — пост-трансформная форма. Работает для running-стеков и, по stack ID, для удалённых стеков до 90 дней.

Шаблон ответа (`deployed-artifacts.md`):

```text
Live behaviour (read from <artifact + identifier>): ...
Staged / pending / undeployed (read from <artifact>): ...   <- NOT live
Parameter semantics (read from implementing code at <path/function>): ...
Query reproduced verbatim from <file:line>: <predicates, order, limit> -> N rows; first row = ...
Unverified: <claim> - routes tried: <list>
```

Когда первый маршрут заблокирован — пробовать по порядку: (1) deployment/release records; (2) конфигурация как обслуживается клиентам (data-plane read path, не control-plane store); (3) шаблон работающего стека или упакованный артефакт живой версии; (4) альтернативные источники данных (реплики, экспорты, метрики, кэшированные ответы); (5) более широкие окна логов, другие лог-группы, structured-поля вместо free text. Если всё провалилось — пометить каждое зависимое заключение **UNVERIFIED** с перечислением маршрутов. Не превращать «I could not see it» в «it is silently failing».

### Процедура мультисервисного расследования (`multi-service-logs.md`)

1. **Читать логи каждого сервиса.** Найти лог-группу каждого сервиса, через который проходит запрос: caller, сервис, о котором спросили, и каждый downstream. Запрашивать каждый по timestamp или request/correlation ID; исход каждого сервиса брать из его собственных логов, никогда — из логов другого сервиса.
2. **Сообщать поля точно, по слоям.** Похожие поля на разных слоях (параметры request-context и token claims, request scopes и OAuth scopes, собственный результат авторизации сервиса и его caller) — сообщать каждое отдельно, со своим источником, дословно, включая `null`, пустые или отсутствующие значения.
3. **Считать уникальные failed requests в scope аларма.** (a) Прочитать dimensions аларма (operation, caller, endpoint, stage) и окно breach из определения и истории аларма. (b) Оставить только записи, совпадающие со всеми dimensions и попавшие в окно. (c) Сгруппировать по request/correlation ID и проследить каждый ID до финального исхода; запрос, преуспевший на retry, — не failure. (d) Сообщить число уникальных failed requests отдельно от числа сырых error-записей, сказать, что повторные записи одного ID — это retry attempts, и перечислить qualifying IDs.
4. **Ставить границу потери по событию.** Для каждого события отдельно решать, где оно потерялось: не дошло до сервиса (upstream loss) или сервис получил и передал дальше, но клиент не увидел результата (downstream loss). Если события различаются — сообщать обе границы и оба пути эскалации. Никогда не снимать downstream-команду, когда логи показывают успешный handoff без результата у клиента.

### Процедура data investigation (`data-investigation.md`)

- **Недостающие/неоднозначные параметры** (конец диапазона дат, число итераций, соглашение о группировке): сначала узнать из живой среды — запросить доступные partitions или последние даты в данных, перечислить существующие ресурсы, выбрать самый естественный default (например, последовательные окна фиксированного размера от заявленной даты начала до последних доступных данных). Выбор назвать в ответе.
- **Поиск источника данных**: если запрос называет данные/поля/значения без места хранения — сначала найти источник: перечислить вероятные хранилища в аккаунте и регионе (DynamoDB tables, S3 buckets и префиксы, Glue и Athena базы и таблицы, RDS и Redshift, OpenSearch, Bedrock knowledge bases); искать имена, совпадающие с терминами запроса; сэмплировать items, описывать схемы, сканировать с фильтрами, чтобы подтвердить, какие атрибуты держат упомянутые значения.
- **Failed / unmatched / exception-записи — конфигурация плюс данные**: (1) сначала найти правила — обыскать каждое доступное хранилище: S3 configuration/rule-объекты вне data-префиксов, DynamoDB-таблицы, SSM-параметры, Secrets Manager и AppConfig, определения Lambda, Step Functions и Glue jobs и env vars, rule-таблицы в каталоге. (2) Для каждой вовлечённой категории/подкатегории проверить, существует ли matching/processing rule и включено ли оно; категорию без правила сообщить как candidate root cause. (3) Разбить крупнейших контрибьюторов по категории и подкатегории, outcome/status и вторичным измерениям (например, валюта) с точными counts каждой разбивки, не только totals.
- **Подсчёт**: exact aggregates — COUNT/SUM с GROUP BY, запущенные в query engine. Не тянуть сырые строки и не оценивать, никогда не описывать counts как approximate patterns. Scope counts к dimensions аларма и подсчёт уникальных failed requests — в `multi-service-logs.md`; расширение от одной failed-записи ко всей популяции — в `completeness-and-root-cause.md`.
- **Извлечение и фильтрация записей**: (1) разбить условия на отдельные фильтры (reason/category, текущее состояние, подмножество reference-списка); (2) отобразить каждый на исходные данные — перечислить distinct значения категорий, прочитать собственные определения категорий реестра, проверить, как записано текущее состояние (latest event per item, reinstatement records); (3) использовать ровно названные пользователем подмножества, соседние категории не включать; (4) re-derive, don't copy — не копировать фильтры/наборы строк из ранних выходных файлов без повторного вывода из источника; (5) проверить перед выдачей — убедиться, что сэмпл включённых строк удовлетворяет всем условиям, поискать строки, ошибочно исключённые (различия в case/spacing, items с несколькими записями), сообщать count после каждого шага фильтрации.
- **Join таблиц для полных строк**: когда пользователь называет одну таблицу authority для того, какие записи считаются — (1) она решает, какие строки включаются; (2) если не хватает запрошенного поля — осмотреть схемы связанных таблиц, найти общие ключи (IDs, source identifiers, batch/group IDs, array-колонки, требующие unnesting) и сделать join; (3) никогда не выдавать «N/A»/«could not be derived» для запрошенного поля, пока не попробованы эти joins; (4) не схлопывать строки с общим ключом: если несколько сущностей отображаются на один идентификатор — перечислить каждую; (5) копировать значения идентификаторов из результатов запросов, не перепечатывать, и проверить, что каждая строка имеет каждое запрошенное поле до записи ответа.
- **Вывод**: literal values — когда просят записи, логи или результаты запросов, а не анализ, давать каждое значение (timestamps, идентификаторы, URLs, коды, заголовки) ровно как выдал источник, никогда — категориями, префиксами, inferred buckets или пересказом. Если вывод слишком велик — записать полные сырые строки в CSV/JSON и указать на файл. Схлопывать только строки, идентичные по всем выбранным полям, показывая полные значения и count. Summaries — в дополнение к сырым значениям, никогда вместо них. Exact error evidence — цитировать status code, error code и message из failing response payload дословно, не summary вроде «HTTP 500». Every requested artifact — выдать каждый запрошенный файл/план (Excel workbooks, CSV, EXPLAIN plans), выполнить каждый шаг, использовать role/credentials, которые назвали.

### Процедура полноты и root cause (`completeness-and-root-cause.md`)

**Completeness and scope — search completeness**: (1) AWS-ресурсы региональны: если имена ресурсов содержат регион/marketplace-маркер или данные могут обслуживаться несколькими региональными деплоями — перечислить и запросить matching-ресурсы в каждом plausible регионе, не только в default. (2) Никогда не сообщать «no evidence of X» как находку, пока не проверены все scope; если поиски по всем scope ничего не нашли — сказать ровно, какие scope проверены. (3) Для identity/authorization failures — найти и сравнить актуальные значения с обеих сторон (identity, которой выдано приглашение/грант, и identity, которая аутентифицировалась); root cause и fix строить на этом сравнении, не на догадках об инфраструктуре.

**Pagination requirements**: (1) CloudWatch `GetLogEvents` — следовать `nextForwardToken`, пока он не вернётся дважды одинаковым. (2) `FilterLogEvents` и List/Describe — следовать `nextToken`, пока не вернётся none. (3) Любое pagination/truncation warning — доказательство неполноты данных. (4) Если один вызов возвращает слишком много — обработать страницы и вернуть только summaries; не сужать чтение до одной страницы. (5) Перед counts/totals/«every X» — проверить, что timestamp последнего события совпадает с `lastEventTimestamp` стрима; искать сущности с partial-результатами — часто это обрезанная страница. (6) Если полноту подтвердить нельзя — сказать, что цифры partial.

**Coverage of the requested range**: (1) проверить, какие значения диапазона имеют данные, отдельно по каждой сравниваемой сущности; (2) в ответе сказать по каждой сущности, покрывают ли её данные весь диапазон или назвать отсутствующие значения; (3) никогда не подавать aggregate как покрывающий полный диапазон, когда часть без данных; (4) если сущности покрывают разные подмножества — сказать, что это влияет на честность сравнения, и рассмотреть метрику по общему пересечению.

**Scope verification for failures**: (1) запустить агрегированный запрос (`stats count by entity, sub-ID, and outcome`) по той же операции и окну — покажет, бьёт ли та же ошибка другие сущности; (2) для целевой сущности перечислить каждую единицу работы в relevant run — и успехи, и failures, чтобы видеть полный scope батча, особенно операцию, важную для root cause; (3) если запрос возвращает слишком много — сузить агрегацией, fields/parse или меньшими окнами, не добавляя фильтров, скрывающих нужное сравнение; (4) в финальном ответе сказать, уникален ли failure для сущности или shared, и насколько широко shared; назвать, какие связанные операции преуспели; явно исправить ранние утверждения в треде, которым противоречат логи; (5) когда спрашивают, почему одна запись failed/in exception — расширить анализ на всю популяцию, которую трогает root cause: каждую категорию/rule pairing, каждую сущность/аккаунт/ID из списка пользователя, точные totals по категориям и сторонам, сколько из перечисленных сущностей затронуто и какие нет, крупнейшую сущность в каждой категории.

**Root-cause analysis — consistency checks**: (1) если чего-то ожидаемого не хватает (poller, loop, handler, log entry) — не считать пробел доказательством дефекта; сначала спросить, объясняет ли уже найденный дизайн его отсутствие. (2) Любой неподтверждённый механизм помечать unverified hypothesis, никогда — root cause; в частности, никогда не утверждать, как ведёт себя processing engine («применяется правило X»), пока не прочитано определение правила. (3) Если evidence указывает elsewhere (ресурс, чьё состояние изменилось, или ссылка, указывающая на более новую запись) — строить диагноз на этом.

**Missing features as root causes**: (1) отсутствующая фича может быть missing handler, polling loop, subscriber или log line; прежде чем назвать её отсутствие дефектом — установить из evidence, какой компонент владеет этой ответственностью; (2) в распределённых/кросс-региональных системах проверить target/destination-поля данных (target region, account, consumer) — не делает ли эту работу другой сервис/регион; (3) если владельца подтвердить нельзя — сообщить отсутствие как открытый вопрос и назвать следующую систему для проверки, не подавать как root cause.

**Bug reports and code defects**: (1) если трейс показывает, что вычисление даёт неверный или self-inconsistent результат (например, та же величина посчитана дважды, или валидный запрос отклонён при доступном ресурсе) — классифицировать как code defect; (2) не называть это «working as designed» и не предлагать только workaround (изменения процесса, лишние шаги пользователя, лучшие сообщения об ошибках); (3) назвать конкретное faulty expression/line и предложить конкретное исправление кода, которое сделало бы reported case успешным; workaround — только как extra после этого; (4) intended behavior брать из кода и из заявленных ожиданий пользователя, не из собственного взгляда; если кодовый путь для случая существует (fallback, retry, alternate branch) — считать случай поддерживаемым, пока нет явных evidence обратного.

**Recommendation quality**: (1) не говорить «case should be rejected» и не называть failure «working as designed», когда собственный диагноз показывает дефект; (2) рекомендовать только minimal fix, следующий из evidence, без лишних policy-изменений сверху; (3) удалить/исправить всё, что противоречит главной находке, заявленным ожиданиям пользователя или назначению кода; (4) если пользователь указывает на runbook/playbook — пройти каждое remediation из списка (retry, rollback, scaling, backfill, escalation) и сказать по каждому, адресует ли оно подтверждённую причину и почему, включая отклонённые; назвать опции, лечащие только симптом (например, retry при детерминированном лимите или code defect); рекомендовать изменение, чинящее причину.

**Answering the user's question**: (1) ответить на заданный вопрос, подкрепив ответ evidence из системы; (2) проверить актуальную конфигурацию/enforcement records (limit/quota settings, throttle/decision logs, ключи/dimensions, которые они записывают); (3) прямо сказать, действовала ли конфигурация во время инцидента, какой scope и какое значение enforced; (4) исключить каждое конкурирующее объяснение, поднятое пользователем или стейкхолдерами, через evidence, а не assumption; (5) не хеджировать и не предлагать speculative alternatives без evidence (например, лимиты, revertнувшиеся к defaults или разбитые по хостам/partitions); (6) если что-то подтвердить нельзя — пометить unverified, а не подразумевать.

### Closing checklist (перед отправкой анализа)

1. Поисканы ли все relevant регионы и scope?
2. Пройдена ли пагинация по всем результатам, и сказано ли, какая часть запрошенного диапазона имеет данные?
3. Проверен ли scope failures (entity-specific vs fleet-wide, вся затронутая популяция)?
4. Подходит ли root cause под все найденные факты?
5. Помечен ли каждый неподтверждённый механизм как unverified, и сообщено ли об отсутствующем компоненте как о дефекте только если он должен был существовать?
6. Пришли ли утверждения о live-конфигурации из развёрнутого артефакта, а не из latest stored version?
7. Для запроса, пересекающего сервисы, прочитаны ли логи каждого сервиса и поставлена ли граница потери по событию?
8. Отвечен ли конкретный вопрос пользователя напрямую?
9. Перечитан ли вывод по каждому собранному evidence и удалены ли утверждения, противоречащие ему?
10. Убраны ли противоречия между findings и рекомендациями, и проверена ли каждая опция runbook по подтверждённой причине?

## Примеры

1. **Живая версия AppConfig.** Нужно узнать, какая конфигурация реально обслуживается клиентам: не newest hosted version, а `ConfigurationVersion` самого недавнего `COMPLETE`-деплоя в среде (`ListDeployments` → `GetDeployment`); частично выкатывающийся `DEPLOYING`/`BAKING`/`VALIDATING` сообщается отдельно с `PercentageComplete`.
2. **Какой код реально исполняет Lambda.** Клиент вызывает алиас; по `GetFunction(FunctionName, Qualifier=<alias>)` читается пакет именно этой версии (`Code.Location`, presigned URL на 10 минут, или `Code.ImageUri`/`ResolvedImageUri`); `$LATEST` и HEAD репозитория могут отличаться. `CodeSha256` — проверка идентичности кода двух версий.
3. **Что реально крутит стек CloudFormation.** `GetTemplate(StackName, TemplateStage=Original|Processed)` вместо шаблона из репозитория; работает и для удалённых стеков до 90 дней по stack ID.
4. **Граница потери события между сервисами.** Событие не дошло до сервиса (upstream loss) или сервис передал дальше, а клиент результата не увидел (downstream loss); если события различаются — обе границы и оба пути эскалации.
5. **Уникальные failed requests в окне аларма.** Dimensions и breach window — из определения и истории аларма; группировка по request/correlation ID до финального исхода; retry-успех — не failure; число уникальных failed — отдельно от числа сырых error-записей, с перечислением qualifying IDs.
6. **Почему записи failed/unmatched.** Сначала найти правила во всех reachable stores (S3 rule-объекты, DynamoDB, SSM, Secrets Manager, AppConfig, определения Lambda/Step Functions/Glue, rule-таблицы каталога); категория без правила — candidate root cause; exact counts по каждой разбивке.
7. **Воспроизведение запроса кодового пути дословно.** Из кода извлечь все значения `IN`-множества, дополнительные предикаты (tenant, date range, soft-delete flags), `ORDER BY` и `LIMIT`; запустить ровно это; говорить «N rows matched the code's query» только после запуска именно этого запроса.

## Hello-world

В скилле нет hello-world-сценария. Ни один файл скилла не содержит hello-world-примера; единственное упоминание «hello» во всех трёх скиллах группы — incidental-строка `"hello, world"` в примере парсинга в `sql-logs-traces.md` скилла `aws-observability`, hello-world-сценарием не является.

## Ограничения и guardrails

- **Только уже записанные данные.** Не захватывать новые данные из работающего кода; не строить и не менять инфраструктуру.
- **Proxy — не evidence.** Newest stored version, draft, tag, description, parameter spec, собственный пересказ запроса кода — только leads.
- **Не превращать «не увидел» в «молча падает».** Если все маршруты провалились — пометить **UNVERIFIED** с перечислением попыток.
- **Отсутствующее — не дефект по умолчанию.** Сначала проверить, объясняет ли дизайн отсутствие; сообщать отсутствие как дефект только если компонент должен был это иметь; иначе — открытый вопрос с именем следующей системы для проверки.
- **Не называть дефект «working as designed».** Если трейс показывает неверный/self-inconsistent результат — это code defect; назвать faulty expression/line и предложить конкретное исправление; workaround — только extra.
- **Неполные данные — честно partial.** Pagination/truncation warning — доказательство неполноты; цифры без подтверждённой полноты помечаются partial; aggregate никогда не подаётся как покрывающий полный диапазон при пробелах в данных.
- **Точность вместо оценок.** Aggregate-запросы в движке; никаких «приблизительных паттернов»; дословные значения, включая `null` и пустые.
- **Рекомендации — только minimal fix из evidence**, без лишних policy-изменений; каждую опцию runbook проверить по подтверждённой причине.

## Ссылки на документацию AWS

В файлах скилла ссылок на документацию AWS нет. Процедуры опираются на AWS CLI / AWS MCP server (рекомендован для sandboxed execution и audit logging); конкретные операции называются по именам API: AppConfig `ListDeployments`/`GetDeployment`/`StartConfigurationSession`/`GetLatestConfiguration`, Lambda `GetFunction`, CloudFormation `GetTemplate`, CloudWatch `GetLogEvents`/`FilterLogEvents`.

## Связи с другими скиллами

- **`aws-observability`** (домен observability) — двусторонняя связь: `aws-observability` в Step 0.5 направляет расследование failure из логов в `aws-investigation` («read its `references/completeness-and-root-cause.md`»); `aws-investigation`, в свою очередь, читает логи CloudWatch (`GetLogEvents`/`FilterLogEvents`, пагинация по `nextForwardToken`/`nextToken`) и опирается на observability-телеметрию как на источник evidence. Граница: вопросы, отвечаемые из графа контекста Omni или service map Application Signals, — не зона `aws-investigation`.
- **`aws-serverless`** (домен compute) — косвенная связь: артефакты, которые читает `aws-investigation` (Lambda-алиасы и версии, шаблоны CloudFormation, AppConfig-деплои), — это артефакты serverless-инфраструктуры; процедуры `aws-serverless` по деплою и troubleshooting дают контекст, что именно развёрнуто.
- **AWS MCP server** — рекомендованный инструмент выполнения (sandboxed execution, audit logging); те же вызовы работают через обычный AWS CLI.

## Файлы скилла

| Файл | Суть (1 строка) |
|---|---|
| `SKILL.md` (75 строк) | Корневой файл: overview, таблица выбора референса, 5 правил расследования, closing checklist из 10 пунктов. |
| `.aws-skill-metadata` (1 строка) | Метаданные скилла: `{"version": "v1"}`. |
| `references/completeness-and-root-cause.md` (161 строка) | Полнота и root cause: поиск по всем регионам/scope, пагинация, покрытие диапазона, scope failures, consistency checks, дефекты кода, качество рекомендаций. |
| `references/data-investigation.md` (90 строк) | Данные аккаунта: поиск источника данных, правила failed/unmatched записей, exact aggregates, извлечение/фильтрация, joins, дословный вывод. |
| `references/deployed-artifacts.md` (135 строк) | Читать развёрнутый артефакт, не infer: core procedure, proxy-ловушки, воспроизведение запроса кода дословно, AWS-маршруты AppConfig/Lambda/CloudFormation. |
| `references/multi-service-logs.md` (32 строки) | Мультисервисные логи: логи каждого сервиса, точные поля по слоям, уникальные failed requests в scope аларма, граница потери по событию. |
