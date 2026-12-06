# amazon.git — MANIFEST (без PII)

Репозиторий-процессор, а не хранилище. PII здесь нет и не будет.

## Инвентарь аккаунта (без персональных данных)

Полный инвентарь аккаунта (адреса, платёжные средства, заказы, списки,
подписки) хранится во внутреннем хранилище офиса и в репозиторий
не публикуется.

AWS-аккаунт курса: Hack Temple, ID 719388800987, регион us-east-2,
профиль CLI `hack-temple`; Agent Toolkit установлен 05.12.2026
(AWS CLI 2.43.3, MCP `aws-mcp`, 28 скиллов); бюджет-аларм
`zero-spend-alarm`: лимит $0.01/мес, траты $0.00 на 05.12.2026.

## Индекс ресурсов AWS для разработчиков — сборка 06.12.2026

### Источники

- 28 скиллов Agent Toolkit (локальная копия, `~/.agents/skills/`): 4981 строка SKILL.md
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
- Файлов в репо: 98 (+ сам MANIFEST.md — итого 99; себя манифест не хэширует,
  хэш самого себя посчитать нельзя).

### Файлы и хэши (sha256)

| Файл | Байт | sha256 |
|---|---|---|
| `README.md` | 11777 | `b3e148cbeacf352e67c5ebf887f3a2177684c0f274ffe02830e2768c0106f82f` |
| `aws-study-plan-20-lessons.md` | 18094 | `edd273a188a453e859abd833537bde41c66bcf87177ea0436f38806ddc81f1c8` |
| `docs/aws-agent-rules.md` | 4107 | `f7246069033679ebb1e04a17e83571cccb35d2a511891b452b523966973bc286` |
| `docs/setup-troubleshooting.md` | 9248 | `4ba5ca83a857b7b23238c9bcde0ae894cbc4b547943a40b445b51bb6c50c6401` |
| `docs/setup.md` | 14346 | `fc4d0ad783c7ccc6951651e0ce9e9f571a75c368b6b5e8087512487423cbbad7` |
| `graph/INDEX.md` | 20252 | `543102bb5094d3d543f6dfda45190c3ee2ac9eb4bb34a3ef2b547f572edec42f` |
| `graph/knowledge-graph.json` | 425422 | `474c05b8d1ef39b7916c1de3e6cfd6da949983e6c8212679a240167b37a2d1c1` |
| `lessons/01-iam/README.md` | 21956 | `b0a4b7aa7d90c9d31a2052ee02f021640f179f35d11328a2b69216d8cc72480c` |
| `lessons/01-iam/report-full.md` | 19676 | `aec23aa4a930a6fe8c207cc564f7d7fc929c4280334827941a56fe4fde0b3882` |
| `lessons/02-s3/README.md` | 10111 | `1be9b8c4f64dc5553da339b8a68a0451203597243158f1f4eea889867f646944` |
| `lessons/02-s3/report-full.md` | 7741 | `4cdc855200d670551db80ed86eeb84dba4bc82f491714307c6b043dae339f7ed` |
| `lessons/03-ec2/README.md` | 6972 | `f37b4d809224fb7b73b629dbb8803ea59665641c3fa7aeb1f7d786c1b8abc2c4` |
| `lessons/03-ec2/report-full.md` | 4887 | `d083a07257400722e796f41ddd5ccf63cd88de90d835868adf2aeaf4cb220f1f` |
| `lessons/04-cloudwatch/README.md` | 10206 | `89eea0bcb283d16382e90c3f8eb05828b409d8abb884560ac1a9a9ced4598a3c` |
| `lessons/04-cloudwatch/report-full.md` | 8657 | `40f3a28bbba461daf9a1e2769ac03d37b7ba9b1a4cd6232f396b106217131b30` |
| `lessons/05-cli-toolkit/README.md` | 18544 | `40d9a4d976007fdaa53706dfa060130f49efa751422a9975a85067f641e27ab5` |
| `lessons/05-cli-toolkit/report-full.md` | 11377 | `ae92cf2cb4eb179853a03c1e9c08efc5f73736d44929ef9508dd7ad3349735ce` |
| `lessons/06-lambda/README.md` | 18547 | `35b4b9279dbb2cfce609c3a9b6f74f8940fad43fb1dda1c915fc6976e8c74b2c` |
| `lessons/06-lambda/lambda_function.py` | 992 | `802c6438f1d308f29a71178ad0f103fa657c77a98b05109ccffa1a08299adb07` |
| `lessons/06-lambda/report-full.md` | 16830 | `fbeb1659190c31e2a8a58aa495de008c1065c18383b4e4a03ca679392c963a11` |
| `lessons/07-api-gateway/README.md` | 10268 | `13b8d5f2b66c55f3920fde608c2d1cacc45902853f9b679fd2b038235d07c319` |
| `lessons/07-api-gateway/lambda_function.py` | 222 | `fee86595e0bd6fa2daeef5b7c96f498e21d86e3e79c12281f05b7cb00372d356` |
| `lessons/07-api-gateway/report-full.md` | 14052 | `0bcede66c365e2242b7a6078dbffff7be4132bb9066fdf8c72d89f758d4bffb5` |
| `lessons/08-dynamodb/README.md` | 12980 | `a6a6a9806673b4bdf408a3ee568b5be20136ce103a3b0da3f16956fb3c4043c3` |
| `lessons/08-dynamodb/lambda_function.py` | 3152 | `7b2c8949dc7393dcb5593ddd495777743212f9bd16858c06ff510e15c5be9c34` |
| `lessons/08-dynamodb/report-full.md` | 24901 | `63f901576d74b553c1ee44c736645175d72e299676af10555ca201c3a7cd9564` |
| `lessons/09-sqs-eventbridge/README.md` | 15976 | `385bc65db699d2e672bbfadfa0f615dde871bc1d2c704c40626398aa93e678f0` |
| `lessons/09-sqs-eventbridge/lambda_function.py` | 957 | `efe30dcf71c16dfca995f5ecb8769a2c1255d7f2805ed5657fa3d02272e46e49` |
| `lessons/09-sqs-eventbridge/report-full.md` | 18921 | `85734467677c816f753d2328cf8448d935b6fceec65e7c76942630f4cdff9070` |
| `lessons/10-step-functions/README.md` | 14945 | `a3979103520f5e9c9570a66db92edfe9ece7e4497095dc6eec984f15ec8326f7` |
| `lessons/10-step-functions/lesson10-respond.py` | 1186 | `9da5a18b943f1fb88939645f731ad033723838f3462baa5ba5a0ab22260457b6` |
| `lessons/10-step-functions/lesson10-score.py` | 871 | `1bcd2e556a16a252f5f1f6348d7e522f77da50c7c897d9a0ee75815f1ba103b1` |
| `lessons/10-step-functions/lesson10-triage.py` | 951 | `2e120b4fee0437d6c841b70389cd8d7e3acec4beca7b31c6acab90cc9852bc69` |
| `lessons/10-step-functions/report-full.md` | 27415 | `21e305e5fa68f4d8c0e73a3e30d2daa01889b9083dea1f2c50b4a77a51c8670e` |
| `lessons/10-step-functions/state-machine.json` | 2635 | `a6a8f6ac5b1a62fcacdc73c759a2af21c00b8f6b4e36ed7ea31337b7e73c4503` |
| `lessons/11-athena-glue/README.md` | 12894 | `835377d16eba15d16bba8ad232f74e2373dd319740eb56243010b8eb60b3ffc8` |
| `lessons/11-athena-glue/lesson-calls.csv` | 517 | `82b043e679820c167efb9fda61b21e900c190b3b616d6bb60d405798e83a33aa` |
| `lessons/11-athena-glue/report-full.md` | 17107 | `719b1d6ff9b836514c5585871cfe6ea5a85de811370e793f6123d3a1cfa41468` |
| `lessons/12-bedrock/README.md` | 10404 | `ae96956aa07169575efe39a0789aec36cc4f1509bc8cc28aa865e7baab7ff5f2` |
| `lessons/12-bedrock/report-full.md` | 20634 | `8f4a213c39b8f287ba34b398f7539f9d7249c60790124e7d5a665017116dc692` |
| `lessons/13-polly-transcribe/README.md` | 10444 | `257c9d32a6a7a64f476653e53bb81331ba5667918cb64e51fbbb01d61b0fff21` |
| `lessons/13-polly-transcribe/report-full.md` | 19558 | `088997925836482005476bc590511e9a882cc17ca64f7695547dda658e1a8028` |
| `lessons/14-rekognition-textract/README.md` | 12669 | `38c5a0ebaedb0c134273c9fba35cfee1813c3b3e164adba509f098c03faaf3bc` |
| `lessons/14-rekognition-textract/document.png` | 33309 | `c3a390ac6298468dcce43f3df97f218d5385bae7c7b9cb9bc330f55add83a4fb` |
| `lessons/14-rekognition-textract/gen_images.py` | 1114 | `b34bc292a2d0655d28797540663f7d52cfe688f87a9c39d9fce566ab96f14d9c` |
| `lessons/14-rekognition-textract/rekognition-labels.json` | 3950 | `0b8bedd52af5254aa20d4e9de24697ac86efb9ee827a35ab287e5a6d473f710d` |
| `lessons/14-rekognition-textract/report-full.md` | 24207 | `ae135f77ae167aad90b53971b6f43acf38b8b44bd7b77007d771d9c1e86bd1c0` |
| `lessons/14-rekognition-textract/shapes.png` | 4373 | `cb282ca10843168a6f888550d329bde49e5b6feecc5d04ecb589d79f0e877a98` |
| `lessons/14-rekognition-textract/textract-raw.json` | 29579 | `2bb0aaa7f6dd878bb58b75a5ded4cd692a53269d7e6d7397ff3c365eb755de70` |
| `lessons/15-ses-sns/README.md` | 14358 | `8333f66424fa6f6618b118de8fdd1ab626b96f44d4c5fb71d306944aa9666f43` |
| `lessons/15-ses-sns/report-full.md` | 25653 | `9408720e9c9441635f978851d1c19ecb6ea575be73c046987321cee18a94a64d` |
| `lessons/16-cloudfront/README.md` | 12021 | `cd282be02c8c444ea46986dfb7e7ad288e5895a988440379f0111baba524753b` |
| `lessons/16-cloudfront/report-full.md` | 19345 | `d02d420f2ace888b7cf38baa85177af270ffa54dac14ead7414e1e9799839b50` |
| `lessons/17-cognito/README.md` | 12074 | `b7a40cd13e292a252429f58c67f80d53ea9f210c1d640fb471bcdfe54453a775` |
| `lessons/17-cognito/report-full.md` | 14358 | `6da60a8ea5856f5cafdb58d45c72fa6738edf9bb845a4a3d35a3adfe294fd9a3` |
| `lessons/18-cdk-cloudformation/README.md` | 9283 | `e5c2b1fd3d4b79b22173595c4eedd60003e382a04af86f6d8adffa72802744c1` |
| `lessons/18-cdk-cloudformation/cdk-app/Lesson18CdkStack.template.json` | 20707 | `c65101f6bc6dda1be345b6e20e008314f419a2a7a751896649b1930397f1e285` |
| `lessons/18-cdk-cloudformation/cdk-app/bin/lesson18-cdk.ts` | 286 | `1a73aa9d712ef1373278fbda63884168c3571cdaa486ce34f172e780f267e26f` |
| `lessons/18-cdk-cloudformation/cdk-app/cdk.json` | 6198 | `77d5a3b37431bdb32a40bbf674a509d4c5d8858b89325a0ef311ad794c53274c` |
| `lessons/18-cdk-cloudformation/cdk-app/lib/lambda/index.py` | 1568 | `d507e8a067315ced662d3b4f27358620761d6b2d55487a04b2da9c9b645d8f4b` |
| `lessons/18-cdk-cloudformation/cdk-app/lib/lesson18-cdk-stack.ts` | 2344 | `e7468ddf0b7c533e53f900f517d626ad3cd6e37f45d053e8bd9d780fb0fc7b28` |
| `lessons/18-cdk-cloudformation/cdk-app/package.json` | 471 | `e1ba8e64dade7b9451895760734355c22566d9494e4483f2b10cf7fc1c5312d1` |
| `lessons/18-cdk-cloudformation/report-full.md` | 17845 | `6f3844f60f5041bc975bcf9d0790dbc30c0d5e4649f3b0dabd1d13d0b6cfa2e5` |
| `lessons/18-cdk-cloudformation/template.yaml` | 17677 | `4312a920f213d80e6c682085467da3ec030841dadc0329d39026f28a4c498a4a` |
| `lessons/19-amplify-apprunner/README.md` | 9482 | `51d3e4d2fd2a87b13e349145f252f5f52bc75089dd0c4d82494719c6c2db28d5` |
| `lessons/19-amplify-apprunner/report-full.md` | 18605 | `2e04334ffb164eacad146716a7a5593d66b11b96a5e850cabd802129a0dde3e6` |
| `lessons/20-capstone/README.md` | 9950 | `49546b0d886abb33d08e8cdab550c98a8ed957e3b2610cabb98e7f9a9be7808d` |
| `lessons/20-capstone/report-full.md` | 12025 | `63add44b764a7d4ee1b427e08fa6174929b73a2db3d466198304ee2ec74be910` |
| `lessons/20-capstone/template.yaml` | 9606 | `f9bb185a4c5b9c3a889f2eb7ea7d00bed754b9262f9f5cb842c71d4c704c468c` |
| `lessons/INDEX.md` | 38814 | `c9cc426e1a264d763a555a1100614f4e7ed2777655af602d54effb8289ab5298` |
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
| `skills/aws-database.md` | 30343 | `b2fb6c6c6fffcf8ba35bb11b0a5b48d1fae8783f381e2d427732726023b8f41f` |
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
- PII-скан: секретов, ключей, телефонов, адресов, номеров карт в файлах репо нет.

## Следующий шаг процессора

1. Официальный экспорт истории Amazon (Privacy Central / Request Your Data)
   — файл во внутреннем хранилище, парсер в репозитории курса.
2. Сроки карт, Login & security, подписки, Subscribe & Save, Digital Orders.
3. Занятия по плану изучения AWS (20 занятий) — исполнение hello-world агентами.

