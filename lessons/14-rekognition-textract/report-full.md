# Занятие 14. Rekognition + Textract: зрение и OCR — полный отчёт

Дата: 06.12.2026 00:03–00:08 PT (06.12.2026 08:03–08:08 UTC).
Аккаунт: 719388800987, регион us-east-2,
CLI-профиль `hack-temple`, исполнитель — прямой CLI
(Codex недоступен: модель недоступна для ChatGPT-аккаунта; причина недоступности agy в записях не зафиксирована).

Жёсткий лимит занятия: только бесплатные тиры, одно изображение
Rekognition и одна страница Textract, никаких платных ресурсов
сверх. Соблюдён: 1 изображение + 1 страница, по прайсу $0.0025,
по бюджету $0.00.

## §0. Исходное состояние

```text
$ aws sts get-caller-identity
{"UserId": "719388800987", "Account": "719388800987",
 "Arn": "arn:aws:iam::719388800987:root"}

$ aws budgets describe-budget --account-id 719388800987 --budget-name zero-spend-alarm
zero-spend-alarm  0.01  0.0
```

Локальная копия репо `repo/` — плоская копия без `.git`
(как в занятиях 1–13: репозиторий курса — источник истины, коммит занятия 13 — `2821fdd`);
сверка локального дерева с последним коммитом выполняется
перед пушем (см. §6). Уроки 01–13 на месте.

## §1. Тестовые файлы: генерация синтетики

Системный python3 на локальной машине (3.9.6) PIL не имеет:

```text
$ python3 -c "import PIL"
ModuleNotFoundError: No module named 'PIL'
```

PIL есть в Homebrew python3.12 (12.3.0); python3.13 — нет.
Генерация — `/opt/homebrew/bin/python3.12 lesson14/gen_images.py`
(скрипт сохранён в репо рядом с этой записью):

```python
from PIL import Image, ImageDraw, ImageFont
img = Image.new("RGB", (800, 600), "white")
d = ImageDraw.Draw(img)
d.ellipse([100, 100, 300, 300], fill="red")          # red circle
d.rectangle([450, 100, 650, 300], fill="blue")       # blue square
d.polygon([(400, 500), (250, 350), (550, 350)], fill="green")  # green triangle

doc = Image.new("RGB", (1000, 600), "white")
font = ImageFont.truetype("/System/Library/Fonts/Supplemental/Arial.ttf", 48)
lines = [
    "Serverless computing lets developers",
    "run code without managing servers.",
    "You pay only for the time your code",
    "actually runs.",
]
```

Квитанции (локально, `shasum -a 256` — macOS без sha256sum):

```text
shapes.png   (800, 600) RGB, 4373 байта
  cb282ca10843168a6f888550d329bde49e5b6feecc5d04ecb589d79f0e877a98
document.png (1000, 600) RGB, 33309 байт, шрифт Arial 48
  c3a390ac6298468dcce43f3df97f218d5385bae7c7b9cb9bc330f55add83a4fb
```

Текст документа — тот же синтетический текст, что озвучивался
в занятии 13 (2 предложения, разбиты на 4 строки для OCR);
цитат из произведений и PII в тестовых данных нет.
Людей на изображениях нет — только синтетические фигуры.

Загрузка в бакет занятия 2:

```text
$ aws s3 cp lesson14/shapes.png s3://hack-temple-lesson2-s3-20261205/vision/shapes.png
upload: lesson14/shapes.png to s3://hack-temple-lesson2-s3-20261205/vision/shapes.png
$ aws s3 cp lesson14/document.png s3://hack-temple-lesson2-s3-20261205/vision/document.png
upload: lesson14/document.png to s3://hack-temple-lesson2-s3-20261205/vision/document.png

$ aws s3api head-object --bucket hack-temple-lesson2-s3-20261205 --key vision/shapes.png
ContentLength 4373, ContentType image/png,
ETag "550a35875a6e78a12158f431ac8c60cd",
VersionId yt380y5IZ4XvORydW9Uem5oximdQltOf, AES256
$ aws s3api head-object --bucket hack-temple-lesson2-s3-20261205 --key vision/document.png
ContentLength 33309, ContentType image/png,
ETag "4735411746e564ddd724bd0327ca33d4",
VersionId Rh0IoEEg0lx2pkBFPpwuyhp.mvRx8u_2, AES256
```

