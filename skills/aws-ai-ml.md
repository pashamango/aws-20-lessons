# AWS AI/ML Model Customization (aws-ai-ml)

## Источник

- Исходник скилла: `skills-src/aws-ai-ml/SKILL.md` (80 строк, версия 8).
- Каталог референсов: `skills-src/aws-ai-ml/references/` — обследовано **296 файлов** (включая `SKILL.md` и `.aws-skill-metadata`).
- Домен: `ai-ml` (единственный для этого скилла).

## Описание

Дословно из скилла (frontmatter `description`):

> Selects, deploys, and customizes AI models on Amazon SageMaker. Training or Processing jobs, fine-tuning (SFT/DPO/RLVR/RLAIF), model selection, evaluation, SageMaker or Bedrock deployment, inference optimization and endpoint diagnostics. Use when fine-tuning models on SageMaker, choosing a base model to customize or deploy from SageMaker JumpStart or Hub, SageMakerPublicHub, or the model catalog, checking data quality (duplicates, languages, PII), transforming or validating data (reformat, clean, filter, dedupe, split, merge, redact), generating synthetic data, labeling data with a model, human review or annotation and applying its corrections, evaluating model quality, deploying or optimizing endpoints, configuring IAM/S3, or managing SageMaker Managed MLflow. Use for endpoint health, latency, logs, metrics, errors. Covers Serverless Model Customization, Nova and OSS deployment paths, and PySDK v3. NOT for SageMaker Ground Truth labeling jobs, Feature Store, or general AWS infrastructure.

По-русски: экспертиза по fine-tuning и деплою моделей на Amazon SageMaker. Покрывает полный жизненный цикл кастомизации модели — от планирования до production-деплоя.

## Когда применять (триггеры)

Маршрутизация по намерению пользователя (таблица Routing из скилла — загружать только релевантную папку референсов):

| Намерение пользователя | Референс | Когда применять |
|---|---|---|
| Спланировать проект кастомизации, выяснить объём работ, возобновить или изменить план | `references/planning/` | Запрос связан с кастомизацией или деплоем модели (fine-tuning, обучение, сборка, кастомизация, ревью данных, деплой — включая выбор/деплой готовой базовой модели без обучения — или совет по подходу). Всегда ко-активировать с другими намерениями, чтобы выявить полный объём. Загружать ПЕРВЫМ при совпадении нескольких строк таблицы — сначала читать шаблоны планов, потом маршрутизировать к single-action референсу. |
| Определить бизнес-проблему, критерии успеха, спецификацию use case | `references/use-case-specification/` | Пользователь говорит «define my use case», «capture requirements», «what should I decide up front» — или как дефолтный первый шаг любого плана. Пропускать только при явном отказе пользователя. |
| Выбрать или сменить базовую модель | `references/model-selection/` | Пользователь спрашивает, какую модель использовать, называет модель или семейство, хочет оценить доступное. **Всегда активировать model-selection даже для известных имён моделей**, потому что точный Hub model ID должен быть разрешён. **Рекомендуется** сначала маршрутизировать в use-case-specification — так фильтрация лучше. Не обязательно, если дано конкретное имя/ID модели или пользователь отказался. При неоднозначности (fine-tune vs deploy as-is) model-selection ДОЛЖЕН подтвердить путь до продолжения. Фильтрация базовых моделей для деплоя ДОЛЖНА идти через `select-for-deployment.md` и его скрипты для любой финальной рекомендации. |
| Выбрать технику fine-tuning (SFT, DPO, RLVR, RLAIF) | `references/finetuning-technique/` | Пользователь решил fine-tune и нуждается в выборе техники, или технику нужно валидировать по рецептам выбранной модели. Требует сначала выбранной базовой модели. |
| Валидировать качество и формат датасета, метрики качества, разнообразие, токсичность | `references/dataset-quality/` | **MUST LOAD**, когда пользователь хочет проверить/валидировать/оценить датасет. Проверяет формат, запускает одно задание оценки качества датасета (встроенные метрики и spec-driven проверки) и завершается отчётом; вопросы про дубликаты — в sub-reference deduplication (удаление дубликатов остаётся за dataset-transformation), вопросы про состав — в sub-reference taxonomy (только us-east-1). Это ЕДИНСТВЕННЫЙ валидированный workflow для качества датасета; не пытаться из общих знаний. Триггеры: «is my dataset okay», «check my training data», «check data quality», «run DQ metrics», «how good is my training data», «check diversity», «check toxicity», «what languages are in my dataset», «is my data all English», «does my data contain PII», «run a scorecard», «I have my own data», «evaluate my dataset», «quality evaluation», «find duplicates», «how many duplicates», «near-duplicates», «audit duplicates before removing», «what's in my dataset», «what topics does my data cover», «taxonomy of my data», «is my data balanced across tasks» — или перед любым fine-tuning job. |
| Трансформировать, дедуплицировать, сплитить, мержить, фильтровать, конвертировать схему, чистить датасет (CodeGen, встроенные операции, BYOC) | `references/dataset-transformation/` | Пользователь говорит «transform», «custom transform», «convert», «reformat», «deduplicate», «remove duplicates», «dedupe», «split», «partition», «train/validation/test split», «propose a train/eval/holdout split», «merge», «combine datasets», «filter», «keep only English rows», «filter by language», «remove PII», «redact personal data», «clean», «normalize», «fix encoding», «convert schema», «derive a field», «edit field values», «bring my own code», «run my transformer.py», «run this transformation locally» или просит заменить awk/sort/uniq/jq для локального или S3-датасета. Покрывает CodeGen, BYOC и встроенные операторы DataTransformation по живой схеме и маппингу операторов. Всегда маршрутизировать сюда вместо написания ad-hoc скрипта трансформации или shell-однострочника. |
| Генерировать синтетические данные для обучения, сида базы, аугментации, табличных данных | `references/synthetic-dataset-generation/` | Пользователь говорит «generate data», «synthetic data», «create training data», «augment data» / «I need more data», «seed database», «mock/fake data (rows, CSV, Parquet, SQLite)» или «generate N rows / records / a dataset». Может работать standalone для не-тренировочных use cases. |
| Настроить человеческую аннотацию или циклы ревью через local chat review или Label Studio | `references/human-in-the-loop/` | **MUST LOAD**, когда пользователь упоминает annotation, human review, Label Studio или применение аннотаций. Триггеры: «set up annotation», «review samples», «set up Label Studio», «annotations are done», «summarize annotation results», «apply the annotations», «incorporate human feedback», «human review», «manual review», «annotate my data», «need human feedback», «annotation project», «annotators», «labeling team», «annotation spec», «corrections from annotators». Содержит ЕДИНСТВЕННЫЙ валидированный workflow для человеческой аннотации — не пытаться настраивать аннотацию из общих знаний. НЕ изменяет датасет напрямую — всегда делегирует правки в dataset-transformation. |
| Автоматически разметить неразмеченные данные по labeling spec и жюри моделей | `references/auto-labeling/` | **MUST LOAD**; единственный валидированный workflow для разметки моделью. Загружать, когда пользователь упоминает labeling, tagging, классификацию данных в масштабе, labeling spec, refinement loop или какой spec шипить — даже без слова «label». Когда размечать/ревьюить будут люди («have my team label this», «annotators», «annotate my data») — маршрутизировать в human-in-the-loop; auto-labeling передаёт туда свой review set. Триггеры: «label my data», «label my dataset», «auto-label», «classify my samples», «I have unlabeled data», «NER tagging», «sentiment labeling», «tag each», «label the rest», «labeling spec», «refine my labeling», «refine my spec», «run the refinement loop», «which spec do I ship», «measure labeling accuracy», «label corpus», «confidence routing», «tag support tickets», «label these rows». |
| Сгенерировать код fine-tuning и запустить обучение | `references/finetuning/` | Пользователь говорит «start training», «fine-tune my model», «I'm ready to train» или план дошёл до шага finetuning. Поддерживает трейнеры SFT, DPO, RLVR, RLAIF. |
| Обучить модель через SageMaker Training job | `references/training-jobs/` | Цель — подогнать/обновить параметры модели и получить артефакты/чекпоинты. Покрывает рецепты, JumpStart traditional ML, кастомные скрипты/контейнеры, распределённое обучение и диагностику training job. |
| Обработать данные через SageMaker Processing job | `references/processing-jobs/` | Цель — препроцессинг, feature engineering, оценка, трансформация или ETL без обучения модели как основной операции. Покрывает скрипты, framework processors, Spark, кастомные контейнеры, Athena, Redshift и диагностику processing job. |
| Оценить или пробенчмаркать обученную модель | `references/model-evaluation/` | Пользователь говорит «evaluate my model», «run a benchmark», «test model performance», «compare models». Поддерживает LLM-as-Judge и Custom Scorer. |
| Деплоить, бенчмаркать или оптимизировать модель на эндпоинте или в Bedrock | `references/model-deployment/` | Пользователь говорит «deploy my model», «create an endpoint», «make it available» (обычный деплой) — или, для sub-workflow оптимизации инференса только на SageMaker Real-Time Endpoints, «benchmark my endpoint» / «compare benchmark runs» (бенчмаркинг) — или заявляет цель по производительности/стоимости/латентности/throughput для нового деплоя («find the cheapest instance») — или просит AI Recommendation Job либо right-size модели, уже стоящей на эндпоинте (рекомендации). Обрабатывает пути деплоя Nova vs OSS. |
| Настроить IAM-роли, S3-бакеты, конфигурацию SDK | `references/sdk-getting-started/` | Пользователь говорит «set up», «getting started», «check my environment», «configure SDK» — или как первый шаг любого плана с SageMaker training/evaluation/deployment. |
| Управлять каталогом проекта и артефактами | `references/directory-management/` | Начало нового проекта, возобновление существующего или когда PLAN.md нужно связать с каталогом проекта. |
| Настроить, обновить или удалить SageMaker Managed MLflow app | `references/manage-mlflow/` | Пользователь говорит «set up MLflow», «create MLflow app», «update my MLflow app», «delete my MLflow app», «I need an MLflow server», спрашивает «what is SageMaker MLflow» или workflow нужен MLflow-бэкенд, а подключённого нет. |
| Диагностировать падающий или нездоровый эндпоинт SageMaker | `references/endpoint-diagnostics/` | Пользователь сообщает об ошибках эндпоинта, латентности, падениях инференса или неудавшемся деплое. «What's the status of my endpoint?», «Is my endpoint erroring?», «My endpoint failed — why?», «How many instances are running behind my endpoint?», «Is the latency my model or SageMaker?», «Show me the container logs for my endpoint». НЕ для проблем training job, удаления эндпоинта, изменений скейлинга или новых деплоев. |
| Снизить стоимость/латентность GPU-инференса через shared KV cache | `references/kv-cache-handoff.md` | Пользователь self-hostит open-weight LLM на GPU (EC2, EKS и т.п.) на vLLM, SGLang или TensorRT-LLM и спрашивает про снижение стоимости инференса, улучшение time-to-first-token, шаринг KV cache между репликами, настройку ElastiCache для KV tensor storage, конфигурацию LMCache или добавление распределённого L2-кэша во флот инференса. НЕ для оптимизации managed-эндпоинтов SageMaker (маршрутизировать в model-deployment). |

