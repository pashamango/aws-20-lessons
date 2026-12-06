# Занятие 13. Polly + Transcribe: голос туда и обратно

Дата: 05.12.2026 ~23:56 PT — 06.12.2026 00:00 PT (06.12.2026 07:56–08:00 UTC).
Аккаунт: 719388800987, регион us-east-2, CLI-профиль `hack-temple`.
Исполнитель — прямой CLI (Codex недоступен: модель недоступна для ChatGPT-аккаунта; agy — см. [дисклеймер плана](../aws-study-plan-20-lessons.md)).

## Предусловия

Что нужно читателю для повторения занятия. Наши значения ниже (профиль
`hack-temple`, аккаунт `719388800987`, регион `us-east-2`) — пример
пройденного пути; читатель подставляет свои.

- Свой AWS-аккаунт (Free Tier), регистрация завершена.
- AWS CLI v2 с настроенным профилем (у нас — `hack-temple`).
- Регион: в курсе `us-east-2`; свой регион допустим, но ID и команды
  в примерах даны для `us-east-2`.
- Бюджет-сторож $0.01 (`zero-spend-alarm`) — создан на шаге 00, до занятия 01.
- Пройдены занятия 02 (бакет `hack-temple-lesson2-s3-20261205` —
  аудио в префикс `polly/`, транскрипт — в `transcribe/`), 04 (бюджет)
  и 05 (CLI/профиль).

⚠️ **Имя бакета:** везде ниже `hack-temple-lesson2-s3-20261205` — бакет исходного прогона; подставляйте имя своего бакета из занятия 02 (правило — в [INDEX.md](INDEX.md)).

## Что изучали

Синтез речи (Polly: текст → аудио) и распознавание речи (Transcribe:
аудио → текст). Аудио — самый дешёвый способ делать контент из текста
и наоборот: озвучить статью, распознать запись, прогнать текст туда
и обратно и сравнить.

## Что сделано

1. **Голоса проверены по факту** — `polly describe-voices`
   (`--language-code en-US`): 8 стандартных голосов en-US
   (Joanna, Salli, Matthew, Kimberly, Kendra, Justin и др.).
   Выбрана **Joanna** (женский, US English, engine `standard`) —
   стандартный голос по умолчанию для en-US.
2. **Синтез — один вызов** (`polly synthesize-speech`, mp3,
   engine `standard`). Текст — синтетика, 2 предложения, 122 символа
   (подтверждено `RequestCharacters: 122`):
   «Serverless computing lets developers run code without managing
   servers. You pay only for the time your code actually runs.»
   Результат: `polly/hello.mp3`, 41 108 байт, длительность 6.844 с,
   MPEG layer III 48 kbps 22.05 kHz mono, sha256
   `db090c415fff13189bf8c82f62c226a404fdf8fd61d75e044dfe6581649bf1c2`,
   в S3 `s3://hack-temple-lesson2-s3-20261205/polly/hello.mp3`
   (ContentLength 41108, audio/mpeg).
3. **Распознавание — один job** (`transcribe
   start-transcription-job`, имя `lesson13-hello-20261206`,
   язык en-US, медиа из S3, вывод в тот же бакет, префикс
   `transcribe/`). Старт 23:56:44 PT, **COMPLETED 23:56:53 PT —
   ~10 секунд**. Транскрипт:
   «Serverless computing lets developers run code without managing
   servers. You pay only for the time your code actually runs.»
   **Совпало с исходником полностью, дословно, символ в символ.**
   Уверенность по словам 0.971–0.998, сегмент 0.0–6.84 с.
   Файл результата `transcribe/lesson13-hello-20261206.json`,
   3137 байт, sha256
   `7306e29fa2286161cf81f730aab682c69bd4b34472da88e730a9260a0b1ba327`.
4. **Цена проверена по Pricing API** (us-east-2): Polly
   `USE2-SynthesizeSpeech-Characters` — $0.000004/символ
   ($4.00/1M); Transcribe batch `USE2-TranscribeAudio` —
   $0.0001/сек ($0.006/мин), streaming — $0.0001667/сек
   ($0.01/мин). Математика занятия по прайсу: Polly
   122 × $0.000004 = $0.000488; Transcribe 6.844 с × $0.0001
   ≈ $0.000684; **итого по прайсу ≈ $0.0012**. Бюджет
   `zero-spend-alarm` ($0.01): ActualSpend **$0.0** после занятия.
   Честная оговорка: бесплатный тир Transcribe «60 мин/мес
   12 месяцев» с июля 2025 года — только для аккаунтов,
   созданных до 15.07.2025 (новым — до $200 кредитов вместо
   него); дата создания этого аккаунта не установлена, поэтому
   $0.00 опирается на бюджет, а не на предположение о тире.
   Даже в худшем случае (без тира и без кредитов) $0.0012
   в ~8 раз ниже порога аларма $0.01.