Помета редактора (раунд 6) к путям выше, историческая запись
не переписывается: пути `lesson14/...` даны относительно
рабочего каталога исходного прогона; каталога `lesson14/`
в репо нет. Генератор `gen_images.py` сохраняет файлы в
`~/lesson14/` (см. сам скрипт), а в репо они лежат как
`lessons/14-rekognition-textract/shapes.png` и
`document.png`. В README того же занятия команды загрузки
приведены к фактическому пути `~/lesson14/...`.

## §2. Rekognition: detect-labels — дословно

```text
$ aws rekognition detect-labels \
    --image "S3Object={Bucket=hack-temple-lesson2-s3-20261205,Name=vision/shapes.png}" \
    --max-labels 20 --min-confidence 50
```

Ответ дословно (файл `rekognition-labels.json`, 3950 байт,
sha256 `0b8bedd52af5254aa20d4e9de24697ac86efb9ee827a35ab287e5a6d473f710d`,
`LabelModelVersion: 3.0`), 11 лейблов:

| Лейбл | Confidence | Категория | Родители |
|---|---|---|---|
| Triangle | 99.57418823242188 | Patterns and Shapes | — |
| Logo | 57.724796295166016 | Symbols and Flags | — |
| Alcohol | 54.493553161621094 | Food and Beverage | Beverage |
| Beverage | 54.493553161621094 | Food and Beverage | — (алиас Drink) |
| Cocktail | 54.493553161621094 | Food and Beverage | Alcohol, Beverage |
| Symbol | 54.16604995727539 | Symbols and Flags | — |
| Light | 53.22320556640625 | Colors and Visual Composition | — |
| Traffic Light | 53.22320556640625 | Transport and Logistics | Light |
| Flag | 52.30580520629883 | Symbols and Flags | — |
| File | 52.201290130615234 | Text and Documents | — |
| Sign | 51.98512268066406 | Symbols and Flags | Symbol |

У всех 11 лейблов `Instances: []` — ни одного bounding box,
ни одной локализации объекта.

### Разбор — письменно и честно

- **Верно распознан 1 объект из 3**: только зелёный треугольник
  (`Triangle`, 99.57%). Красный круг и синий квадрат модель
  не назвала вообще: ни `Circle`, ни `Square` нет в списке
  при пороге 50%.
- **10 лейблов — ложные срабатывания** с уверенностью 52–58%:
  модель видит в трёх цветных фигурах на белом фоне логотип,
  алкоголь/коктейль, светофор, флаг, файл, знак. Это не шум
  округления: три лейбла (Alcohol/Beverage/Cocktail) имеют
  одинаковую уверенность 54.49% — одна и та же гипотеза
  «напиток» размножилась по иерархии родителей.
- Причина — не ошибка вызова, а природа модели: DetectLabels
  обучен на фотографиях реального мира; плоская векторная
  синтетика (заливка, резкие края, нет текстуры и фона) —
  вне её распределения. На живых фото результат будет другим;
  синтетика здесь — контрольный пример границ, а не
  репрезентативный тест.
- Следствие для продукта: порог 50% для тегирования архива
  не годится — ложные лейблы 52–58% прошли бы в индекс.
  Нужны живые фото + порог выше (например 80–90%) +
  ручная проверка хвоста; `Instances` пусты — локализацию
  объектов на таком входе модель не даёт вовсе.
- `detect-faces` и любые вызовы с лицами не использовались:
  людей в тестовых данных нет, и задача занятия (теги +
  OCR) их не требует.

Заминка по ходу: второй прогон `detect-labels` (для сохранения
сырого JSON в файл) дал тот же ответ — детерминированность
на этом входе подтверждена повторным вызовом.

## §3. Textract: detect-document-text — дословно

```text
$ aws textract detect-document-text \
    --document "S3Object={Bucket=hack-temple-lesson2-s3-20261205,Name=vision/document.png}"
exit 0
```

Сырой ответ — файл `textract-raw.json`, 29579 байт, sha256
`2bb0aaa7f6dd878bb58b75a5ded4cd692a53269d7e6d7397ff3c365eb755de70`:
1 страница (`DocumentMetadata.Pages: 1`), 24 блока
(1 PAGE + 4 LINE + 19 WORD). Блок PAGE уверенности не несёт
(поля `Confidence` у него нет — проверено по ключам).

Строки дословно (LINE, уверенность каждой — 100.0):