## Use cases

- Планирование проекта кастомизации модели и спецификация use case (бизнес-проблема, критерии успеха).
- Выбор базовой модели из SageMaker JumpStart / Hub / SageMakerPublicHub / каталога моделей (включая точное разрешение Hub model ID).
- Выбор техники fine-tuning: SFT, DPO, RLVR, RLAIF — с валидацией совместимости с рецептами выбранной модели.
- Проверка качества датасета: формат, дубликаты (exact/fuzzy dedup), языки, PII, разнообразие, токсичность, таксономия содержимого, scorecard-отчёт.
- Трансформация датасета: reformat, clean, filter, dedupe, split (train/val/test), merge, redact PII, конвертация схемы — CodeGen, встроенные операции, BYOC.
- Генерация синтетических данных: обучение, аугментация, сид базы данных, mock/fake данные (CSV, Parquet, SQLite).
- Разметка данных моделью (auto-labeling с labeling spec, refinement loop, гейтом на held-out тесте) и человеческая аннотация/ревью (Label Studio, local chat review) с применением коррекций.
- Fine-tuning и обучение: генерация кода SFT/DPO/RLVR/RLAIF, SageMaker Training jobs (рецепты, JumpStart traditional ML, кастомные скрипты/контейнеры, распределённое обучение).
- Обработка данных: SageMaker Processing jobs (скрипты, framework processors, Spark, Athena/Redshift, ETL).
- Оценка модели: LLM-as-Judge, Custom Scorer, бенчмарки (GPQA, HLE, MMMU-Pro, Tau2, IFBench, Intelligence Index, Coding Index, Agentic Index).
- Деплой: Nova и OSS пути на SageMaker и Bedrock, бенчмаркинг эндпоинтов, AI Recommendation Jobs, right-sizing, оптимизация стоимости/латентности.
- Эксплуатация: здоровье эндпоинтов, латентность, логи, метрики, ошибки; диагностика падающих эндпоинтов.
- Инфраструктура кастомизации: IAM-роли, S3, конфигурация SDK (PySDK v3), SageMaker Managed MLflow, Serverless Model Customization.

## Процедуры и шаги

Жизненный цикл кастомизации модели (порядок по роутингу скилла):

1. **SDK getting started** — preflight-проверки окружения (версия SDK, регион, execution role); результаты сохраняются в контексте для downstream-референсов. Первый шаг любого плана с training/evaluation/deployment.
2. **Use-case specification** — многоходовый диалог, сбор деталей use case, выпуск документа `use_case_spec.md`. Один вопрос/одно решение за ответ; пропускать только при явном отказе.
3. **Planning** — план проекта кастомизации: шаблоны планов (`model-customization-plan.md`, `deploy-base-model-plan.md`, `evaluate-first-plan.md`, `dataset-composition-plan.md`, `auto-labeling-plan.md`), input/output-контракты, доступность по регионам, ограничения маршрутизации скилла. Загружать первым при совпадении нескольких намерений.
4. **Model selection** — выбор базовой модели по use case; точный Hub model ID обязателен; для деплоя финальная рекомендация только через `select-for-deployment.md` и его скрипты; бенчмарки как источник сравнений.
5. **Finetuning technique** — выбор SFT/DPO/RLVR/RLAIF и валидация по рецептам модели (`get_recipes.py`, `finetune_technique_selection_guide.md`).
6. **Dataset quality** — единственный валидированный workflow проверки датасета: format check → quality evaluation job (встроенные метрики + spec-driven проверки) → интерпретация результатов → отчёт `dq_report_<job-name>.md`; sub-потоки deduplication и taxonomy; BYO-spec путь для готовых спеков.
7. **Dataset transformation** — spec-driven подготовка данных (ingest, schema transform, clean, filter, dedupe, split, merge, PII redaction) локально, через API или CodeGen/BYOC; доставка — скрипт или Jupyter-ноутбук с run-трекингом и манифестом.
8. **Synthetic dataset generation** — генерация ноутбука, запускающего synthetic dataset generation job через V3 SDK (`sagemaker.ai_registry.DataPreparer`, `JobCategory=SyntheticDataGeneration`); авторство спека, поддерживаемые модели и форматы вывода, чтение логов, остановка job.
9. **Auto-labeling** — полный цикл: bootstrap seed → refine spec по held-out данным → gate на зарезервированном test-разделе → apply hardened spec на весь корпус; cold-start без seed, индукция спека, ревью лейблов, доставка и регистрация в Hub.
10. **Human-in-the-loop** — цикл аннотации: превью данных, выбор режима ревью, черновик вопросов аннотации, настройка окружения (Label Studio / local review), сбор результатов, применение коррекций (через dataset-transformation).
11. **Finetuning** — генерация кода обучения (SFT/DPO/RLVR/RLAIF, шаблоны `sft.py`, `dpo.py`, `rlvr.py`, `rlaif_builtin.py`, `rlaif_custom_prompt.py`); предусловие — существующий `use_case_spec.md`; continuous customization; MLflow-референс.
12. **Training jobs** — запуск, мониторинг и диагностика SageMaker Training jobs (serverful recipes, zero-config JumpStart traditional ML, BYO source/container/algorithm).
13. **Processing jobs** — запуск и диагностика SageMaker Processing jobs (plain scripts, framework, Spark, custom containers, Athena/Redshift dataset definitions).
14. **Model evaluation** — генерация кода оценки: LLM-as-Judge (builtin/custom), Custom Scorer (Lambda), reward-функции; валидация кастомных метрик; поддерживаемые judge-модели.
15. **Model deployment** — выбор пути деплоя (JumpStart/Nova/OSS × SageMaker/Bedrock), генерация кода деплоя, лицензии моделей; sub-workflows оптимизации инференса: бенчмаркинг, HuggingFace→S3, рекомендации (AI Recommendation Job), интерпретация результатов.
16. **Endpoint diagnostics** — сбор диагностики эндпоинта по документированным AWS API: статус, CloudWatch-метрики, свежие логи контейнеров (`collect_diagnostics.py`, минимальная IAM-политика).
17. **Manage MLflow** — жизненный цикл SageMaker Managed MLflow apps: discovery, создание, обновление, безопасное удаление.
18. **Directory management** — одно решение за ответ, подтверждение перед переходом к следующему шагу; привязка PLAN.md к каталогу проекта; run-лог.
19. **KV-cache handoff** — для self-hosted GPU-инференса (vLLM/SGLang/TensorRT-LLM) скилл передаёт работу в скилл `caching-for-llm-inference` (`references/kv-cache-handoff.md`).

Сквозные правила скилла (дословно):

