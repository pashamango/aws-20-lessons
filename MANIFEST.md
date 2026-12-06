# MANIFEST — опись репозитория

Опись файлов репозитория: что где лежит, источники, счётчики и хэши
(sha256). Личных адресов электронной почты, телефонов, домашних
адресов и номеров карт в файлах репозитория нет; что именно из
идентификаторов осталось — см. раздел «Персональные данные
и идентификаторы» ниже.

## Аккаунт курса

AWS-аккаунт, на котором пройден курс: ID 719388800987, регион us-east-2,
профиль CLI `hack-temple`; Agent Toolkit установлен 05.12.2026
(AWS CLI 2.43.3, MCP `aws-mcp`, 28 скиллов); бюджет-аларм
`zero-spend-alarm`: лимит $0.01/мес, траты $0.00 на 05.12.2026.

## Персональные данные и идентификаторы

Проверено grep'ом по всему дереву (при редактуре): личных
адресов электронной почты в репозитории нет. Бывший default
с личным адресом владельца исходного прогона в
`lessons/20-capstone/template.yaml` убран хотфиксом: параметр
`DigestEmail` — без default, свой адрес передаётся через
`--parameters` (проверено в дереве: значения адреса в шаблоне нет).

Что осталось в репозитории из идентификаторов:

- Имена исходного прогона — оставлены намеренно (решение при упаковке):
  CLI-профиль `hack-temple` и ID аккаунта `719388800987`.
- Служебные адреса отправителей AWS (не личные): адрес
  Cost Anomaly Detection (`lessons/04-cloudwatch/README.md`)
  и адрес отправителя писем SES (`lessons/15-ses-sns/README.md`,
  `lessons/15-ses-sns/report-full.md`).
- Выдуманные тестовые адреса на `example.com` (не PII):
  адрес подписки Cost Anomaly Detection (занятие 04),
  адрес SES-идентичности и SNS-подписки (занятие 15),
  тестовый лид (занятие 08), тестовый лид (занятие 18),
  тестовый пользователь Cognito (занятие 17 — в тексте
  помечен «выдуманный, не PII»), тестовые лиды и поиск
  по несуществующему адресу (занятие 10).
- Упоминания адреса без значения: «адрес владельца аккаунта»
  (подписчик бюджета `zero-spend-alarm`, занятие 00 и
  `lessons/INDEX.md`) и «верифицированный адрес»
  (SES-идентичность, занятия 15 и 20) — само значение адреса
  в репозитории не раскрыто.
- Выдуманные тестовые имена (не реальные люди): тестовый лид
  (занятия 08, 18), два тестовых лида с приоритетами
  (занятие 10).
- Имена реальных людей, телефоны, домашние адреса — отсутствуют
  (grep по всему дереву: ноль совпадений).
- Настоящих секретов, ключей доступа AWS и токенов нет.
  Единственное значение пароля в репозитории — пример для
  читателя в `lessons/17-cognito/README.md`, помеченный в тексте
  как пример (не пароль исходного прогона; тот не раскрывается
  и хранится только локально). Пароли и токены исходного
  прогона в git не попадают.
- Технические идентификаторы исходного прогона (не PII):
  ID API, пулов и клиентов Cognito, MessageId писем, эфемерные
  публичные IP удалённых EC2-инстансов занятий 03–04.

## Индекс ресурсов AWS для разработчиков — сборка 06.12.2026

### Источники

- 28 скиллов Agent Toolkit (копия в `skills/` этого репозитория): 4981 строка SKILL.md
  + 744 файла references/assets/scripts — всего 772 файла, забраны 06.12.2026.
- Доки Agent Toolkit (aws/agent-toolkit-for-aws, main), скачаны 06.12.2026:
  - setup.md (247 строк), setup-troubleshooting.md (107 строк), rules/aws-agent-rules.md (71 строка).
- Ссылки на docs.aws.amazon.com внутри скиллов — узлы `doc` в графе (читать целиком
  не обязательно, URL и название зафиксированы).

### Счётчики графа

- Скиллов: 28 / 28
- Доменов: 14 (+ корень AWS)
- Примеров: 193
- Hello-world: 6 (явных в скиллах мало; 4 из 6 помечены как имплицитные)
- Документов (doc-узлов): 402
- Всего узлов: 644, рёбер: 683
- Рёбра по типам: contains 42, example-of 199, related 54, requires 3, uses 385
- Файлов в репо: 120 (+ сам MANIFEST.md — итого 121; себя манифест не хэширует,
  хэш самого себя посчитать нельзя).