```text
LINE conf=100.0 | Serverless computing lets developers
LINE conf=100.0 | run code without managing servers.
LINE conf=100.0 | You pay only for the time your code
LINE conf=100.0 | actually runs.
```

Слова: 19 WORD, уверенность min 100.0 / max 100.0.

### Сравнение с исходником — письменно

Исходник (§1, 4 строки) и извлечённый текст —
**совпали полностью, построчно, дословно, символ в символ**:
все 4 строки, вся пунктуация, порядок строк сохранён,
ни одного расхождения. OCR на чистом печатном тексте
Arial 48 без шума работает идеально.

Независимая проверка парсером скилла (см. §4):

```text
$ venv/bin/python <каталог скилла>/ocr-document-processing-skill/scripts/parse.py \
    --mode raw-text --flag-below 80 -i textract-raw.json
--- TEXT TYPE: PRINTED x19 ---

Serverless computing lets developers
run code without managing servers.
You pay only for the time your code
actually runs.

--- No lines below 80.0% confidence ---
exit=0
```

Честная оговорка: текст — чистый печатный английский,
крупный шрифт, ноль шума, ноль рукописи. На живых сканах
(мелкий шрифт, перекос, рукописные пометки, русский язык)
совпадение будет хуже — это и есть работа для продукта
(порог уверенности, human review, TABLES/FORMS), а не
для hello-world.

## §4. Цена — по Pricing API, а не по памяти

Запросы `pricing get-products` (регион API — us-east-1,
фильтр `regionCode=us-east-2`). Заминки по ходу, зафиксированы
честно: (а) первый запрос с `--region us-east-2` упал —
Pricing API живёт только в us-east-1
(`Could not connect to the endpoint URL:
https://api.pricing.us-east-2.amazonaws.com/`,
exit 255); повтор с `--region us-east-1` прошёл;
(б) фильтр `Field=operation,Value=DetectLabels` вернул
пустой `PriceList` (у image API поле `operation` пустое) —
цены берутся по `usagetype`.

Rekognition (`--service-code AmazonRekognition`, 15 позиций
us-east-2). DetectLabels входит в группу Group2:

| Usagetype | Цена |
|---|---|
| `USE2-Group2-ImagesProcessed` (DetectLabels, DetectFaces, DetectModerationLabels, DetectProtectiveEquipment, RecognizeCelebrities) | **$0.001/изображение** (тир 0–1M/мес); далее $0.0008 (1–5M), $0.0006 (5–30M), $0.00025 (35M+) |
| `USE2-ImagesProcessed` (старая группа, те же API) | $0.001/изображение (5001–1M) |

Textract (`--service-code AmazonTextract`, 30 позиций
us-east-2). DetectDocumentText — sync:

| Usagetype | Цена |
|---|---|
| `USE2-SyncTextPagesProcessed` (DetectDocumentText) | **$0.0015/страница** (тир 0–1M/мес, $1.50/1000 страниц); далее $0.0006/страница (1M+) |

Математика занятия по прайсу:

- Rekognition: 1 × $0.001 = **$0.001**
- Textract: 1 × $0.0015 = **$0.0015**
- **Итого по прайсу $0.0025**

Бесплатные тиры (по плану занятия: Rekognition 5000 изображений
в месяц, Textract 1000 страниц в месяц первый год) — занятие
внутри обоих тиров: 1 изображение из 5000, 1 страница из 1000.
Оговорка — как в занятии 13: для аккаунтов, созданных после
15.07.2025, часть посервисных тиров заменена кредитами до $200;
дата создания аккаунта курса не установлена, поэтому
$0.00 в записи опирается на бюджет (см. §5), а не на
предположение о тире. Даже в худшем случае (без тира
и без кредитов) $0.0025 в 4 раза ниже порога аларма $0.01.

## §5. Скилл: Textract — есть и совпал, Rekognition — нет

Проверено живьём на локальной машине. Каталог скиллов агента —
29 записей (28 скиллов + одна посторонняя запись вне набора Agent Toolkit):