5. **Скилл: сервисного скилла нет** — как в занятиях 8–11.
   В каталоге скиллов агента 28 скиллов (на локальной машине)
   нет ни `amazon-polly`, ни `amazon-transcribe`; единственные
   совпадения `grep -ri polly|transcribe` — английский глагол
   «transcribe» («переписывать дословно») в шаблонах
   `aws-ai-ml`, к сервису AWS отношения не имеющий.
   Маршрутизатор `aws-ai-ml` и карта `skills/aws-ai-ml.md`
   Polly/Transcribe не упоминают. Сравнение — в полном
   отчёте §4.

## Ключевые команды

Дословно из [report-full.md](report-full.md) того же занятия.

Текст для озвучки — в переменной `$TEXT` (значение дословно
из report-full.md §1, 122 символа):

```bash
TEXT="Serverless computing lets developers run code without managing servers. You pay only for the time your code actually runs."
```

```bash
aws polly describe-voices --language-code en-US --query "length(Voices)"
aws polly synthesize-speech --text "$TEXT" --voice-id Joanna --engine standard --output-format mp3 /tmp/lesson13-hello.mp3
aws s3 cp /tmp/lesson13-hello.mp3 s3://hack-temple-lesson2-s3-20261205/polly/hello.mp3
aws transcribe start-transcription-job --transcription-job-name lesson13-hello-20261206 --language-code en-US --media-format mp3 --media MediaFileUri=s3://hack-temple-lesson2-s3-20261205/polly/hello.mp3 --output-bucket-name hack-temple-lesson2-s3-20261205 --output-key transcribe/
aws transcribe get-transcription-job --transcription-job-name lesson13-hello-20261206
```

Полный протокол команд и выводов — в [report-full.md](report-full.md).

## Проверка

Ожидаемые результаты — дословно из report-full.md.

- `describe-voices` (`--language-code en-US`) → 8 стандартных голосов;
  выбрана Joanna (женский, US English, engine `standard`).
- `synthesize-speech` → `RequestCharacters: 122`; файл `hello.mp3` —
  41 108 байт, длительность 6.844 с, MPEG layer III 48 kbps
  22.05 kHz mono; в S3 `ContentLength 41108`, `audio/mpeg`.
- `get-transcription-job` → **COMPLETED** (~10 секунд: старт 23:56:44 PT,
  завершение 23:56:53 PT); файл результата — 3137 байт.
- Транскрипт дословно совпал с исходником полностью, символ в символ;
  уверенность по словам 0.971–0.998, сегмент 0.0–6.84 с.
- Бюджет: ActualSpend **$0.0** (по прайсу ≈ $0.0012: Polly $0.000488 +
  Transcribe ≈ $0.000684).

## Скилл

Сервисных скиллов `amazon-polly` / `amazon-transcribe`
в каталоге нет (проверено списком и grep по всем 28 скиллам
на локальной машине и по сводкам `skills/` в репо). Занятие прошло
по документации API и CLI напрямую — как занятия 8–11.
В отличие от занятия 12 (скилл `amazon-bedrock` v9 был),
здесь сверяться было не с чем; маршрутизация в `aws-ai-ml`
голосовые сервисы не покрывает — пробел каталога зафиксирован.

## Цена

**$0.00 по бюджету** (ActualSpend $0.0, лимит $0.01).
По прайсу, без учёта бесплатных тиров и кредитов, занятие
стоило бы ≈ $0.0012 (Polly $0.000488 + Transcribe ≈ $0.000684).

## Что осталось

- ОСТАВЛЕНО: `polly/hello.mp3` (41 108 байт) и
  `transcribe/lesson13-hello-20261206.json` (3137 байт) в бакете
  занятия 2; запись job `lesson13-hello-20261206` (COMPLETED)
  в Transcribe. Служебный 0-байтовый файл проверки записи
  (`.write_access_check_file.temp`), созданный сервисом,
  удалён. Живые hello-world занятий 2, 6, 7, 8, 9, 10, 11, 12
  на месте и не тронуты (проверено списком ресурсов,
  см. полный отчёт §5).
- Идея продукта в бэклог: **«Аудио-версии статей и
  подкаст-фабрика из текстов»** — статья → mp3 голосом Polly,
  запись → текст через Transcribe; ядро уже живое: круг
  «текст → аудио → текст» замкнулся с точным совпадением.
  Дальше: голос на выбор, русский язык (ru-RU), длинные
  тексты по частям, подкаст-лента из статей.

## Отклонения от плана

- Исполнитель — прямой CLI, а не agy (Codex недоступен: модель недоступна для ChatGPT-аккаунта; agy — см. [дисклеймер плана](../aws-study-plan-20-lessons.md)).
- Текст для озвучки — синтетика про бессерверные вычисления,
  а не цитата из книги: цитаты из произведений в тестовых
  данных не используются (правило занятий: только нейтральный
  тестовый текст без чужих произведений и без PII).
- Язык — en-US (по языку текста); ru-RU в занятии не выполнялся.