### Файлы и хэши (sha256)

| Файл | Байт | sha256 |
|---|---|---|
| `README.md` | 17060 | `2138160cb5ffc65e56b54d55e1e56f7df1e151887ae10ea2d79a8c387ee2c691` |
| `aws-study-plan-20-lessons.md` | 18631 | `576fd0b51976b2370553d343383832f3625a5b6cb32037f72662d537907df3ca` |
| `docs/aws-agent-rules.md` | 4107 | `f7246069033679ebb1e04a17e83571cccb35d2a511891b452b523966973bc286` |
| `docs/setup-troubleshooting.md` | 9248 | `4ba5ca83a857b7b23238c9bcde0ae894cbc4b547943a40b445b51bb6c50c6401` |
| `docs/setup.md` | 18772 | `3640b1f6dd3dd594b921ee9275c93edaa23567a6b7230c221ceef8882355e450` |
| `graph/INDEX.md` | 20252 | `543102bb5094d3d543f6dfda45190c3ee2ac9eb4bb34a3ef2b547f572edec42f` |
| `graph/knowledge-graph.json` | 419770 | `3bc2a3d3bae9fb59bb3f1f0e168804bfe467b4a29cd4c7b7a0d4b66ba1d43d97` |
| `lessons/00-budget-alarm/README.md` | 15107 | `bb3eee86637e5b8c588a600d30fd3fe129e4305523f7c754b67e5847c9a5c255` |
| `lessons/01-iam/README.md` | 44268 | `07eba75d44064eaec767e8ab9a096b7f2bc6fb92de03076f36f401815a903277` |
| `lessons/01-iam/lesson01.sh` | 32470 | `809b2a98fd5c4c69b3e7cff51c39178749bd9d6688cd101ed97c2471295996b1` |
| `lessons/01-iam/policy.json` | 366 | `db82b3f6723424ea9f6e1984e3ca9987b922be054d9657c242e7b48b393fb97a` |
| `lessons/01-iam/report-full.md` | 19727 | `b0a0ac49df9d3a377a5307be953e2c5c9dbf67f863c683b9546e0036d93355a5` |
| `lessons/01-iam/trust.json` | 219 | `9127f51a8372d15c133961d889b99500aa12427baba9f1cb8838290cdfd77986` |
| `lessons/02-s3/README.md` | 13587 | `b4913cb8494e3de187dc1445b28e57dd8b197a7d3b2e766a00bffa795c2abc4e` |
| `lessons/02-s3/index-v1.html` | 303 | `56f87155feb3df8122e5b1edf6c486d90b29e096a1f5bcff475ee01c7d76e790` |
| `lessons/02-s3/index-v2.html` | 327 | `b2a9868a051187fabd098a02f6e2964f56062bf2c121f573fe31e16ca16c3653` |
| `lessons/02-s3/lifecycle.json` | 307 | `ea6706363ca93c01398d4b3d48a84eefcdfd0a8143e69d4145eab76645a2ca80` |
| `lessons/02-s3/report-full.md` | 8231 | `502cf7133578f2765838f288239a747bba7e53456cfbe7c6ccb47c00f8e54783` |
| `lessons/03-ec2/README.md` | 10996 | `0db18e134a22de8f6826815f63018bf802cddb672b2dd6975569bd0a0d0cc6e5` |
| `lessons/03-ec2/lesson3-userdata.sh` | 470 | `7a243aba907c5f629c1a71857f219fc73778f1a1ac3d93dd18cd7d06461b7880` |
| `lessons/03-ec2/report-full.md` | 4874 | `159d753ee08bf602b3708573c9106e48055bc50ce79e6fc01b2607ca217e6d08` |
| `lessons/04-cloudwatch/README.md` | 11269 | `2a4855fb471c9435471bdbbaaea099a60dee82db12a23628e758a180295b614d` |
| `lessons/04-cloudwatch/lesson4-dashboard.json` | 447 | `df6ffc80b829879a65ddd56089f11b3a8684a88d3d83d8378a6b4da947c852c1` |
| `lessons/04-cloudwatch/lesson4-userdata.sh` | 1128 | `c2afbb71236fd9b127777e0c20d13ac3c33e443e95574f935d6d4d6c93d7ba9a` |
| `lessons/04-cloudwatch/report-full.md` | 10291 | `d4caa9e159a7b2637d9134fb21451c11ee9f785c0140f6d83cb2d08d740bb8f9` |
| `lessons/05-cli-toolkit/README.md` | 19548 | `66a43c3840746fd141bc0fb499ad0fb8a0b9b44a7f61fd0e5a671671f01ce275` |
| `lessons/05-cli-toolkit/report-full.md` | 11214 | `033e7187c32e680d3a4e01250cb75fe3b467d44e9a6fb540805d06905f67eecf` |
| `lessons/06-lambda/README.md` | 22475 | `9d50846197a5bcea63147ade646f7e73d4e2fced86de830b93796bc03888b75f` |
| `lessons/06-lambda/lambda_function.py` | 979 | `ba0cda0fd88164a49f535600a4c1fede609f96bc303b88d4f7caabd08fbf77ed` |
| `lessons/06-lambda/policy.json` | 562 | `fe473a6afc78d84e4732ffa1961515749a25e8a4c6e4ed871e556e3a85dd7f69` |
| `lessons/06-lambda/report-full.md` | 17091 | `e0ca25937f860bf7995af836bfcb70e3f0be15224ddf347af506776881773bdb` |
| `lessons/06-lambda/trust.json` | 194 | `337e225055e7f11b332ddbbf9b00d2e34b69ebcdceffaa7bffcb21297692dede` |
| `lessons/07-api-gateway/README.md` | 16391 | `7b3d41f1f44d5a31fda18c45e60e5044d720eb485c1416405f988c28c4d7ab62` |
| `lessons/07-api-gateway/lambda_function.py` | 222 | `fee86595e0bd6fa2daeef5b7c96f498e21d86e3e79c12281f05b7cb00372d356` |
| `lessons/07-api-gateway/policy.json` | 306 | `2cada7cea1787d1c4e966ed6b7a204b79f05e972e4a0a6780251dc318122b289` |
| `lessons/07-api-gateway/report-full.md` | 14090 | `032466310daadc55d55f6e584e39c9973b046cd44f8751aba5ea7177dc08c268` |
| `lessons/07-api-gateway/trust.json` | 194 | `337e225055e7f11b332ddbbf9b00d2e34b69ebcdceffaa7bffcb21297692dede` |
| `lessons/08-dynamodb/README.md` | 18297 | `ec24b4cab7f0743d23c9f04001ac978dda8d5c8ed21d43a76d0bf0278123e185` |
| `lessons/08-dynamodb/lambda_function.py` | 3152 | `7b2c8949dc7393dcb5593ddd495777743212f9bd16858c06ff510e15c5be9c34` |
| `lessons/08-dynamodb/policy.json` | 674 | `3a69f869fd99aadc56cad141839d9b7e9bde3d4e6dcc4a57b4b86dd782ea6cc3` |
| `lessons/08-dynamodb/report-full.md` | 24900 | `bf4ac1bbcb93dd8402907994f09daea0bf660fa0f2799cff174f5fe0b17f303e` |
| `lessons/08-dynamodb/trust.json` | 194 | `337e225055e7f11b332ddbbf9b00d2e34b69ebcdceffaa7bffcb21297692dede` |
| `lessons/09-sqs-eventbridge/README.md` | 20359 | `f69e6008c5f97fe90e0dcc8d53f8e3727482a866f82b336d5a7877ee497993a2` |
| `lessons/09-sqs-eventbridge/lambda_function.py` | 957 | `efe30dcf71c16dfca995f5ecb8769a2c1255d7f2805ed5657fa3d02272e46e49` |
| `lessons/09-sqs-eventbridge/policy.json` | 628 | `c4300ccfb5efa2804009f15277f5f1f9af7d67cc8fec2abcfc1070ab4adfca9e` |
| `lessons/09-sqs-eventbridge/report-full.md` | 19734 | `c44619682af08939e627d84d4575746f66d6023ae98c06d58f5073b4d7507f96` |
| `lessons/09-sqs-eventbridge/trust.json` | 194 | `337e225055e7f11b332ddbbf9b00d2e34b69ebcdceffaa7bffcb21297692dede` |
| `lessons/10-step-functions/README.md` | 21585 | `e8b80be035dbb91f57bc6c97b840756055f75ab30539a99d9bd4da158d9d8de8` |
| `lessons/10-step-functions/lesson10-respond.py` | 1186 | `9da5a18b943f1fb88939645f731ad033723838f3462baa5ba5a0ab22260457b6` |
| `lessons/10-step-functions/lesson10-score.py` | 871 | `1bcd2e556a16a252f5f1f6348d7e522f77da50c7c897d9a0ee75815f1ba103b1` |
| `lessons/10-step-functions/lesson10-triage.py` | 951 | `2e120b4fee0437d6c841b70389cd8d7e3acec4beca7b31c6acab90cc9852bc69` |
| `lessons/10-step-functions/payload.json` | 127 | `0da3bf50d92e811328dbd3ea5dbcd7220c461d2e762c87c6c08f25453797553b` |
| `lessons/10-step-functions/report-full.md` | 29676 | `8f12c677304253a34228b1faf798ffbb19c2d2603a2b77fa0e8ed31d34352e56` |
| `lessons/10-step-functions/state-machine.json` | 2650 | `85833042ca7567900942360f5cc44c63cfc116fd4c6eaf3ad03ae68fb05bfe56` |
| `lessons/11-athena-glue/README.md` | 21507 | `1617cac27d3d2cb0ae915be69e23baac5bacf5699ab36611c5be2beba501022e` |
| `lessons/11-athena-glue/lesson-calls.csv` | 517 | `82b043e679820c167efb9fda61b21e900c190b3b616d6bb60d405798e83a33aa` |
| `lessons/11-athena-glue/report-full.md` | 20549 | `58ebdac8f3483649c7d5c8a4078a034f6d6fb5495886a0cbed4bbcf74932ff2d` |
| `lessons/12-bedrock/README.md` | 12107 | `7b4f69472e5698b9e8de8c1b797ddd355394bba51cce33fb6f1dd2adf9bc7749` |
| `lessons/12-bedrock/report-full.md` | 21047 | `553de019f635a6d55905a5727da27e9c2e574ecf2c1b3d596c0bdcf0766e62d4` |
| `lessons/13-polly-transcribe/README.md` | 11138 | `8d251232b692351c2d5bea2a3e897032bc2198d8d4082a4fbb08e7cf6d588c43` |
| `lessons/13-polly-transcribe/report-full.md` | 19847 | `2686c3ef36e2d3c0a11abbb88dd0a3a4437a569bfc418f9cd7dc6d7f064a0add` |
| `lessons/14-rekognition-textract/README.md` | 17184 | `ab61d5748474f422133b63571ad8acfb5946b3d049a636a845079ab24a7c415f` |
| `lessons/14-rekognition-textract/document.png` | 33309 | `c3a390ac6298468dcce43f3df97f218d5385bae7c7b9cb9bc330f55add83a4fb` |
| `lessons/14-rekognition-textract/gen_images.py` | 2072 | `b7ef20e871e6177005d0c86d98b97ad308fe3cd27b8aa8f0301d6279ebac3a83` |
| `lessons/14-rekognition-textract/rekognition-labels.json` | 3950 | `0b8bedd52af5254aa20d4e9de24697ac86efb9ee827a35ab287e5a6d473f710d` |
| `lessons/14-rekognition-textract/report-full.md` | 25272 | `6b97ce14e81a8b99f9500b515c0c7ea1a0b2bd433b22cd684e3201a80a4080d2` |
| `lessons/14-rekognition-textract/shapes.png` | 4373 | `cb282ca10843168a6f888550d329bde49e5b6feecc5d04ecb589d79f0e877a98` |
| `lessons/14-rekognition-textract/textract-raw.json` | 29579 | `2bb0aaa7f6dd878bb58b75a5ded4cd692a53269d7e6d7397ff3c365eb755de70` |
| `lessons/15-ses-sns/README.md` | 15646 | `5e697476b89cfe70d65c2ed43a9cc94321db0e9ab4403f9fefcc6f0a3db56f83` |
| `lessons/15-ses-sns/report-full.md` | 25241 | `4ace7cdb8b30811e195cde7e7168bc4a3202f636a59f7263a1a36ffefc3b9125` |
| `lessons/15-ses-sns/ses15-send.json` | 492 | `8d0d3c89c06b05f46c6e3486fe238a4aee5d2d66e42a5afa617a2d6a741d2ca5` |
| `lessons/16-cloudfront/README.md` | 19431 | `c888b04bb2aa41af3d8c042f98822fb5251a3337ab4078675a6bf45fca6368b5` |
| `lessons/16-cloudfront/cf-dist.json` | 2558 | `7f88dfe4719c22a54d677f9628f9e3bcf83294538fb1eb220347a047d705f1ed` |
| `lessons/16-cloudfront/report-full.md` | 19334 | `67b8f94e7f8e95daacb0afd10e5c698feafedf8fcf8407f4bee31f11d8cc7e89` |
| `lessons/17-cognito/README.md` | 13706 | `0047918a6c2257ab3ba18f8dd616af3eeb99912b4453f191de1539271d504b66` |
| `lessons/17-cognito/report-full.md` | 14417 | `b19ae7184d423a40679428b7f8667907f9c56398ab1a900a6f5410fc1383c214` |
| `lessons/18-cdk-cloudformation/README.md` | 11726 | `da411d1debe263195afaba940e98557de8159999bda4d8586f67b244d8239274` |
| `lessons/18-cdk-cloudformation/cdk-app/Lesson18CdkStack.template.json` | 20707 | `c65101f6bc6dda1be345b6e20e008314f419a2a7a751896649b1930397f1e285` |
| `lessons/18-cdk-cloudformation/cdk-app/bin/lesson18-cdk.ts` | 484 | `c2f9ca4e12c78350f2043d9b7e5ffd4595fec20d99b3dcaedd86e3c235d09a72` |
| `lessons/18-cdk-cloudformation/cdk-app/cdk.json` | 6198 | `77d5a3b37431bdb32a40bbf674a509d4c5d8858b89325a0ef311ad794c53274c` |
| `lessons/18-cdk-cloudformation/cdk-app/lib/lambda/index.py` | 1568 | `d507e8a067315ced662d3b4f27358620761d6b2d55487a04b2da9c9b645d8f4b` |
| `lessons/18-cdk-cloudformation/cdk-app/lib/lesson18-cdk-stack.ts` | 2344 | `e7468ddf0b7c533e53f900f517d626ad3cd6e37f45d053e8bd9d780fb0fc7b28` |
| `lessons/18-cdk-cloudformation/cdk-app/package.json` | 471 | `e1ba8e64dade7b9451895760734355c22566d9494e4483f2b10cf7fc1c5312d1` |
| `lessons/18-cdk-cloudformation/report-full.md` | 18024 | `f9cb9bebe8b0171f816723f5cd9764746fa10d4726e8ee18aa843a035fd67d5c` |
| `lessons/18-cdk-cloudformation/template.yaml` | 18609 | `736a40fdd32f98f32efc4794c85a3eab8cc6eb3075e4c7128d8df31168bf1855` |
| `lessons/19-amplify-apprunner/README.md` | 12713 | `b9f8411a5447de33a4cd9e425e9b8878b997b250ad8716fa5d42685460931f6d` |
| `lessons/19-amplify-apprunner/report-full.md` | 18733 | `a90b68ed1be588e2e26e88f56b836f064ee3df2d720eac6a67f9ef3cc7b6063c` |
| `lessons/20-capstone/README.md` | 17524 | `dea095a398268bf3ec9ac637ba3b01fa58ccae85e33cd963d35c83b18128ec03` |
| `lessons/20-capstone/report-full.md` | 15061 | `c39f644c713be6d9b319c70daf8e3c7d84f81f8a162c82659049d1249f53f5ad` |
| `lessons/20-capstone/template.yaml` | 9639 | `46dd626649991c242516f4716e9f36740fd904aedda9067446009215bebc0ac7` |
| `lessons/INDEX.md` | 47305 | `8cdb46687c123ca629056ec4b7aeadcb68205522562d411ec4391ae5072d8c50` |
| `skills/README.md` | 1018 | `55e57ff6c45e479601a46634c8cca29384445f51c3d085ebe6e6ce5d8b15126c` |
| `skills/amazon-bedrock.md` | 47963 | `2ee266f52998c378e5ee08c6dd09772512c7ecfbf5d02cc52837a12db5851a95` |
| `skills/aws-ai-ml.md` | 106009 | `4ef6d3b201f1c33ca5cdcd911b8ecc410d05e13544f09e28b69f55e6987364b5` |
| `skills/aws-amplify.md` | 43107 | `6c04a4053e5abba345be0859e4f03c302e079e1d75c3d42603b0599355597b6e` |
| `skills/aws-app-monetization.md` | 60445 | `8261461ec94403d7a1a2aea17c22ecb0c2bae8f42fd05fad7ef002a048cec56c` |
| `skills/aws-auth.md` | 21833 | `5f6bdefa9ccc27d09b03ac0fb45caef70a28ca618bb95909581a277134513dd8` |
| `skills/aws-billing-and-cost-management.md` | 21229 | `6d8126cc020b27e4176bc54a32c6bbfa6616eb3bbde08fd9b8c161461e045946` |
| `skills/aws-cdk-blocks.md` | 20677 | `4fd1617682e80c786ae671d84a0e8f6df3d98ff25a7af7de807b11911419e6ef` |
| `skills/aws-cdk.md` | 18244 | `6d487cca8545effde187d6ed657820932c3108296e88a251475ff63a6eecea7b` |
| `skills/aws-cloudformation.md` | 33508 | `22df6da22f428531c01c99df32fb04ddf7cb2bd1129860462a784316eb362dae` |
| `skills/aws-compute.md` | 15296 | `235fbfd7c3007e95788cceea007a33d885dd4588d4ee998ce97992583b22f1b5` |
| `skills/aws-containers.md` | 19931 | `ec3b9fcb1c223d71f4c804afdd9a0e40c22d35b8eec64ec8b092265af518ebf3` |
| `skills/aws-database.md` | 30273 | `2f18c373e23687ab47a6250934de3ed553059a704fa6a7ee42f17850e22a0bad` |
| `skills/aws-deployment.md` | 17408 | `e9f2302e7c4b6993512c881be6b575bab4bd66868455a2f1a480968c99c95956` |
| `skills/aws-iam.md` | 19160 | `98fa45abc85dbdd9c06d0904ef76e074f363392772225ed6dcd0cc2a1e1d5f49` |
| `skills/aws-investigation.md` | 46314 | `c24c2c1b4aa73c131fb4aff425a8b3b492ac741eab95d2be6532ed131e90cdd1` |
| `skills/aws-messaging-and-streaming.md` | 26404 | `8c9c80f15c316f16b570a4814c7718b6ae001a9aa1196e70d56049767e363bf0` |
| `skills/aws-networking.md` | 23837 | `b79b1c43e5ee2929d01fd3b9fb76def6ddf280ada5f8116aff873a32e75aeb28` |
| `skills/aws-observability.md` | 84519 | `8e43985b555e69e7bf3d898f2286c92644bd801ef52a229d9e7f55796543a4e5` |
| `skills/aws-sdk-js-v3-usage.md` | 23355 | `3331fc6af801e27497f897efd72de8f38caefde496c9bea5bd0735b4bb43fc1e` |
| `skills/aws-sdk-python-usage.md` | 20503 | `c8f68184084fc98159e378f91e1a8a954f703897bfd43e3aaff5c21c1d94bab1` |
| `skills/aws-sdk-swift-usage.md` | 12942 | `5d7e0c1843f9965acb2622d75726937a2d12eacbafbc5ab30e0ef542873f5fac` |
| `skills/aws-security.md` | 26503 | `8deb5dd8e91048bcb0bafab2e149e464c551eb7f042f5d8bcfcb3009a150bdf8` |
| `skills/aws-serverless.md` | 61103 | `d37d06c9990fdbf70643b44428fa157b4763b4241fa0e37198f41eebd8fdefbb` |
| `skills/aws-storage.md` | 37563 | `a647cf60fef14ddfe5b2b29c35b769162abc430154d853520fa81a32635924ba` |
| `skills/aws-well-architected-review.md` | 52094 | `fa08a7452cc6c58b9d6236376efb0007ecfdad9cf1f83d258916dd5eccf8e3c4` |
| `skills/launch-with-aws.md` | 29675 | `947a74a5ba817fce0b89bff8987cd7afd6ea4137753295c7a7e88252fd350568` |
| `skills/ocr-document-processing-skill.md` | 42838 | `f026770394df45c7f2b6426e040cddfe373fbaeefce2623cfd689c7f5ef7f423` |
| `skills/signing-in-to-aws.md` | 24237 | `afa566bed4ce0b60c445189d026e4c7107ebf827cb5dde8466dcf3bafae7f1f0` |

### Проверка перед коммитом

- `graph/knowledge-graph.json` парсится, нет дублей id, нет висячих рёбер, нет пустых summary.
- Каждый скилл содержится ровно в одном домене (28/28).
- 2–3 страницы скиллов сверены с исходниками выборочно.
- Скан на секреты и персональные данные: личных адресов электронной
  почты, телефонов, домашних адресов и номеров карт в файлах репо
  нет; настоящих ключей и токенов нет. Остались только идентификаторы
  из раздела «Персональные данные и идентификаторы» выше:
  имена исходного прогона, служебные адреса AWS, тестовые адреса
  на example.com и пример пароля для читателя в занятии 17.