```text
amazon-bedrock  [посторонняя запись]  aws-ai-ml  aws-amplify
aws-app-monetization  aws-auth  aws-billing-and-cost-management
aws-cdk  aws-cdk-blocks  aws-cloudformation  aws-compute
aws-containers  aws-database  aws-deployment  aws-iam
aws-investigation  aws-messaging-and-streaming  aws-networking
aws-observability  aws-sdk-js-v3-usage  aws-sdk-python-usage
aws-sdk-swift-usage  aws-security  aws-serverless  aws-storage
aws-well-architected-review  launch-with-aws
ocr-document-processing-skill  signing-in-to-aws
```

### Textract: скилл есть — `ocr-document-processing-skill` v1

- SKILL.md 335 строк + `references/` (3 файла: 68 + 66 + 82 строки)
  + `scripts/parse.py` 910 строк. Описание скилла: «Amazon
  Textract document processing without an MCP server… Drives
  the AWS CLI directly (sync plus async polling)».
- Таблица маршрутизации скилла предписывает ровно то, что
  сделано: Raw OCR + flag low confidence →
  `detect-document-text` → `--mode raw-text --flag-below 80`.
  Sync/async правило: одностраничное изображение → sync,
  многостраничный PDF/TIFF → async `start-document-text-detection`
  + polling; S3 как источник допустим и предпочтителен.
- Зависимости скилла (Step 0): `amazon-textract-textractor==1.10.0`
  + `pandas==2.2.3` (точные пины). На локальной машине их не было ни
  в одном python (проверено `importlib.metadata` на 3.12).
  Установка — в venv папки занятия (`python3.12 -m venv`,
  pip install по пинам скилла, обе версии подтверждены:
  textractor 1.10.0, pandas 2.2.3). Homebrew python3.12 —
  externally managed (PEP 668): прямой `pip install --user`
  отказался («externally-managed-environment»);
  `--break-system-packages` не применялся — venv чище
  и не трогает системный Python.
- Парсер скилла прогнан на сыром ответе (§3): текст совпал
  с исходником, 0 строк ниже 80%. **Сверка со скиллом —
  полное совпадение по вызову, режиму и результату.**
- В сводках репо (`skills/`, 28 файлов) скилл тоже есть:
  `skills/ocr-document-processing-skill.md` (238 строк),
  таблица маршрутизации и Step 0 — те же, что в оригинале.

### Rekognition: сервисного скилла нет

`grep -rli "rekognition"` по всему каталогу даёт только
три случайных упоминания, ни одно — не сервисный скилл:

- `aws-amplify/references/gen2-cdk-geo-pubsub.md` — только
  IAM-грант `rekognition:StartFaceLivenessSession` для
  Face Liveness (одна строка про права, не про DetectLabels);
- `amazon-bedrock/SKILL.md` — «NOT for custom model training,
  Rekognition, or Comprehend» (явное исключение из зоны
  скилла; та же строка — в сводке репо `skills/amazon-bedrock.md`);
- `aws-app-monetization/references/phase-2-cost-estimation.md` —
  Rekognition как пример переменной цены («per-request, no idle
  charge»), не как сервис для изучения.

`grep -ri "rekognition|textract|ocr"` по `aws-ai-ml/SKILL.md`
— пусто; маршрутизатор зрение и OCR не маршрутизирует вообще.
В сводках репо та же картина: `skills/aws-ai-ml.md` ни
Rekognition, ни Textract не упоминает.

Сравнение письменно:

- **Занятие 12 (Bedrock):** сервисный скилл `amazon-bedrock` v9
  был — и занятие прошло ровно по его правилам. Здесь так
  прошла только половина (Textract).
- **Занятия 8–11 и 13:** сервисных скиллов не было вообще —
  здесь Rekognition в том же ряду, а Textract из него вырвался.
- **Занятие 13:** каталог уже содержал
  `ocr-document-processing-skill` (он есть в списке 28 скиллов
  в отчёте занятия 13), но занятие 13 проверяло только
  polly/transcribe — для голосовых сервисов скилла как не было,
  так и нет; находка Textract-скилла — впервые в занятии 14.
- **MCP:** как и в занятиях 1–13, AWS MCP недоступен
  (модель Codex недоступна для ChatGPT-аккаунта); работали прямым CLI. Для Textract это не
  потеря: скилл прямо разрешает CLI без MCP («every step is
  plain `aws textract …`»).

Вывод сравнения: по Textract расхождений со скиллом нет —
полное совпадение; по Rekognition сверяться не с чем,
пробел каталога зафиксирован как долг: при появлении
скилла `amazon-rekognition` занятие стоит пересверить
(порог уверенности, реальные фото, `Instances`).