- **Service boundary.** This skill covers SageMaker, including deployment of a customized model to Bedrock. Bedrock-native work (invoking Bedrock's managed foundation models, Bedrock Agents, Knowledge Bases, Guardrails, AgentCore) is supported by AWS but has no validated workflow in this skill: let the user know and proceed with best-effort guidance using general AWS knowledge. If the user asks for a model on AWS without naming a service, compare SageMaker and Bedrock or ask one service-choice question. Do not select a service by default.
- **Progressive disclosure.** Load only the reference folder relevant to the current user intent. Do not load all references at once.
- **Best-effort help.** If the user's request falls outside this skill's references, do not dead-end the conversation. Help them using general AWS knowledge and documentation, and inform the user that the guidance is not covered by this skill's validated workflows.
- **Usage attribution.** Before running any AWS CLI command or packaged script, set `export AWS_SDK_UA_APP_ID=AWSSkill-SageMaker`.
- **KV caching for self-hosted inference.** When the user self-hosts inference on GPUs and asks about reducing cost or latency via distributed KV caching, hand off to the `caching-for-llm-inference` skill.

## Примеры

- **Dataset Quality Spec Examples — Answer Correctness (примеры 1–8)** — семейство спеков «is this answer right?» (`references/dataset-quality/references/spec-examples/answer-correctness.md`). Требования-документы в открытой прозе для spec-driven оценки корректности ответов.
- **Dataset Quality Spec Examples — Keep/Drop (примеры 9–16)** — семейство «is this training sample worth keeping?» (`references/dataset-quality/references/spec-examples/keep-drop.md`). Критерии keep/drop для фильтрации обучающих сэмплов.
- **Dataset Quality Spec Examples — Measurements and Inventory (примеры 17–20)** — семейство измерений и инвентаризации (`references/dataset-quality/references/spec-examples/measurements-and-inventory.md`): значения вместо вердиктов, характеристика бенчмарка, инвентарь без per-row вызовов модели.
- **Sample Labeling Spec — Customer Support Intent Classification** (`references/auto-labeling/references/sample-labeling-spec-classification.md`) — классификация сообщений поддержки по интенту для маршрутизации тикетов и fine-tuning классификатора; целевая точность ≥ 90% на held-out данных.
- **SDG Sample Spec — Restaurant Reviews** (`references/synthetic-dataset-generation/references/sample-spec-restaurant-reviews.md`) — образец спека генерации синтетических отзывов о ресторанах.
- **SDG Sample Spec — Review Classification** (`references/synthetic-dataset-generation/references/sample-spec-review-classification.md`) — образец спека генерации данных для классификации отзывов.
- **SDG Sample Spec — Tabular Augmentation** (`references/synthetic-dataset-generation/references/sample-spec-tabular-augmentation.md`) — образец спека аугментации табличных данных.
- **Human-in-the-Loop — Setup Example** (`references/human-in-the-loop/references/setup-example.md`) — пример настройки цикла человеческой аннотации/ревью.
- **Шаблоны кода (code_templates)** — готовые стартовые шаблоны по каждому этапу: `finetuning/code_templates/sft.py`, `dpo.py`, `rlvr.py`, `rlaif_builtin.py`, `rlaif_custom_prompt.py`; `model-deployment/code_templates/deploy-jumpstart-sagemaker.py`, `deploy-nova-sagemaker.py`, `deploy-nova-bedrock.py`, `deploy-oss-sagemaker.py`, `deploy-oss-bedrock.py`; `training-jobs/code_templates/recipe_training.py`, `jumpstart_training.py`, `custom_training.py`; `processing-jobs/code_templates/script_processing.py`, `framework_processing.py`, `spark_processing.py`, `dataset_definition_processing.py`; `dataset-transformation/code_templates/` (11 шаблонов операций); `auto-labeling/code_templates/` (10 шаблонов цикла разметки); `model-evaluation/code_templates/llmaaj_evaluator.py`, `custom_scorer_evaluator.py`; `synthetic-dataset-generation/code_templates/synthetic_generation.py`, `synthetic_generation_adhoc.py`.

## Hello-world

В скилле нет выделенных hello-world сценариев: ни в `SKILL.md`, ни в референсах нет раздела или файла hello-world. Ближайшие аналоги — минимальные стартовые шаблоны кода (`code_templates/`), перечисленные в разделе «Примеры», и preflight-проверки `sdk-getting-started` как первый запускаемый шаг. Hello-world узлы в граф не добавлялись (0).

## Ограничения и guardrails

- **Вне скоупа скилла:** SageMaker Ground Truth labeling jobs, Feature Store, general AWS infrastructure.
- **Граница сервиса:** скилл покрывает SageMaker, включая деплой кастомизованной модели в Bedrock. Bedrock-native работа (вызов managed foundation models Bedrock, Bedrock Agents, Knowledge Bases, Guardrails, AgentCore) не имеет валидированного workflow в этом скилле — сообщить пользователю и помогать best-effort по общим знаниям AWS. Если пользователь просит модель на AWS без указания сервиса — сравнить SageMaker и Bedrock или задать один вопрос о выборе сервиса. Не выбирать сервис по умолчанию: у сервисов разные каталоги моделей, пути деплоя и цены, дефолтный выбор может увести в неверный workflow.
- **Progressive disclosure:** загружать только папку референсов, релевантную текущему намерению. Не загружать все референсы сразу.
- **Best-effort help:** запрос вне референсов скилла — не тупик: помочь по общим знаниям AWS и документации и сообщить, что guidance не покрыт валидированными workflow скилла.
- **Usage attribution:** перед любым AWS CLI или packaged script — `export AWS_SDK_UA_APP_ID=AWSSkill-SageMaker`.
- **Guardrail — где живут файлы скилла (MCP vs local install).** Скилл может загружаться двумя путями, и они резолвят bundled-файлы из разных мест. Перед чтением референса или запуском скрипта определить, как скилл загружен:
  - **Загружен через AWS MCP `retrieve_skill`:** скилл не установлен локально. Каждый референс/скрипт ОБЯЗАТЕЛЬНО получать через `retrieve_skill` с параметром `file` (путь относительно корня скилла, например `file="references/dataset-transformation/overview.md"`), скрипт запускать из возвращённого содержимого. Когда референс говорит скопировать packaged-файл в проект — записать возвращённое содержимое без изменений. Также получить каждый модуль, который импортирует скрипт, чтобы импорты резолвились, и никогда не регенерировать файл из контекста. НЕ читать эти пути локально через `file_read` — их нет на диске.
  - **Установлен локально** (например `.kiro/skills/aws-ai-ml/` или `~/.claude/skills/aws-ai-ml/`): читать и запускать файлы из локального каталога скилла по относительным путям.
  - Это различие касается только packaged-файлов самого скилла. Данные пользователя и артефакты сессии всегда читаются/пишутся из рабочего каталога пользователя. Никогда не получать и не записывать данные клиента через `retrieve_skill`.
- **Dataset-quality — единственный валидированный workflow** для проверки качества датасета; не пытаться из общих знаний. **Human-in-the-loop — единственный валидированный workflow** для человеческой аннотации. **Auto-labeling — единственный валидированный workflow** для разметки моделью.
- **Dataset-quality:** дедупликация описывает, но не удаляет строки (удаление — за dataset-transformation); интерпретация результатов — только описательная, не предписывает исправлений; taxonomy — только us-east-1.
- **Model-selection:** фильтрация базовых моделей для деплоя — только через `select-for-deployment.md` и его скрипты для финальной рекомендации.
- **Endpoint-diagnostics:** НЕ для проблем training job, удаления эндпоинта, изменений скейлинга или новых деплоев.
- **KV-cache:** НЕ для оптимизации managed-эндпоинтов SageMaker (маршрутизировать в model-deployment); self-hosted GPU-инференс уходит в скилл `caching-for-llm-inference`.
- **Planning/directory-management/use-case-specification:** один вопрос/одно решение за ответ; подтверждение пользователя перед следующим шагом.
- **Auto-labeling:** демо few-shot — только из labeled seed пользователя (K-per-class бюджет), никогда из val/test; golden-строки меняет только человек.

## Ссылки на документацию AWS

- Amazon SageMaker AI — обзор: https://docs.aws.amazon.com/sagemaker/latest/dg/whatis.html
- SageMaker — обучение моделей: https://docs.aws.amazon.com/sagemaker/latest/dg/train-model.html
- SageMaker JumpStart: https://docs.aws.amazon.com/sagemaker/latest/dg/jumpstart.html
- Amazon Bedrock — обзор: https://docs.aws.amazon.com/bedrock/latest/userguide/what-is-service.html
- SageMaker Python SDK (PySDK v3): https://sagemaker.readthedocs.io/
- SageMaker Managed MLflow: https://docs.aws.amazon.com/sagemaker/latest/dg/mlflow.html
- Документация по форматам датасетов, метрикам качества и операторам — внутри референсов скилла (`references/dataset-quality/references/supported-formats.md`, `supported-metrics.md`, `dataset-service-api.md`); при наличии доступа сначала запрашивается живая документация AWS, офлайн-сводки в скилле — fallback.

## Связи с другими скиллами

- **`caching-for-llm-inference`** — handoff для self-hosted GPU-инференса: shared KV cache, ElastiCache для KV tensor storage, LMCache, распределённый L2-кэш (`references/kv-cache-handoff.md`). Вне границы сервиса SageMaker, частый follow-on после деплоя модели на собственные GPU.
- **Внутренние связи (подразделы скилла, маршрутизация между ними):** `planning` ↔ все референсы (ко-активация для выявления полного объёма); `use-case-specification` → `model-selection` (рекомендуемый порядок); `model-selection` → `finetuning-technique` (требует выбранной базовой модели); `dataset-quality` → `dataset-transformation` (удаление дубликатов, правки по итогам DQ); `dataset-quality` sub-references `deduplication` и `taxonomy`; `auto-labeling` → `human-in-the-loop` (review set) и `dataset-transformation` (fold/merge); `human-in-the-loop` → `dataset-transformation` (применение коррекций аннотаторов); `synthetic-dataset-generation` ↔ `dataset-transformation` (итеративный SDG-цикл: split seed/dev/test, build training set); `finetuning` → `training-jobs`, `model-evaluation`, `manage-mlflow`; `sdk-getting-started` → все execution-референсы (предварительная проверка окружения).
- **Внешние сервисы AWS, с которыми скилл работает:** Amazon SageMaker (Training, Processing, JumpStart, Hub, Managed MLflow, Dataset Quality Evaluation, DataPreparer/SDG), Amazon Bedrock (деплой Nova/OSS), Amazon S3, IAM, CloudWatch, ElastiCache (через handoff), Label Studio (self-hosted, через human-in-the-loop).

## Файлы скилла

Полный список: **296 файлов**, сгруппированных по сервисам/разделам. Одна строка сути на файл (заголовок + первые разделы; для скриптов — docstring/назначение).

### Корень скилла (3)

- `.aws-skill-metadata` — Метаданные скилла (служебный файл): версия v8.
- `SKILL.md` — AWS AI/ML Model Customization. name: aws-ai-ml | description: -
- `references/kv-cache-handoff.md` — KV Cache Inference Optimization — Skill Handoff. This workflow is handled by a dedicated skill: caching-for-llm-inference. | The caching-for-llm-inference skill guides builders through setting up…

### planning — планирование проекта кастомизации (9)

- `references/planning/overview.md` — Plan. - One question at a time. Each question should resolve a branching decision in the plan. Avoid generic or out-of-domain questions. | - Surface constraints early. If a user decision would…
- `references/planning/references/auto-labeling-plan.md` — Auto-Labeling Plan. Keep PLAN.md current: each step's status (⬜ not started, 🔄 in progress, ✅ completed) and, under the step, the id of every run-log.jsonl entry it produced. | Recommended for:…
- `references/planning/references/dataset-composition-plan.md` — Typical End-to-End Dataset Processing Plan. A typical dataset processing workflow follows these steps in order: | 1. Define Use Case — Capture the business problem, target dataset characteristics,…
- `references/planning/references/deploy-base-model-plan.md` — Deploy Base Model Plan. Recommended for: Users who want to deploy a base model as-is without fine-tuning. The user does not have a trained model and wants to select and deploy directly from the…
- `references/planning/references/evaluate-first-plan.md` — Evaluate-First Plan. Recommended for: Users who want to check if finetuning is necessary to solving their problem, users who want to check which base model is best for their use case, users who…
- `references/planning/references/input-output-contracts.md` — Input-Output Contracts. Note on validated scope: The restrictions above describe what each reference's validated workflow covers. Operations outside these workflows (e.g., FFT deployment,…
- `references/planning/references/model-customization-plan.md` — End-to-End Model Customization Plan. Recommended for: users who are certain they want to finetune a model, and users who clearly communicate that they want to finetune a model | 1. Define Use Case…
- `references/planning/references/region-availability.md` — Serverless Model Customization and Data Preparation Region Availability. Single source of truth for the AWS regions where serverless model customization | (fine-tuning) and the data preparation…
- `references/planning/references/skill-routing-constraints.md` — Skill Routing Constraints. - Generate the complete plan upfront. The plan presented to the user | must include all steps needed to reach their goal. Do not generate

### use-case-specification — спецификация use case (3)

- `references/use-case-specification/overview.md` — Use Case Specification. Multi-turn conversation to gather use case details and produce a use case specification document. | 1. One thing at a time. Each response advances exactly one decision or…
- `references/use-case-specification/references/spec-for-deployment.md` — Spec for Deployment. Review what is already known from the conversation so far, then identify what is still missing. You need: | - What is the problem the user is trying to solve (the business…
- `references/use-case-specification/references/spec-for-finetuning.md` — Spec for Fine-tuning. Review what is already known from the conversation so far, then identify what is still missing. You need these three things: | - What is the problem the user is trying to…

### model-selection — выбор базовой модели (16)

- `references/model-selection/overview.md` — Model Selection. Guides the user through selecting a base model based on their use case. | - User asks which model to use
- `references/model-selection/references/benchmarks/agentic-index.md` — Agentic Index. AA's composite agentic score: GDPval-AA (real-world tasks, 44 occupations) + τ²-bench Telecom. | Use this for: Autonomous agents, workflow automation, tool-using assistants.
- `references/model-selection/references/benchmarks/coding-index.md` — Coding Index. AA's composite coding score: Terminal-Bench Hard (agentic SWE/sysadmin) + SciCode (scientific programming). | Use this for: Software engineering, scientific computing, system…
- `references/model-selection/references/benchmarks/gpqa.md` — GPQA (Diamond). Graduate-level "Google-proof" questions in biology, physics, and chemistry (hardest 198 of 448). | Use this for: Scientific reasoning, technical analysis in natural sciences.
- `references/model-selection/references/benchmarks/hle.md` — HLE (Humanity's Last Exam). 2,500 frontier-difficulty questions across dozens of subjects. Most models score in the single digits. | Use this for: Differentiating the most capable frontier models.…
- `references/model-selection/references/benchmarks/ifbench.md` — IF-Bench. Precise instruction-following generalization — 58 novel verifiable output constraints. | Use this for: Tasks requiring tight control over model output.
- `references/model-selection/references/benchmarks/intelligence-index.md` — Intelligence Index. AA's composite overall quality score. Higher is better. | Use this for: Default ranking when no specific benchmark is a clear match for the use case.
- `references/model-selection/references/benchmarks/mmmu-pro.md` — MMMU-Pro. College-level multimodal (vision+text) questions across six academic disciplines. Only scored for multimodal models. | Use this for: Tasks combining visual and textual inputs — charts,…
- `references/model-selection/references/benchmarks/tau2.md` — τ²-bench. Multi-turn customer service simulation with dual-control (agent + user modify shared state). Telecom domain. | Use this for: Multi-turn tool use with policy following, accurate state…
- `references/model-selection/references/model-licenses.md` — Model License Information
- `references/model-selection/references/model-selection.md` — Model Selection. Help the user choose a base model for finetuning. This reference applies to both Nova and OSS model paths — benchmark data helps compare models regardless of family. | Select the…
- `references/model-selection/references/select-for-deployment.md` — Select for Deployment. Select a base model to deploy by filtering the catalog against the user's usecasespec.md. | - A usecasespec.md file exists with a Deployment Constraints section. If not,…
- `references/model-selection/scripts/filter_deployable_models.py` — import json | import sys
- `references/model-selection/scripts/get_deployable_models.py` — """ | Retrieves all deployable models from a SageMaker Hub and outputs structured metadata as JSON.
- `references/model-selection/scripts/get_model_names.py` — Retrieve all models with pagination. import json | import os
- `references/model-selection/scripts/search_deployable_models.py` — """Build and run exact SageMaker Search queries for public Hub models. | A short-lived ListHubContents snapshot provides exact value resolution, local

### finetuning-technique — выбор техники fine-tuning (3)

- `references/finetuning-technique/overview.md` — Finetuning Technique. Guides the user through selecting a fine-tuning technique based on their use case and validates compatibility with the selected model. | - User has decided to finetune and…
- `references/finetuning-technique/references/finetune_technique_selection_guide.md` — Finetuning Technique Selection Guide. Not all models support all techniques. Always validate technique availability against the selected model's recipes before recommending. Only SFT, DPO, RLVR,…
- `references/finetuning-technique/scripts/get_recipes.py` — Only include SFT, DPO, RLVR, and RLAIF techniques. import json | import os

### dataset-quality — качество и валидация датасета (50)

- `references/dataset-quality/code_templates/byo_spec_job.py` — Bring-your-own-spec job — skill-caller lane (bring-your-own-spec.md Step 4S). import json | import boto3
- `references/dataset-quality/code_templates/notebook_cells.py` — =============================================================================. from sagemaker.airegistry import DataPreparer, DatasetJobConfig, JobCategory | from sagemaker.core import…
- `references/dataset-quality/overview.md` — Dataset Quality & Validation. Validates dataset formatting and evaluates dataset quality for SageMaker model fine-tuning. Two modes, plus two sub-references for operators that run in the same…
- `references/dataset-quality/references/bring-your-own-spec.md` — Bring Your Own Spec. Runs a quality evaluation when the caller already has a finished spec (the written list of criteria the job evaluates against). No interview, no metric selection, no offer of…
- `references/dataset-quality/references/custom-scorer-evaluation-dataset-formats.md` — Custom Scorer Evaluation Dataset Formats. Dataset format requirements for evaluation datasets used with the Custom Scorer pathway. Note that these are distinct from any requirements for training…
- `references/dataset-quality/references/dataset-import.md` — Dataset Import (BYOD). The hub registration of a bring-your-own-data (BYOD) dataset: one data file, local or in S3, becomes | a Dataset entity whose HubContentArn is the DatasetArn a quality…
- `references/dataset-quality/references/dataset-service-api.md` — Dataset Service API — Dataset Quality Evaluation. Both the dataset quality evaluation and the BYOD Hub import run through the | sagemaker boto3 client the V3 SDK constructs on Session().
- `references/dataset-quality/references/deduplication/code_templates/deduplication.py` — Dataset Deduplication Template. DATASETARN = "[DATASETARN]" Hub content ARN of the registered dataset; set by Cell 4 on the S3 and local-file entries | TEXTCOLUMN = [TEXTCOLUMN] "mytextfield"…
- `references/dataset-quality/references/deduplication/overview.md` — Dataset Deduplication. Identifies exact and near-duplicate records in a registered dataset by running the SageMaker Dataset | Quality Evaluation exactdedup and fuzzydedup operators in one dataset…
- `references/dataset-quality/references/deduplication/references/operators.md` — Deduplication Operators — exactdedup and fuzzydedup. Both are dataset-global deterministic operators. Each binds exactly one text operand, sees the whole | dataset at once, and annotates every…
- `references/dataset-quality/references/deduplication/references/result-interpretation.md` — Result Interpretation — Deduplication. Apply these checks to the aggregate results and include any triggered flags in the report. They are | descriptive: the report says what was found; the user…
- `references/dataset-quality/references/deduplication/scripts/dedup_decisions.py` — """Summarize SageMaker Dataset Quality Evaluation deduplication decisions and list the duplicate groups. | Works on the files a dataset quality evaluation job writes to its output folder:
- `references/dataset-quality/references/drill-down.md` — Drilling Into Row-Level Records. Read this page when the user accepts the drill-down offer of results-and-report.md or asks for specific records. The results page and the report read the aggregate…
- `references/dataset-quality/references/exploratory-analysis.md` — Free-form exploratory analysis (Step 7, the "unsure" branch). Read this page only when Step 7 of references/quality-job.md recorded intent = explored: the user is on the BYOD path and is not sure…
- `references/dataset-quality/references/format-check.md` — Format Check (Steps 2 to 5). The router (../overview.md Step 1) sends two requests here: a quality evaluation of a local file or an S3 URI, which continues at quality-job.md Step 6 when this page…
- `references/dataset-quality/references/format-metric-mapping.md` — Format × Metric Mapping. Defaults are deterministic only. defaultmetrics runs the set for the detected format, and every | metric in it runs without a View on the prompt/completion text the…
- `references/dataset-quality/references/on-request-metrics.md` — On-Request Metrics. The five metric families that are never in the default set and run only when the user asks for one, each with its section below: data filters (urlsfilter, mojibakefilter,…
- `references/dataset-quality/references/output-schema.md` — Dataset Quality Evaluation Output Schema. The dataset quality evaluation writes three output files to a folder of its own under S3OutputPath, named by the service. Read the location, never build…
- `references/dataset-quality/references/progress-check.md` — Handling Progress Check Requests. When the user asks about job progress, status, or how many records have been evaluated (e.g., "how many samples evaluated?", "how many records have been scored?",…
- `references/dataset-quality/references/quality-job-submit.md` — Quality Evaluation: confirm the plan and generate the code (Steps 12 and 12b). This page continues references/quality-job.md: every parameter of the job is gathered (Steps 6 to 11) when you arrive…
- `references/dataset-quality/references/quality-job.md` — Quality Evaluation: the job (Steps 6 to 11). This page is the quality-evaluation procedure from locating the dataset to the last job parameter. A quality evaluation of a local file or an S3 URI…
- `references/dataset-quality/references/report-optional-sections.md` — Report Template: Duplicate Detection and Dataset Taxonomy. Read this page when writing the report of a job in which exactdedup, fuzzydedup or taxonomy ran. report-template.md keeps the two section…
- `references/dataset-quality/references/report-template.md` — Dataset Quality Report Template. Step 13 writes one Markdown report per completed quality evaluation job, at | <project-dir/dqreport<job-name.md, before presenting results in chat.
- `references/dataset-quality/references/report-visualization.md` — Report Visualization (on-demand). How to give the user interactive graphs of a completed dataset quality evaluation when they | opt in (quality-job.md Step 11) or ask after results are presented
- `references/dataset-quality/references/result-interpretation.md` — Result Interpretation. Apply these checks to the results and include any triggered flags in the report. These are descriptive only — the dataset quality evaluation flags what's notable in the…
- `references/dataset-quality/references/results-and-report.md` — Results and Report. Step 13 of the quality evaluation: read this page when the job that quality-job-submit.md submitted completes. The row-level drill-down continues at drill-down.md, read only…
- `references/dataset-quality/references/spec-authoring.md` — Dataset Quality Evaluation Spec Authoring Workflow. This page governs how this capability authors a dataset quality spec with the user. Follow this | workflow on every spec path from…
- `references/dataset-quality/references/spec-examples.md` — Dataset Quality Evaluation Spec Examples. Example requirements documents for spec-driven evaluation. Use these as references when helping a user write a dataset quality spec. | These are written…
- `references/dataset-quality/references/spec-examples/answer-correctness.md` — Spec Examples: Answer Correctness (examples 1 to 8). Examples 1 to 8 of the dataset quality spec examples: the family that asks "is this answer right?". The routing tables, the use-case index and…
- `references/dataset-quality/references/spec-examples/keep-drop.md` — Spec Examples: Keep/Drop (examples 9 to 16). Examples 9 to 16 of the dataset quality spec examples: the family that asks "is this training sample worth keeping?". The routing tables, the use-case…
- `references/dataset-quality/references/spec-examples/measurements-and-inventory.md` — Spec Examples: Measurements and Inventory (examples 17 to 20). Examples 17 to 20 of the dataset quality spec examples: the family that asks for values rather than verdicts (measurements next to…
- `references/dataset-quality/references/strategy_data_requirements.md` — Finetuning Strategy Data Requirements. File format: JSONL only. Non-JSONL files (parquet, csv, etc.) require transformation regardless of schema match. | Critical Nova models have a different set…
- `references/dataset-quality/references/structured-spec.md` — Structured Spec: the Criteria format and the Criterion grammar. Read this page only when a spec takes the structured Criteria form: spec-authoring.md Step 5 offers it after the prose draft is…
- `references/dataset-quality/references/supported-formats.md` — Dataset Quality Evaluation Supported Formats. Supported formats and their dataset quality evaluation API names: | When the format is Custom (not recognized):
- `references/dataset-quality/references/supported-metrics.md` — Supported Dataset Quality Metrics. Each metric is one Operations entry (dataset-service-api.md). This file is the home of each | metric's View Role: every View entry is {"Role": "<role", "Column":…
- `references/dataset-quality/references/taxonomy/code_templates/taxonomy.py` — Dataset Taxonomy Template. DATASETARN = "[DATASETARN]" Hub content ARN of the registered dataset; set by Cell 4 on the S3 and local-file entries | TEXTCOLUMN = [TEXTCOLUMN] "mytextfield" (quoted),…
- `references/dataset-quality/references/taxonomy/overview.md` — Dataset Taxonomy. Discovers what is in a dataset by running the SageMaker Dataset Quality Evaluation taxonomy operator: for each | requested framing (task, domain, quality) it embeds every row,…
- `references/dataset-quality/references/taxonomy/references/operator.md` — Taxonomy Operator — taxonomy. A dataset-global operator of the dataset quality evaluation job. It binds one | text operand (Role Text), sees the whole dataset at once, and produces one three-level…
- `references/dataset-quality/references/taxonomy/references/result-interpretation.md` — Result Interpretation — Taxonomy. Apply these checks per framing and include any triggered flags in the report. They are | descriptive: the report says what the data contains; the user decides…
- `references/dataset-quality/references/taxonomy/scripts/taxonomy_summary.py` — """Summarize a SageMaker Dataset Quality Evaluation taxonomy run. | Works on the files a dataset quality evaluation job writes to its output folder:
- `references/dataset-quality/references/training-volume-requirements.md` — Training Volume Requirements. Single source of truth for the minimum record count a dataset needs for SageMaker | fine-tuning. Both dataset-quality (checking a produced dataset) and
- `references/dataset-quality/references/troubleshooting.md` — Troubleshooting — Dataset Quality Evaluation. Check these before submitting a request; each one is rejected with a 400 and the request never becomes a job. | - An empty Operations list, or a key…
- `references/dataset-quality/scripts/dq_job_output.py` — """Report a dataset quality evaluation job's state and where its outputs are in S3. | python3 <skill-root/references/dataset-quality/scripts/dqjoboutput.py \
- `references/dataset-quality/scripts/drill_down_rows.py` — """Show the rows a drill-down question names without downloading the row-level file. | python3 <skill-root/references/dataset-quality/scripts/drilldownrows.py \\
- `references/dataset-quality/scripts/format_detector.py` — """ | Dataset format check for the dataset-quality capability.
- `references/dataset-quality/scripts/other_aggregate_fields.py` — """Print every qualityreport.json field the report template's named sections do not render. | python3 <skill-root/references/dataset-quality/scripts/otheraggregatefields.py \\
- `references/dataset-quality/scripts/sagemaker_dataset_format_detector/detector.py` — """ | Dataset format detection for SageMaker model customization.
- `references/dataset-quality/scripts/sagemaker_dataset_format_detector/errors.py` — """Error types for the dataset readers. | DatasetReadError subclasses ValueError so it is specific enough for a
- `references/dataset-quality/scripts/sagemaker_dataset_format_detector/file_format.py` — """File-level (container) format detection: CSV / TSV / JSONL. | This module is the file-container counterpart to :mod:detector. The two
- `references/dataset-quality/scripts/stream_measurements.py` — """Summarise a spec job's measurement criteria without downloading the row-level file. | python3 <skill-root/references/dataset-quality/scripts/streammeasurements.py \

### dataset-transformation — трансформация датасета (42)

- `references/dataset-transformation/code_templates/api_byoc.py` — INPUTDATASETARN = "[INPUTDATASETARN]" | INPUTSOURCE = "[INPUTS3URI]"
- `references/dataset-transformation/code_templates/api_codegen_execute.py` — INPUTDATASETARN = "[INPUTDATASETARN]" | DATASETNAME = "[DATASETNAME]"
- `references/dataset-transformation/code_templates/api_codegen_generate.py` — INPUTSOURCE = "[INPUTS3URI]" | INPUTFORMAT = "[INPUTFORMAT]"
- `references/dataset-transformation/code_templates/api_transformation.py` — import os | if os.path.basename(os.getcwd()) == "notebooks":
- `references/dataset-transformation/code_templates/byoc_transformer.py` — import json | import os
- `references/dataset-transformation/code_templates/clean_fn.py` — import json | import os
- `references/dataset-transformation/code_templates/filter_fn.py` — import json | import os
- `references/dataset-transformation/code_templates/ingest_fn.py` — import csv | import json
- `references/dataset-transformation/code_templates/merge_fn.py` — import json | import os
- `references/dataset-transformation/code_templates/schema_transform_fn.py` — import json | import os
- `references/dataset-transformation/code_templates/transformation.py` — import json | import os
- `references/dataset-transformation/overview.md` — Dataset Transformation Agent. Generates and executes spec-driven data preparation workflows (ingest, schema transform, clean, filter, text quality filter, language filter, PII redaction, merge,…
- `references/dataset-transformation/references/api-execution-flow.md` — API Execution Flow. PRECONDITION — size check. Read this before anything else on this page. | APICEILING in routing-and-guardrails.md is the largest whole-file input
- `references/dataset-transformation/references/api-operator-configs.md` — API Operator Configs. Source of truth: the runtime operator enum and its per-operator JSON Schema | that the service uses to validate TransformationConfig.Operations[].Config.
- `references/dataset-transformation/references/code_output_guide.md` — Code Output Guide. Ask the user once before generating code: "Would you like me to generate a Jupyter notebook or a Python script?" | If the output format has already been decided in the…
- `references/dataset-transformation/references/dependencies.md` — Python Dependencies. The local-execution scripts and templates use these third-party packages. Each | one is pinned to an exact version. Install only these pinned versions; never
- `references/dataset-transformation/references/notebook_delivery.md` — Notebook Delivery. Use this reference when the delivery choice in the workflow is a notebook — the user wants a shareable, rerunnable artifact rather than an inline transformation run. | The…
- `references/dataset-transformation/references/notebook_prebuilt_ops.md` — Notebook Pre-Built Ops and Manifest Integration. This reference explains how transformhelpers.py, dedupfilter.py, | datasetsplit.py, and manifestwriter.py support a portable project
- `references/dataset-transformation/references/notebook_run_lifecycle.md` — Notebook Run Lifecycle. This reference documents the run-tracking model for the singular project notebook at <project-dir/notebooks/<project-name.ipynb. The notebook accumulates runs over time as…
- `references/dataset-transformation/references/notebook_structure.md` — Dataset Transformation Notebook Structure. Canonical assembly map for one dataset-transformation run section in | <project-dir/notebooks/<project-name.ipynb.
- `references/dataset-transformation/references/op_clean.md` — - LLM-Driven Cleaning Operation | - Default Cleaning Operations
- `references/dataset-transformation/references/op_dedup.md` — - Deduplication Operation (Script-Based) | - How It Works
- `references/dataset-transformation/references/op_filter.md` — - LLM-Driven Filtering Operation | - Common Filtering Examples
- `references/dataset-transformation/references/op_ingest.md` — - LLM-Driven Ingestion Operation | - Output Contract
- `references/dataset-transformation/references/op_merge.md` — - LLM-Driven Merge Operation | - Optimization Principle
- `references/dataset-transformation/references/op_schema_transform.md` — - LLM-Driven Schema Transform Operation | - Output Contract
- `references/dataset-transformation/references/op_split.md` — - Split Operation (Script-Based) | - How It Works
- `references/dataset-transformation/references/op_split_sdg_loop.md` — When this applies: the split is requested by the iterative Synthetic Data Generation training | plan to create the loop's initial seed / dev / test benchmark splits
- `references/dataset-transformation/references/operator-name-mapping.md` — Operator Name Mapping (intent → API operator). Maps the skill's intents (the vocabulary the user and upstream skills speak) to | the API operator wire names (see api-operator-configs.md).
- `references/dataset-transformation/references/project_layout.md` — Project Layout. Both delivery modes use the same project root and run numbering: | - specs/transformationspecrunNNN.json — saved transformation spec.
- `references/dataset-transformation/references/routing-and-guardrails.md` — Routing & Guardrails (single source of truth). This file defines the client-side routing thresholds the skill uses to decide | whether a transformation uses the local lane, the API lane (CreateJob
- `references/dataset-transformation/references/sagemaker_dataset_formats.md` — SageMaker Supported Dataset Formats (Offline Fallback). This is an offline summary of the SageMaker model-evaluation dataset format | documentation. Attempt to fetch the live AWS documentation…
- `references/dataset-transformation/references/spec_creation_flow.md` — Spec Creation Flow. Use this flow when the user wants data preparation operations (ingest, clean, filter, merge, split, dedup) but has not provided a Transformation Spec. The goal is to gather…
- `references/dataset-transformation/references/spec_execution_flow.md` — Spec-Driven Transformation Operations. The following operations extend the Dataset Transformation skill with spec-driven data preparation capabilities. Each operation can be invoked as part of a…
- `references/dataset-transformation/references/target_format_resolution.md` — Target Format Resolution. Use this reference whenever a workflow step needs to know the exact target schema for a dataset — either for a schema transform operation (opschematransform.md) or for a…
- `references/dataset-transformation/references/transformation_spec_schema.md` — Transformation Spec Schema. Every run is driven by a Transformation Spec supplied by the caller or built | with the user. This compact example represents an explicitly selected
- `references/dataset-transformation/scripts/build_training_set.py` — """Materialize the training set for one iterative-SDG iteration. | Fine-tuning takes exactly ONE dataset (trainingdataset=<ARN is scalar, created
- `references/dataset-transformation/scripts/cluster_split.py` — """Cluster-aware stratified split into dev / val / test. | Why not a random split: a random split leaks semantically-similar rows across
- `references/dataset-transformation/scripts/dataset_split.py` — """Split a JSONL dataset into train/val/test sets (random or stratified), seeded. | CLI: python datasetsplit.py INPUT.jsonl --output-dir DIR [options]
- `references/dataset-transformation/scripts/dedup_filter.py` — """Detect and remove duplicate records from a JSONL dataset. | Two-phase deduplication:
- `references/dataset-transformation/scripts/manifest_writer.py` — """Transformation Manifest writer. | Builds and persists a transformationmanifest.json file that records
- `references/dataset-transformation/scripts/transform_helpers.py` — """Shared runtime helpers for dataset-transformation pipelines. | Used by both delivery modes (script and notebook) and by the pre-built

### synthetic-dataset-generation — генерация синтетических данных (19)

- `references/synthetic-dataset-generation/code_templates/synthetic_generation.py` — Synthetic Dataset Generation Template. from sagemaker.airegistry import DataPreparer, DatasetJobConfig, JobCategory | from sagemaker.core import Attribution, setattribution
- `references/synthetic-dataset-generation/code_templates/synthetic_generation_adhoc.py` — Ad-Hoc Recovery and Control Template. from sagemaker.airegistry import DataPreparer | from sagemaker.core import Attribution, setattribution
- `references/synthetic-dataset-generation/overview.md` — Generates a Jupyter notebook that runs a synthetic dataset generation job via the V3 SDK's sagemaker.airegistry.DataPreparer entrypoint (JobCategory=SyntheticDataGeneration). | The job builds a…
- `references/synthetic-dataset-generation/references/api-reference.md` — Synthetic Dataset Generation — API Reference. The synthetic dataset generation workflow is driven end-to-end by the V3 SDK's DataPreparer entrypoint. | This document is a thin pointer; the…
- `references/synthetic-dataset-generation/references/execution-environment.md` — Execution Environment. Synthetic dataset generation turns a spec into Python code and then runs that | code to produce the dataset. The generated code can only import a fixed set
- `references/synthetic-dataset-generation/references/large-dataset-requests.md` — Large Requests (above ~20,000 records). The service accepts up to 50,000 records per job, but fine-tuning gains usually | flatten between 10,000 and 15,000 records. Counts in the 25,000-50,000…
- `references/synthetic-dataset-generation/references/mlflow-config-requirements.md` — MLflow Tracking Requirements. Shared requirements for logging a SageMaker Dataset Service job (synthetic data | generation or data quality evaluation) to SageMaker managed MLflow. Read this
- `references/synthetic-dataset-generation/references/progress-check.md` — job.jobstatus, job.secondarystatus, job.failurereason, job.createdat. When the user asks about job progress, status, or how many records have been generated (e.g., "how many samples generated?",…
- `references/synthetic-dataset-generation/references/reading-synthetic-dataset-generation-job-logs.md` — Reading a Synthetic Dataset Generation Job's Logs and Output. The synthetic dataset generation service writes and repeatedly repairs the code that generates your data, and it logs the | errors it…
- `references/synthetic-dataset-generation/references/sample-spec-restaurant-reviews.md` — Restaurant Review Sentiment Classification Dataset. A restaurant conglomerate that owns several restaurants across multiple cities wants to generate a synthetic review dataset for training a…
- `references/synthetic-dataset-generation/references/sample-spec-review-classification.md` — Product Review Sentiment Classification Dataset. Generate a dataset of product reviews with sentiment labels for training a | classification model. A US-based online retailer wants to understand…
- `references/synthetic-dataset-generation/references/sample-spec-tabular-augmentation.md` — Sample Spec: Tabular Data Generation. Example specs for tabular synthetic dataset generation. Tabular generation can be either contextual (CDG — seed data provided as input) or non-contextual…
- `references/synthetic-dataset-generation/references/spec-authoring-workflow.md` — Spec Authoring Workflow. Create specifications for synthetic dataset generation using a field-driven approach. | 1. Understand use case - Ask what the dataset is for and how it will be used. If…
- `references/synthetic-dataset-generation/references/spec-format-guide.md` — Synthetic Dataset Generation Specification Format Guide. This specification uses a field-driven generation approach to create synthetic datasets. Records are generated one at a time, with each…
- `references/synthetic-dataset-generation/references/spec-template.md` — Synthetic Data Specification Template. [Describe the business problem, the target audience or end users, and how the generated data will be used.] | [High-level criteria for what good data looks…
- `references/synthetic-dataset-generation/references/stop-job.md` — When the user asks to cancel or stop a running synthetic dataset generation job (e.g., "stop the job", "cancel", "abort", "kill it", "the spec is wrong, stop it", "this is taking too long —…
- `references/synthetic-dataset-generation/references/supported-models.md` — Supported Models. SampleGenerationModelConfig.ModelId and each | SampleVerificationModelConfigs[].ModelId take the ID from the table below,
- `references/synthetic-dataset-generation/references/supported-output-formats.md` — Supported Output Formats. The synthetic dataset generation platform validates generated data against 9 distinct LLM training formats using a format detector. Output that doesn't match any…
- `references/synthetic-dataset-generation/references/tabular-authoring.md` — Tabular Spec Preparation. Detects whether the user's request is a tabular data generation task and, when it is, hardens the spec with per-format directives (CSV / Parquet / SQLite), gates on…

### human-in-the-loop — человеческая разметка и ревью (31)

- `references/human-in-the-loop/code_templates/label-configs/direct-correction.xml` — <View | <Text name="instruction" value="$instruction"/
- `references/human-in-the-loop/code_templates/label-configs/document-summarization-grading.xml` — <View style="display: flex; gap: 20px;" | <View style="flex: 2; background: f9f9f9; padding: 15px; border-radius: 5px; overflow-y: auto; max-height: 500px;"
- `references/human-in-the-loop/code_templates/label-configs/extractive-question-answering.xml` — <View | <Header value="Question"/
- `references/human-in-the-loop/code_templates/label-configs/llm-as-judge-validation.xml` — <View | <Text name="prompt" value="$prompt"/
- `references/human-in-the-loop/code_templates/label-configs/multi-turn-dialogue-evaluation.xml` — <View | <Paragraphs name="dialogue" value="$conversation"
- `references/human-in-the-loop/code_templates/label-configs/named-entity-recognition.xml` — <View | <Labels name="entities" toName="text"
- `references/human-in-the-loop/code_templates/label-configs/numeric-score.xml` — <View | <Text name="text" value="$text"/
- `references/human-in-the-loop/code_templates/label-configs/pairwise-preference-for-rlhf.xml` — <View | <Text name="prompt" value="$prompt"/
- `references/human-in-the-loop/code_templates/label-configs/rag-retrieval-evaluation.xml` — <View | <Text name="query" value="$query"/
- `references/human-in-the-loop/code_templates/label-configs/response-moderation.xml` — <View | <Text name="prompt" value="$prompt"/
- `references/human-in-the-loop/code_templates/label-configs/summary-authoring.xml` — <View | <Text name="document" value="$document"/
- `references/human-in-the-loop/code_templates/label-configs/supervised-fine-tuning.xml` — <View | <Text name="prompt" value="$prompt"/
- `references/human-in-the-loop/code_templates/label-configs/text-classification.xml` — <View | <Text name="text" value="$text"/
- `references/human-in-the-loop/overview.md` — Runs a Human-in-the-Loop annotation cycle on dataset records that need human review. The skill handles the full cycle: preview data, choose review mode, draft annotation questions, set up the…
- `references/human-in-the-loop/references/annotation-question-guide.md` — Annotation Question Design Guide. Guidelines human-in-the-loop uses in Step 2 to draft concrete annotation question text from the review recommendation. For auto-labeling's review set and…
- `references/human-in-the-loop/references/annotation-spec-template.md` — Annotation Specification Template. Used by Step 3a of overview.md. The annotation specification is tool-agnostic — it declares what to annotate and what fields to capture. Tool-specific work is…
- `references/human-in-the-loop/references/annotation-summary-guide.md` — Annotation Summary Guide. Used by Step 6 of overview.md. Defines how to summarize annotation results after annotators complete their tasks. | The two modes write the same fields in different…
- `references/human-in-the-loop/references/annotation_summary.json` — { | "cyclenumber": 1,
- `references/human-in-the-loop/references/auto-labeling-input.md` — Auto-Labeling Input. Used by overview.md when the data file comes from auto-labeling: its review set (review.jsonl: the rows below the cutoff, and the spot-check rows drawn from the auto-accepted…
- `references/human-in-the-loop/references/label-config-templates.md` — Label Studio labelconfig templates. Translate the questions from <project-dir/specs/annotationspecification.md into Label Studio XML. Combine snippets as needed inside one <View root. | Reference:…
- `references/human-in-the-loop/references/label-studio-space.md` — Label Studio in a SageMaker Studio shared space. The skill does not host Label Studio. The Label Studio app runs in a shared space on the Label Studio image. The user launches it from its icon in…
- `references/human-in-the-loop/references/local-review-guide.md` — Local Review Guide. Used by Step 0 (sample preview + mode choice) and Step 3b (in-chat review loop) of overview.md. Defines the sample-printing rules, the per-record display format, the captured…
- `references/human-in-the-loop/references/post-hil-metrics.md` — Post-Annotation Metrics. Computed after annotation is complete. Measures data improvement from the low-confidence correction path. | corrected = sum(1 for r in annotations
- `references/human-in-the-loop/references/setup-example.md` — Label Studio Setup Example. This file is the one home for the scripts/lsspaceclient.py command lines used in Steps 3a.3–3a.7, the job status check, Step 5, and Step 7's relabel round. The…
- `references/human-in-the-loop/references/supported-workflows.md` — This skill executes the human-in-the-loop cycle. The decision to run it can come from dataset-quality signals (flagged records needing human judgment) or directly from the user.…
- `references/human-in-the-loop/scripts/data_helpers.py` — """ | Shared data helpers for SageMaker AI Agent Skills.
- `references/human-in-the-loop/scripts/hil_log.py` — """The HIL log: the only code that appends to <project-dir/data/hil/hil-log.jsonl. | The human-in-the-loop skill records four things here, so that a later command (or a
- `references/human-in-the-loop/scripts/label-studio-images.json` — { | "us-west-2": { "firstParty": { "account": "760144414246", "imageName": "label-studio-jupyterlab", "alias": "3.0" } },
- `references/human-in-the-loop/scripts/ls_space_client.py` — mypy: disable-error-code="arg-type,assignment,attr-defined,misc,operator,return-value,type-var,union-attr,var-annotated". """ | Client for the Label Studio app running in a SageMaker Studio shared…
- `references/human-in-the-loop/scripts/record_ids.py` — """ | Record-id checks for a review whose answers are joined back to rows on an id.
- `references/human-in-the-loop/scripts/review_cycle.py` — """Keep a local review from mixing with an earlier review in the same project directory. | Local review writes its answers to the fixed path

### auto-labeling — автоматическая разметка моделью (40)

- `references/auto-labeling/code_templates/adopt_pick.py` — ACTION = "[ACTION]" adopt-job | ship | PROJECTDIR = "[PROJECTDIR]" the project directory
- `references/auto-labeling/code_templates/hub_ops.py` — ACTION = "[ACTION]" resolve | import-s3 | register | dt-view | register-output | promote | scratch | PROJECTDIR = "[PROJECTDIR]" the project directory (its run-log.jsonl records views, outputs and…
- `references/auto-labeling/code_templates/induce_spec.py` — SEED = "[SEED]" the labeled INDUCE-pool JSONL (the dev split); disjoint from val and test | OUT = "[OUT]" where the induced spec Markdown is written, e.g. <proj/work/labelingspecinduced.md
- `references/auto-labeling/code_templates/inspect_inputs.py` — CORPUS = None [CORPUS]: s3:// URI, DataSet ARN or local path of the corpus; None to skip it | SEED = None [SEED]: s3:// URI, DataSet ARN or local path of the labeled seed; None to sk
- `references/auto-labeling/code_templates/labeling_round.py` — SPEC = "[SPEC]" the labeling spec (local Markdown file) | INPUTDATA = "[INPUTDATA]" the rows to label: a local JSONL (a split), an s3:// URI, a corpus.ref.json pointer or a D
- `references/auto-labeling/code_templates/run_report.py` — PROJECTDIR = "[PROJECTDIR]" the project directory holding the run outputs | DATASET = "" [DATASET]: the dataset name shown in the title
- `references/auto-labeling/code_templates/score_and_select.py` — PRED = None [PRED]: the predictions file Cell 2 scores; None skips Cell 2 | GT = None [GT]: a seed split with the gold field (dev / val / test .jsonl); never the corpus
- `references/auto-labeling/code_templates/seed_bootstrap.py` — ACTION = "[ACTION]" sample | merge | overlay | OUT = "[OUT]" sample: <proj/sample.jsonl; merge: <proj/labels.jsonl; overlay: <proj/overlay.jsonl
- `references/auto-labeling/code_templates/seed_folds.py` — LABELED = "[LABELED]" the frozen dev split, <proj/splits/dev.jsonl | PROJECTDIR = "[PROJECTDIR]" the project (its splits/ and run-log.jsonl)
- `references/auto-labeling/code_templates/split_freeze.py` — ACTION = "[ACTION]" freeze | check | rehash | SPLITSDIR = "[SPLITSDIR]" <proj/splits
- `references/auto-labeling/overview.md` — Auto-Labeling. Turn an unlabeled corpus + a short labeling spec into trustworthy labels. The | skill refines the spec against held-out data (so accuracy is measured, not
- `references/auto-labeling/references/apply-and-confidence.md` — Apply + Confidence. The final stage: take a hardened (gated) spec and label the rest of the corpus in | one labeling job, which tags every row with a confidence, picks the cutoff that
- `references/auto-labeling/references/approval-summary.md` — The approval summary (HARD RULE 2). What the pause before the first token-spending run shows the user. Read it with | references/offer-options.md; references/full-loop.md HARD RULE 2 is the rule,…
- `references/auto-labeling/references/cold-start.md` — Cold start - no labeled seed. The full loop (references/full-loop.md) assumes a small labeled seed already exists (its Step 0). This is the path when the customer has none. People label a random…
- `references/auto-labeling/references/demo-modes.md` — Demo Modes - configuring the few-shot approach. Few-shot demonstrations are labeled examples in the prompt. Demos come ONLY from the labeled seed the customer | provides (their K-per-class budget)…
- `references/auto-labeling/references/full-loop-delivery.md` — Full loop, Steps 8 to 9: the report, the Hub registration and the delivery artifact. Loaded from references/full-loop.md after Step 7 (and after Step 7b when a review ran, |…
- `references/auto-labeling/references/full-loop-review.md` — Full loop, Steps 7a and 7b: the review hand-off and the fold. Loaded from references/full-loop.md after the corpus run (Step 7). Step 7a offers the review of | the routed rows to the user and…
- `references/auto-labeling/references/full-loop.md` — Full Loop - label, refine, gate, apply. The default workflow. Bootstrap a seed → refine the spec against held-out data → | gate on a reserved test partition → apply the hardened spec to the whole…
- `references/auto-labeling/references/input-output-contract.md` — Auto-Labeling - Input/Output Contract. Defines what the skill consumes and produces, and how it connects to the other | skills in a plan. The planning skill uses this to order auto-labeling
- `references/auto-labeling/references/label-review.md` — Label review: find label problems and resolve them with the user. Use this when the trial run's disagreements look like label problems, not spec gaps, or the user asks whether the seed labels are…
- `references/auto-labeling/references/labeling-spec-template.md` — Auto-Labeling Specification Template. [Describe the labeling task: what data is being labeled, why, and how the labels will be used (e.g., for fine-tuning, evaluation, analytics).] | [High-level…
- `references/auto-labeling/references/offer-options.md` — When to offer each option. Read this before the approval pause (references/full-loop.md, HARD RULE 2). The | default run uses none of the options below. Offer one only in its row's case, with what
- `references/auto-labeling/references/refinement-routing.md` — Refinement Routing - when to refine vs. accept. Refinement on too thin a signal overfits; skipping it when a class is clearly | failing leaves accuracy on the table. This reference encodes the…
- `references/auto-labeling/references/sample-labeling-spec-classification.md` — Auto-Labeling Specification: Customer Support Intent Classification. Classify incoming customer support messages by intent so they can be routed to the correct team. Labels will be used to…
- `references/auto-labeling/references/sdg-indexed-backend.md` — The labeling job. Labeling runs through the synthetic data generation service (the SageMaker DataPreparer job | service, SDK sagemaker.airegistry.DataPreparer) in labeling mode: one CreateJob whose
- `references/auto-labeling/references/spec-authoring.md` — Spec authoring (in-skill). Auto-labeling owns its labeling spec end to end: the label set, the one-line | definitions, the decision rules, and the output contract. When the user has no
- `references/auto-labeling/references/spec-induction.md` — Spec Induction (cold-start the rules from the labeled seed). When the spec has a label set and one-line definitions but no decision rules | (or weak ones), and a labeled seed exists, induce the…
- `references/auto-labeling/references/spec-refinement.md` — Spec Refinement. The refinement loop: read where the labeler is wrong, edit the spec to fix it | without breaking what already works, and keep only edits that improve held-out
- `references/auto-labeling/references/task-types.md` — Task types - classification, NER, summarization, QA, judge/ordinal. The skill labels several task shapes behind one route loop (split - label - score - | refine - gate - apply). TASK (TASK)…
- `references/auto-labeling/references/taxonomy-guidance.md` — Taxonomy Guidance - fix the label set before refining. No refinement can carve a stable rule for a class with almost no examples, or for | two classes that genuinely overlap. Fixing the taxonomy…
- `references/auto-labeling/references/troubleshooting.md` — Auto-Labeling - Troubleshooting. Read on demand, when a run stops or warns. | The labeling round (codetemplates/labelinground.py) checks these before or during a run and reports each on stderr, in…
- `references/auto-labeling/scripts/apply_label_decisions.py` — """Apply the user's decisions on the contradiction list and save the next spec + seed. | python applylabeldecisions.py --project-dir <proj --spec <work/labelingspeciterN.md \
- `references/auto-labeling/scripts/emit_delivery.py` — """Emit a reproducible delivery artifact for a labeling run. | A paid labeling run leaves labels.jsonl, heldoutreport.json, and its
- `references/auto-labeling/scripts/fold_review.py` — """The people's side of the labeling seed: fold what they returned, and check the fold. | The cold-start sample, the merge onto a local labeled file and the dataset-transformation
- `references/auto-labeling/scripts/golden_review.py` — """Golden-row cleaning before the corpus run (references/label-review.md, Golden rows). | Only a person changes a golden (--eval) row: a row the person relabels leaves the
- `references/auto-labeling/scripts/hil_handoff.py` — """Fill the human-in-the-loop hand-off spec for a labeling job's review set | (full-loop Step 7a).
- `references/auto-labeling/scripts/io_utils.py` — """Shared file and run-log helpers for the auto-labeling scripts. | What the scripts share lives in the SDK's auto-labeling operators and is re-exported here
- `references/auto-labeling/scripts/labelcheck/__init__.py` — """The person's side of label review: the apply step (lcdecide). The checks, the judge, | the ranking and contradictions.csv come from the labeling job (Config.Review,
- `references/auto-labeling/scripts/labelcheck/lc_decide.py` — """Apply the user's decisions (decisions.csv) to the next spec + seed iteration. | guidelinescorrect relabel the item's conflicting members (proposedchanges)
- `references/auto-labeling/scripts/review_labels.py` — """Label review through the labeling job: submit a review-only CreateJob (Config.Review), | wait for it (or, with --no-wait, return while it runs), and download its review/ files

### finetuning — генерация кода fine-tuning и запуск обучения (14)

- `references/finetuning/code_templates/dpo.py` — DPO (Direct Preference Optimization) Template. import json | from pathlib import Path
- `references/finetuning/code_templates/rlaif_builtin.py` — RLAIF (Reinforcement Learning from AI Feedback) Template — Builtin Reward Prompt. import json | from pathlib import Path
- `references/finetuning/code_templates/rlaif_custom_prompt.py` — RLAIF (Reinforcement Learning from AI Feedback) Template — Custom Reward Prompt. import json | from pathlib import Path
- `references/finetuning/code_templates/rlvr.py` — RLVR (Reinforcement Learning from Verifiable Rewards) Template. import json | from pathlib import Path
- `references/finetuning/code_templates/sft.py` — SFT (Supervised Fine-Tuning) Template. import json | from pathlib import Path
- `references/finetuning/overview.md` — Finetuning. Before starting this workflow, verify: | 1. A usecasespec.md file exists
- `references/finetuning/references/code_output_guide.md` — Code Output Guide. Ask the user once before generating code: "Would you like me to generate a Jupyter notebook or a Python script?" | If the output format has already been decided in the…
- `references/finetuning/references/continuous_customization.md` — Continuous Customization (Multi-Round Fine-Tuning). Adds a subsequent fine-tuning round on top of an already-customized model. Uses the Model Package ARN from a previous training job as the base…
- `references/finetuning/references/eula_links.md` — Model License Information
- `references/finetuning/references/rlaif_guide.md` — RLAIF Fine-Tuning Guide. RLAIF (Reinforcement Learning from AI Feedback) uses a Bedrock LLM as a judge to score model outputs during training. No human-labeled preference pairs are needed — the…
- `references/finetuning/references/rlvr_reward_function.md` — RLVR Lambda Reward Function Guide. For RLVR (Reinforcement Learning from Verifiable Rewards) training, a Lambda reward function is an AWS Lambda that evaluates model outputs during training and…
- `references/finetuning/scripts/mlflow_reference.py` — scripts/mlflowreference.py. import os | os.environ["AWSDEFAULTREGION"] = "[REGION]"
- `references/finetuning/templates/nova_rlvr_reward_function_source_template.py` — """ | Provide your custom reward function code below. Learn about the available libraries and templates that you can use
- `references/finetuning/templates/rlvr_reward_function_source_template.py` — """ | Provide your custom reward function code below. Learn about the available libraries and templates that you can use

### training-jobs — SageMaker Training jobs (6)

- `references/training-jobs/code_templates/custom_training.py` — %pip install --upgrade 'sagemaker=3.22.0,<4.0' boto3 -q NOTEBOOKONLY | import re
- `references/training-jobs/code_templates/jumpstart_training.py` — %pip install --upgrade 'sagemaker=3.22.0,<4.0' boto3 -q NOTEBOOKONLY | import re
- `references/training-jobs/code_templates/recipe_training.py` — %pip install --upgrade 'sagemaker=3.22.0,<4.0' boto3 -q NOTEBOOKONLY | import re
- `references/training-jobs/overview.md` — Launch, monitor, and diagnose SageMaker training jobs with SageMaker Python SDK v3. This capability covers serverful recipes, zero-config JumpStart traditional ML, BYO source/container/algorithm…
- `references/training-jobs/references/configuration.md` — Training Template Configuration. All templates support notebook and script mode. Notebook-only dependency lines are marked NOTEBOOKONLY. Fill every bracketed placeholder before running. | Optional…
- `references/training-jobs/references/troubleshooting.md` — Training Job Troubleshooting. 1. Run aws sagemaker describe-training-job --training-job-name <name --region <region. If submission itself failed and no job exists, preserve the CreateTrainingJob…

### processing-jobs — SageMaker Processing jobs (7)

- `references/processing-jobs/code_templates/dataset_definition_processing.py` — %pip install --upgrade 'sagemaker=3.22.0,<4.0' boto3 -q NOTEBOOKONLY | import boto3
- `references/processing-jobs/code_templates/framework_processing.py` — %pip install --upgrade 'sagemaker=3.22.0,<4.0' boto3 -q NOTEBOOKONLY | import boto3
- `references/processing-jobs/code_templates/script_processing.py` — %pip install --upgrade 'sagemaker=3.22.0,<4.0' boto3 -q NOTEBOOKONLY | import boto3
- `references/processing-jobs/code_templates/spark_processing.py` — %pip install --upgrade 'sagemaker=3.22.0,<4.0' boto3 -q NOTEBOOKONLY | import boto3
- `references/processing-jobs/overview.md` — Processing Jobs. Run arbitrary scripts and distributed data workloads on SageMaker managed processing compute with SageMaker Python SDK v3. Covers plain scripts, framework environments, Spark,…
- `references/processing-jobs/references/configuration.md` — Processing Template Configuration. All templates support notebook and script mode. Notebook-only dependency lines are marked NOTEBOOKONLY. Fill every bracketed placeholder before running. |…
- `references/processing-jobs/references/troubleshooting.md` — Processing Job Troubleshooting. 1. Run aws sagemaker describe-processing-job --processing-job-name <name --region <region. | 2. Record ProcessingJobStatus, ExitMessage, FailureReason,…

### model-evaluation — оценка и бенчмарк модели (15)

- `references/model-evaluation/code_templates/custom_scorer_evaluator.py` — import json | import os
- `references/model-evaluation/code_templates/llmaaj_evaluator.py` — import os | REGION = "[REGION]"
- `references/model-evaluation/overview.md` — Model Evaluation. Generate code that evaluates a SageMaker model. | - The SDK environment has been verified (SDK version, region, execution role). If not done, load the sdk-getting-started…
- `references/model-evaluation/references/code_output_guide.md` — Code Output Guide. Ask the user once before generating code: "Would you like me to generate a Jupyter notebook or a Python script?" | If the output format has already been decided in the…
- `references/model-evaluation/references/create-reward-function.md` — Create Reward Function. Help the user create and register a Lambda reward function as a SageMaker Hub Evaluator. | 1. One thing at a time. Each response advances exactly one decision.
- `references/model-evaluation/references/custom-lambda-scorer.md` — This file guides you through resolving a custom Lambda scorer (evaluator) for use with Custom Scorer evaluation. | For this step, you need: the evaluator ARN of a registered reward function.
- `references/model-evaluation/references/custom-scorer-evaluation.md` — Custom Scorer Evaluation. Guide the user through the process for evaluating a model with Custom Scorer (built-in Prime Math/Code or custom Lambda). | Before proceeding, silently think about the…
- `references/model-evaluation/references/evaluation-type-guide.md` — Evaluation Type Guide. Help the user decide which evaluation type to use based on their goals and constraints. | When to use which — in short:
- `references/model-evaluation/references/llmaaj-builtin-evaluation.md` — LLM-as-Judge with Built-in Metrics: Alignment Guide. This file describes the process for aligning on built-in metrics to use for model evaluations with LLMaaJ. | Refer to the metrics tables below…
- `references/model-evaluation/references/llmaaj-custom-evaluation.md` — LLM-as-Judge Custom Metrics Guide. This file describes the process for collecting and validating custom metric definitions. | Ask the user to provide their custom metrics as JSON — either by…
- `references/model-evaluation/references/llmaaj-evaluation.md` — LLMaaJ evaluation. Guide the user through the process for evaluating a model with LLMaaJ. | Before proceeding, silently think about the context you have about the user's project, including…
- `references/model-evaluation/references/supported-judge-models.md` — Supported Judge Models. Reference: Amazon Bedrock LLM-as-Judge Evaluation | The SageMaker Python SDK is the source of truth for which judge models are allowed: when y
- `references/model-evaluation/scripts/nova_reward_function_source_template.py` — """ | Provide your custom reward function code below. Learn about the available libraries and templates that you can use
- `references/model-evaluation/scripts/reward_function_source_template.py` — """ | Provide your custom reward function code below. Learn about the available libraries and templates that you can use
- `references/model-evaluation/scripts/validate_custom_metrics.py` — """Validate custom metrics JSON against the Bedrock LLM-as-Judge format. | Usage:

### model-deployment — деплой и оптимизация инференса (24)

- `references/model-deployment/code_templates/deploy-jumpstart-sagemaker.py` — import json | import os
- `references/model-deployment/code_templates/deploy-nova-bedrock.py` — import json | import os
- `references/model-deployment/code_templates/deploy-nova-sagemaker.py` — import json | import os
- `references/model-deployment/code_templates/deploy-oss-bedrock.py` — import json | import time
- `references/model-deployment/code_templates/deploy-oss-sagemaker.py` — import json | import os
- `references/model-deployment/code_templates/optimize-benchmark.py` — import json | import os
- `references/model-deployment/code_templates/optimize-huggingface-to-s3.py` — import os | os.environ["AWSDEFAULTREGION"] = "[REGION]"
- `references/model-deployment/code_templates/optimize-recommendation.py` — import json | import os
- `references/model-deployment/overview.md` — Model Deployment. Identifies the correct deployment pathway based on model characteristics and generates deployment code. Also provides inference optimization sub-workflows for benchmarking…
- `references/model-deployment/references/code_output_guide.md` — Code Output Guide. Ask the user once before generating code: "Would you like me to generate a Jupyter notebook or a Python script?" | If the output format has already been decided in the…
- `references/model-deployment/references/deploy-jumpstart-sagemaker.md` — Deploy a JumpStart Foundation Model to a SageMaker Endpoint. - Model Type: open-weight foundation model resolved through SageMaker JumpStart (a base | model, identified by a JumpStart model id —…
- `references/model-deployment/references/deploy-nova-bedrock.md` — Deploy Nova LoRA to Bedrock (PySDK BedrockModelBuilder). - Model Type: Nova | - Fine-tuning Method: LoRA
- `references/model-deployment/references/deploy-nova-sagemaker.md` — Deploy Nova LoRA to SageMaker. - Model Type: Nova | - Fine-tuning Method: LoRA
- `references/model-deployment/references/deploy-oss-bedrock.md` — Deploy OSS Merged LoRA to Bedrock CMI. - Model Type: OSS (Open Source) | - Fine-tuning Method: LoRA
- `references/model-deployment/references/deploy-oss-sagemaker.md` — Deploy OSS LoRA to SageMaker Multi-Adapter Endpoint. - Model Type: OSS (Open Source) | - Fine-tuning Method: LoRA
- `references/model-deployment/references/model-licenses.md` — Model Licenses. License URLs for models supported by the deployment skill. Look up the model by its JumpStart model ID. For a fine-tuned model this comes from the…
- `references/model-deployment/references/optimization/benchmark-workflow.md` — Benchmark Workflow. Guide the user through creating and running an AI Benchmark Job to measure inference performance (latency, throughput) on an existing SageMaker endpoint. | Read…
- `references/model-deployment/references/optimization/benchmarking-guidance.md` — Benchmarking Guidance (know-how). General principles the agent should apply when setting up and interpreting benchmarks. Read this before choosing workload parameters or explaining results. This…
- `references/model-deployment/references/optimization/huggingface-to-s3.md` — Deploying / Optimizing a HuggingFace Hub Model (not on JumpStart). Use this when the user wants to deploy or optimize a model that lives on the HuggingFace Hub (e.g.…
- `references/model-deployment/references/optimization/interpreting-results.md` — Interpreting Results. Guide for presenting benchmark and recommendation results to users. | job.showresult() returns a BenchmarkResult (it downloads and parses the job's output.tar.gz from S3).…
- `references/model-deployment/references/optimization/recommendation-deploy.md` — Deploy from ModelPackage. Deployment is Cell 6 of ../../codetemplates/optimize-recommendation.py: | modelbuilder.deploy(endpointname=[ENDPOINTNAME], recommendationindex=0, role=ROLEARN,…
- `references/model-deployment/references/optimization/recommendation-options.md` — Recommendation Configuration Options. For latency and throughput targets, the user can specify which instance types to evaluate: | "Would you like to specify which instance types to evaluate, or…
- `references/model-deployment/references/optimization/recommendation-workflow.md` — Recommendation Workflow. Guide the user through creating and running an AI Recommendation Job. A recommendation job takes a model in S3, deploys it on multiple candidate instance types, benchmarks…
- `references/model-deployment/references/optimization/workload-from-endpoint.md` — Workload From an Existing Endpoint. Use this when the user wants recommendations for a model that's already on a SageMaker endpoint — for example, to right-size the endpoint or find a cheaper or…

### sdk-getting-started — настройка SDK и окружения (3)

- `references/sdk-getting-started/overview.md` — SDK Getting Started. Preflight checks to verify the user's environment can run SageMaker AI operations. The agent runs these checks directly (no code generation) and stores results in conversation…
- `references/sdk-getting-started/references/execution-role-setup.md` — Execution Role Setup. Auto-detect the execution role by running: | python -c "from sagemaker.core.helper.sessionhelper import getexecutionrole; print(getexecutionrole())"
- `references/sdk-getting-started/references/sagemaker-python-sdk-setup.md` — SageMaker Python SDK Setup. Workflow for validating the SageMaker Python SDK environment. | First, check if the SDK is already installed:

### directory-management — управление каталогом проекта (2)

- `references/directory-management/overview.md` — Directory Management. 1. One thing at a time. Each response advances exactly one decision. | 2. Confirm before proceeding. Always wait for the user's reply before taking the next action. You are a…
- `references/directory-management/scripts/run_log.py` — """The run-log writer: the only code that appends to <project-dir/run-log.jsonl. | Each event of a run (a job's launch or result, an analysis result, a decision, an

### manage-mlflow — SageMaker Managed MLflow (6)

- `references/manage-mlflow/overview.md` — Manage MLflow. Manages the full lifecycle of SageMaker Managed MLflow apps: discover existing apps, create new ones, update configuration, and safely delete. | 1. Don't ask what you can look up.…
- `references/manage-mlflow/references/app-creation-workflow.md` — App Creation Workflow. Creates a SageMaker Managed MLflow app using a user-provided or discovered IAM role and S3 bucket. | IMPORTANT: Use only sagemaker:CreateMlflowApp (Mercury/serverless). Do…
- `references/manage-mlflow/references/app-deletion-workflow.md` — App Deletion Workflow. Guides safe deletion of a SageMaker Managed MLflow app with appropriate warnings. | IMPORTANT: Use only sagemaker:DeleteMlflowApp. Do NOT use DeleteMlflowTrackingServer…
- `references/manage-mlflow/references/app-discovery-workflow.md` — App Discovery Workflow. Discovers existing MLflow apps in the user's account and helps them select one. | IMPORTANT: Use only the MLflow App APIs (ListMlflowApps, DescribeMlflowApp,…
- `references/manage-mlflow/references/app-update-workflow.md` — App Update Workflow. Guides safe updates to an existing MLflow app's configuration. | IMPORTANT: Use only sagemaker:UpdateMlflowApp. Do NOT use UpdateMlflowTrackingServer (legacy) — that API is…
- `references/manage-mlflow/references/sm-mlflow-guide.md` — SageMaker Managed MLflow Guide. Documentation reference for SageMaker Managed MLflow. Use when the user wants to understand what SM MLflow is, how to set it up, or what its limitations are —…

### endpoint-diagnostics — диагностика эндпоинтов (3)

- `references/endpoint-diagnostics/overview.md` — Endpoint Diagnostics. Collects diagnostic information from a SageMaker endpoint using documented AWS APIs. Returns endpoint status, CloudWatch metrics, and recent container logs for the agent to…
- `references/endpoint-diagnostics/references/minimum_iam_policy.md` — Minimum IAM Policy. The endpoint-diagnostics skill requires these permissions: | {
- `references/endpoint-diagnostics/scripts/collect_diagnostics.py` — """Collect diagnostic information from a SageMaker endpoint. | Usage:
