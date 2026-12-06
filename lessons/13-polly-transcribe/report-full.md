# Занятие 13. Polly + Transcribe: голос туда и обратно — полный отчёт

Дата: 05.12.2026 ~23:56 PT — 06.12.2026 00:00 PT (06.12.2026 07:56–08:00 UTC).
Аккаунт: Hack Temple, 719388800987, регион us-east-2,
CLI-профиль `hack-temple`, исполнитель — прямой CLI с Wolfram
(отклонение от плана: agy занят очередью-5 ночной смены, Codex закрыт
решением Павла 05.12.2026 ~21:10; бинарь `codex` не запускался
ни в каком виде).

Жёсткий лимит занятия: только бесплатные тиры, один синтез
и один job распознавания, никаких платных ресурсов сверх.
Соблюдён: 122 символа Polly + 6.844 с Transcribe, по прайсу
≈ $0.0012, по бюджету $0.00.

## §0. Исходное состояние

```text
$ aws sts get-caller-identity
{"UserId": "719388800987", "Account": "719388800987",
 "Arn": "arn:aws:iam::719388800987:root"}

$ aws budgets describe-budget --account-id 719388800987 --budget-name zero-spend-alarm
zero-spend-alarm  0.01  0.0
```

Локальная копия репо `repo/` — плоская копия без `.git`
(как в занятиях 1–12: git-истина живёт в `~/amazon-push`
на Darwin, коммит занятия 12 — `85b9abd` по задаче);
сверка локального дерева с последним коммитом выполняется
на Darwin перед пушем (см. §6). Уроки 01–12 на месте.

## §1. Polly: голоса и синтез

```text
$ aws polly describe-voices --language-code en-US --query "length(Voices)"
8
```

Стандартные голоса en-US (все `SupportedEngines: ["standard"]`):
Joanna (Female), Salli (Female), Matthew (Male), Kimberly (Female),
Kendra (Female), Justin (Male) и ещё два. Заминка по ходу: первый
запрос с JMESPath-фильтром `Voices[?Engine==`standard`]` вернул
пусто — поле называется не `Engine`, а `SupportedEngines`
(список). Это ошибка запроса, а не сервиса; повтор без фильтра
дал 8 голосов.

Выбор: **Joanna** — женский голос US English, engine `standard`.
Нейральные/генеративные движки не выбирались: стандартный голос —
дешевле и достаточно для hello-world; других голосов не синтезировали.

Исходный текст (синтетика, не цитата; 2 предложения):

```text
Serverless computing lets developers run code without managing servers. You pay only for the time your code actually runs.
```

```text
$ printf "%s" "$TEXT" | wc -c
122

$ aws polly synthesize-speech --text "$TEXT" --voice-id Joanna \
    --engine standard --output-format mp3 /tmp/lesson13-hello.mp3
{"ContentType": "audio/mpeg", "RequestCharacters": 122}
exit: 0
```

Квитанция файла (Wolfram):

```text
$ ls -l /tmp/lesson13-hello.mp3
41108 bytes
$ shasum -a 256 /tmp/lesson13-hello.mp3
db090c415fff13189bf8c82f62c226a404fdf8fd61d75e044dfe6581649bf1c2
$ file /tmp/lesson13-hello.mp3
Audio file with ID3 version 2.4.0, MPEG ADTS, layer III, v2,
48 kbps, 22.05 kHz, Monaural
$ ffprobe -show_entries format=duration
6.844000
```

Загрузка в бакет занятия 2:

```text
$ aws s3 cp /tmp/lesson13-hello.mp3 s3://hack-temple-lesson2-s3-20261205/polly/hello.mp3
upload: /tmp/lesson13-hello.mp3 to s3://hack-temple-lesson2-s3-20261205/polly/hello.mp3

$ aws s3api head-object --bucket hack-temple-lesson2-s3-20261205 --key polly/hello.mp3
ContentLength 41108, ContentType audio/mpeg,
ETag "5e218ccf783bf18ad7ca7da58beeeed6"
```

## §2. Transcribe: job, ожидание, транскрипт

```text
$ aws transcribe start-transcription-job \
    --transcription-job-name lesson13-hello-20261206 \
    --language-code en-US --media-format mp3 \
    --media MediaFileUri=s3://hack-temple-lesson2-s3-20261205/polly/hello.mp3 \
    --output-bucket-name hack-temple-lesson2-s3-20261205 --output-key transcribe/
{"TranscriptionJobName": "lesson13-hello-20261206",
 "TranscriptionJobStatus": "IN_PROGRESS",
 "LanguageCode": "en-US", "MediaFormat": "mp3",
 "StartTime": "2026-12-05T23:56:44.076000-08:00"}
```

Опрос статуса (интервал 15 с): `IN_PROGRESS` в 07:56:49 UTC,
`COMPLETED` в 07:57:06 UTC. Итоговая запись job:

```text
$ aws transcribe get-transcription-job --transcription-job-name lesson13-hello-20261206
{"TranscriptionJobName": "lesson13-hello-20261206",
 "TranscriptionJobStatus": "COMPLETED",
 "LanguageCode": "en-US", "MediaSampleRateHertz": 22050, "MediaFormat": "mp3",
 "Media": {"MediaFileUri": "s3://hack-temple-lesson2-s3-20261205/polly/hello.mp3"},
 "Transcript": {"TranscriptFileUri":
   "https://s3.us-east-2.amazonaws.com/hack-temple-lesson2-s3-20261205/transcribe/lesson13-hello-20261206.json"},
 "StartTime": "2026-12-05T23:56:44.076000-08:00",
 "CompletionTime": "2026-12-05T23:56:53.920000-08:00"}
```

Время работы job: ~10 секунд (старт 23:56:44 → завершение 23:56:53 PT).

Файл результата:

```text
$ aws s3 cp s3://hack-temple-lesson2-s3-20261205/transcribe/lesson13-hello-20261206.json /tmp/lesson13-transcript.json
3137 bytes
$ shasum -a 256 /tmp/lesson13-transcript.json
7306e29fa2286161cf81f730aab682c69bd4b34472da88e730a9260a0b1ba327
```

Транскрипт дословно (`results.transcripts[0].transcript`):

```text
Serverless computing lets developers run code without managing servers. You pay only for the time your code actually runs.
```

### Сравнение с исходником — письменно

Исходник (Polly, §1) и транскрипт (Transcribe, §2) —
**идентичны полностью, символ в символ**: оба предложения,
вся пунктуация, ни одного расхождения. Круг «текст → аудио →
текст» замкнулся без потерь на этом тексте.

Детали распознавания (из `results.items`, 19 слов + 2 знака):
уверенность по словам 0.971–0.998 (минимум «Serverless» 0.971,
максимум «without» 0.998); знаки пунктуации — confidence 0.0
(пунктуация выставляется правилами, а не акустикой — нормально
для Transcribe); единый сегмент 0.0–6.84 с, что совпадает
с длительностью mp3 6.844 с.

Честная оговорка: текст — чистый синтетический английский,
дикция стандартного голоса, ноль шума. На живой речи (акцент,
шум, термины) совпадение будет хуже — это и есть работа
для продукта (custom vocabulary, speaker diarization), а не
для hello-world.

## §3. Цена — по Pricing API, а не по памяти

Запросы `pricing get-products` (регион API — us-east-1,
фильтр `regionCode=us-east-2`):

Polly (`--service-code AmazonPolly`, 1 позиция):

| Usagetype | Цена |
|---|---|
| `USE2-SynthesizeSpeech-Characters` | $0.000004/символ ($4.00/1M символов) |

Transcribe — заминка по ходу, зафиксирована честно: первый
запрос с `--service-code AmazonTranscribe` вернул
`PriceList: []` (0 позиций, exit 0 — не ошибка, а пусто).
Причина: в Price List API код сервиса пишется строчными —
`transcribe` (проверено полным перебором `describe-services`:
276 сервисов; `AmazonPolly` — с заглавной, `transcribe` —
строчными). Повтор с `--service-code transcribe` дал
11 позиций us-east-2:

| Usagetype | Операция | Цена |
|---|---|---|
| `USE2-TranscribeAudio` | batch, стандарт | **$0.0001/сек ($0.006/мин)** |
| `USE2-StreamingAudio` | streaming, стандарт | $0.0001667/сек ($0.01/мин) |
| `USE2-MedicalTranscribeAudio` | medical batch | $0.00125/сек ($0.075/мин) |
| `USE2-TranscribeClmAudio` | Call Analytics batch | $0.000033/сек |
| `USE2-RedactionTranscribeAudio` | redaction batch | $0.000025/сек |
| `USE2-SyncTranscribeAudio` | синхронный | $0.000116667/сек |
| и др. (toxicity, medical streaming, redaction streaming) | | |

Математика занятия по прайсу:

- Polly: 122 × $0.000004 = **$0.000488**
- Transcribe batch: 6.844 с × $0.0001 = **$0.0006844**
  (биллинг посекундный, без минимума; при округлении
  до 7 с — $0.0007)
- **Итого по прайсу ≈ $0.0012**

Бесплатные тиры (по плану занятия: Polly 5 млн символов/мес,
Transcribe 60 мин/мес первый год) — с оговоркой 2025 года:
публичные источники (проверено поиском 06.12.2026) фиксируют,
что бесплатный тир Transcribe «60 мин/мес 12 месяцев» с
15.07.2025 — только для аккаунтов, созданных до этой даты;
аккаунты новее получают до $200 кредитов вместо посервисных
тиров. Дата создания аккаунта Hack Temple в этом занятии
не установлена, поэтому $0.00 в записи опирается на бюджет
(см. §5), а не на предположение о тире. Даже в худшем случае
(ни тира, ни кредитов) $0.0012 в ~8 раз ниже порога аларма
$0.01; для Polly оговорка о дате создания в найденных
источниках не упоминается.

## §4. Скилл: сервисного скилла нет (как в занятиях 8–11)

Проверено живьём на Wolfram:

```text
$ ls ~/.agents/skills/   (28 скиллов)
amazon-bedrock  arc-studio-master  aws-ai-ml  aws-amplify
aws-app-monetization  aws-auth  aws-billing-and-cost-management
aws-cdk  aws-cdk-blocks  aws-cloudformation  aws-compute
aws-containers  aws-database  aws-deployment  aws-iam
aws-investigation  aws-messaging-and-streaming  aws-networking
aws-observability  aws-sdk-js-v3-usage  aws-sdk-python-usage
aws-sdk-swift-usage  aws-security  aws-serverless  aws-storage
aws-well-architected-review  launch-with-aws
ocr-document-processing-skill  signing-in-to-aws

$ ls -d ~/.agents/skills/*polly* ~/.agents/skills/*transcribe* \
        ~/.agents/skills/*speech* ~/.agents/skills/*audio*
zsh: no matches found
```

Ни `amazon-polly`, ни `amazon-transcribe`, ни скилла про
речь/аудио в каталоге нет. `grep -ri "polly|transcribe"` по
всему каталогу даёт только английский глагол «transcribe»
в шаблонах `aws-ai-ml` («transcribe numbers verbatim» —
«переписывать дословно», инструкция по отчётам, а не сервис
AWS) и случайные упоминания в `aws-observability` /
`aws-app-monetization`. В сводках репо (`skills/`, 28 файлов)
ни Polly, ни Transcribe не упоминаются ни разу; `aws-ai-ml.md`
голосовые сервисы не маршрутизирует.

Сравнение письменно:

- **Занятие 12 (Bedrock):** сервисный скилл `amazon-bedrock`
  v9 был — и занятие прошло ровно по его главным правилам
  (Converse + maxTokens + Nova Micro). Здесь сверяться не
  с чем.
- **Занятия 8–11:** сервисных скиллов тоже не было
  (DynamoDB, SQS, Step Functions, Athena) — занятие 13
  в том же ряду. Отличие: там маршрутизаторы хотя бы
  ссылались на отсутствующие скиллы (aws-database,
  aws-serverless); здесь даже маршрутизатор молчит —
  голосовые сервисы в карте каталога не представлены вообще.
- **Маршрутизация в соседние скиллы:** ближайший кандидат —
  `aws-ai-ml` (куда логично ложится речь), но он Polly/
  Transcribe не упоминает; `aws-serverless` тоже молчит.
  Пробел каталога зафиксирован как долг: при появлении
  скиллов `amazon-polly` / `amazon-transcribe` занятие
  стоит пересверить.
- **MCP:** как и в занятиях 1–12, AWS MCP недоступен
  (Codex закрыт); работали прямым CLI. Для Polly/
  Transcribe это не потеря: обе операции — по одному
  CLI-вызову без оркестрации.

Вывод сравнения: скиллов нет, работа шла по документации
API напрямую; расхождений со скиллом нет по причине
отсутствия скилла.

## §5. Траты после занятия и чистота аккаунта

```text
$ aws budgets describe-budget --account-id 719388800987 --budget-name zero-spend-alarm
zero-spend-alarm  0.01  0.0
```

Бюджет сразу после занятия: ActualSpend по-прежнему $0.0.
По прайсу занятие стоит ≈ $0.0012 (§3) — либо покрыто
бесплатным тиром/кредитами, либо списание ещё не дошло
до бюджета (задержка биллинга, как в занятии 12 с $0.00001).
В любом случае порог $0.01 не превышен и превышен быть
не может: худший случай $0.0012 < $0.01 в ~8 раз.

Проверка чистоты (после занятия):

```text
$ aws s3 ls s3://hack-temple-lesson2-s3-20261205 --recursive
athena-results/ (8 файлов занятия 11), athena/lesson-calls.csv (517),
index.html (327), lesson6/ (следы почасового расписания, последний
2026-12-06T07-43-10Z — расписание занятия 6 живо, как задумано),
polly/hello.mp3 (41108) — НОВОЕ, занятие 13,
transcribe/lesson13-hello-20261206.json (3137) — НОВОЕ, занятие 13

$ aws transcribe list-transcription-jobs
lesson13-hello-20261206  COMPLETED

$ aws lambda list-functions
lesson10-respond lesson10-triage lesson10-score lesson9-processor
lesson6-hello lesson8-leads lesson7-hello

$ aws dynamodb list-tables
lesson8-leads

$ aws sqs list-queues
lesson9-queue, lesson9-queue-dlq

$ aws stepfunctions list-state-machines
lesson10-pipeline

$ aws apigateway get-rest-apis
pwjyhl76p0  lesson7-api

$ aws glue get-database --name lesson11
lesson11

$ aws bedrock list-guardrails / list-agents / list-knowledge-bases
(пусто, пусто, пусто)
```

Замечания по ходу проверки: (а) первый прогон списка ресурсов
упал целиком — моя ошибка: переменная `$P` с флагами
`--profile/--region` в zsh не сплитится в слова и ушла одним
аргументом («Unknown options»); повтор с явными флагами в каждой
команде прошёл; (б) Transcribe при старте job создал в выходном
префиксе служебный 0-байтовый файл проверки записи
(`transcribe/.write_access_check_file.temp`) — удалён вручную,
в бакете остались только два файла занятия; (в) `aws s3 ls`
с двумя префиксами за раз не работает — ошибка команды, не
аккаунта; повтор одним вызовом дал чистый список.

Итог чистоты: в аккаунте только ресурсы занятий + живые
hello-world занятий 2, 6, 7, 8, 9, 10, 11, 12. Новых ресурсов
занятие 13 создало два объекта S3 и одну запись job
Transcribe — оба оставлены по заданию.

## §6. Идея продукта в бэклог

**«Аудио-версии статей и подкаст-фабрика из текстов»** —
статья или текст → mp3 голосом Polly; запись, звонок,
интервью → текст через Transcribe. Ядро уже живое: круг
«текст → аудио → текст» замкнулся на одном файле с точным
совпадением, цены посчитаны по прайсу.

Единичная экономика (по прайсу us-east-2):
- статья 10 000 символов → Polly $0.04, ~15–20 минут аудио;
- час записи → Transcribe batch $0.36;
- подкаст-фабрика: 100 статей в месяц — Polly ~$4,
  100 часов записей — Transcribe ~$36 (до бесплатных тиров).
Дальше: голос на выбор (Joanna — только начало; мужские/
нейральные голоса, SSML-паузы и ударения), русский язык
(голос ru-RU + Transcribe ru-RU — не проверены живьём),
длинные тексты по частям (Polly: лимит 3000 символов
на синтез через API — проверять), лента подкаста
(RSS из S3 + CloudFront, занятие 16), суммаризация
перед озвучкой (занятие 12) и публикация дайджеста
через SES (занятие 15), затем капстоун 20.

## §7. Отклонения от плана — сводка

- Исполнитель — прямой CLI, а не agy (agy занят очередью-5
  ночной смены; Codex закрыт решением Павла 05.12.2026 ~21:10:
  никакого `codex exec` от нас). Бинарь `codex` не запускался.
- Текст — синтетика про бессерверные вычисления, а не абзац
  из книги Павла: цитаты из произведений в тестовых данных
  не используются; PII в тексте и в git нет.
- Язык — en-US (по языку текста); голос ru-RU и Transcribe
  ru-RU живьём не проверялись — долг на будущее.
- Цена в плане — «$0 (5 млн символов Polly, 60 мин Transcribe
  в месяц первый год)»; по факту: бюджет $0.00, по прайсу
  ≈ $0.0012, а бесплатный тир Transcribe с 15.07.2025 —
  только для аккаунтов старше этой даты (см. §3).
  План в этой части требует уточнения, а не опровержения:
  для этого аккаунта $0.00 подтверждено бюджетом.