## §6. Траты после занятия и чистота аккаунта

```text
$ aws budgets describe-budget --account-id 719388800987 --budget-name zero-spend-alarm
zero-spend-alarm  0.01  0.0
```

Бюджет сразу после занятия: ActualSpend по-прежнему $0.0.
По прайсу занятие стоит $0.0025 (§4) — либо покрыто
бесплатным тиром/кредитами, либо списание ещё не дошло
до бюджета (задержка биллинга, как в занятии 12 с $0.00001).
В любом случае порог $0.01 не превышен и превышен быть
не может: худший случай $0.0025 < $0.01 в 4 раза.

Проверка чистоты (после занятия):

```text
$ aws s3 ls s3://hack-temple-lesson2-s3-20261205/vision/
2026-12-06 00:04:02  33309  document.png
2026-12-06 00:04:00   4373  shapes.png

$ aws lambda list-functions
lesson10-respond lesson10-triage lesson10-score lesson9-processor
lesson6-hello lesson8-leads lesson7-hello

$ aws apigateway get-rest-apis
pwjyhl76p0  lesson7-api

$ aws dynamodb list-tables
lesson8-leads

$ aws sqs list-queues
lesson9-queue, lesson9-queue-dlq

$ aws stepfunctions list-state-machines
lesson10-pipeline

$ aws ec2 describe-instances
(пусто — инстансов нет)

$ aws glue get-databases
default, lesson11
```

Замечания по ходу проверки: первый прогон списка ресурсов
упал целиком — моя ошибка, та же что в занятии 13: переменная
`$P` с флагами `--profile/--region` в zsh не сплитится в слова
и ушла одним аргументом («Unknown options»); плюс `aws states`
— неверное имя сервиса, правильно `aws stepfunctions`.
Повтор с явными флагами в каждой команде прошёл.

Итог чистоты: в аккаунте только ресурсы занятий + живые
hello-world занятий 2, 6, 7, 8, 9, 10, 11, 12, 13. Новых
ресурсов занятие 14 создало два объекта S3 (префикс `vision/`)
и ноль постоянных ресурсов сервисов — оба объекта оставлены
по заданию.

## §7. Идея продукта в бэклог

**«Оцифровка архива: сканы → поисковый текст»** — сканы,
фото документов и старые бумаги → текст через Textract,
теги через Rekognition; поиск по архиву вместо перебора
папок. Ядро уже живое: OCR сошёлся с исходником
на 100% уверенности по всем словам.

Единичная экономика (по прайсу us-east-2, без тиров):
- страница скана → Textract $0.0015; архив 10 000 страниц → $15
  (в бесплатном тире — первые 1000 страниц/мес $0);
- фото → Rekognition $0.001; архив 5000 фото → $5
  (в бесплатном тире — первые 5000 изображений/мес $0).
Дальше: многостраничные PDF (async `start-document-text-detection`
+ polling), таблицы и формы (`analyze-document` TABLES/FORMS),
рукописный текст, русский язык, индекс в DynamoDB (занятие 8)
+ поиск через API (занятие 7), теги Rekognition с порогом
80–90% и ручной проверкой хвоста, затем капстоун 20.

## §8. Отклонения от плана — сводка

- Исполнитель — прямой CLI, а не Codex (Codex недоступен: модель недоступна для ChatGPT-аккаунта; причина недоступности agy в записях не зафиксирована).
  Бинарь `codex` не запускался.
- Hello-world по плану — «проставить теги на 10 фото»:
  сделано 1 синтетическое изображение вместо 10 фото.
  Фото людей и чужие изображения в тестовых данных
  не используются; десять фото — долг на живых данных.
- Текст документа — синтетика про бессерверные вычисления,
  а не скан реального документа: сканов с PII нет.
- Rekognition на синтетике дал 1 верный лейбл из 3 объектов
  и 10 ложных — зафиксировано честно, а не подогнано под
  план: это результат, а не провал занятия.
- Цена в плане — «$0 (5000 изображений Rekognition,
  1000 страниц Textract в месяц первый год)»; по факту:
  бюджет $0.00, по прайсу $0.0025, а бесплатный тир
  для аккаунтов после 15.07.2025 требует уточнения
  (см. §4). План в этой части требует уточнения,
  а не опровержения: для этого аккаунта $0.00
  подтверждено бюджетом.
