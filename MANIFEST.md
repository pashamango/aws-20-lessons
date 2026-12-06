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

Проверено grep'ом по всему дереву (раунд 4 правок): личных
адресов электронной почты в репозитории нет. Бывший default
с личным адресом владельца исходного прогона в
`lessons/20-capstone/template.yaml` убран хотфиксом: параметр
`DigestEmail` — без default, свой адрес передаётся через
`--parameters` (проверено в дереве: значения адреса в шаблоне нет).

Что осталось в репозитории из идентификаторов:

- Имена исходного прогона — оставлены намеренно (раунд 2):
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
| `README.md` | 15978 | `cf06073f1d58e8a2a1212a2a1883fe193667f73d2072ab398df2ae94be27b20e` |
| `aws-study-plan-20-lessons.md` | 18623 | `7f5ed4d54c0ad05a879b69abd23d38d5e006a943ce60b49cebe54f92cbcaf01c` |
| `docs/aws-agent-rules.md` | 4107 | `f7246069033679ebb1e04a17e83571cccb35d2a511891b452b523966973bc286` |
| `docs/setup-troubleshooting.md` | 9248 | `4ba5ca83a857b7b23238c9bcde0ae894cbc4b547943a40b445b51bb6c50c6401` |
| `docs/setup.md` | 18803 | `4d21834580ef18cb50fae854456b8448a1951e1ca8d446643b738aec8e9c2fb7` |
| `graph/INDEX.md` | 20252 | `543102bb5094d3d543f6dfda45190c3ee2ac9eb4bb34a3ef2b547f572edec42f` |
| `graph/knowledge-graph.json` | 425422 | `474c05b8d1ef39b7916c1de3e6cfd6da949983e6c8212679a240167b37a2d1c1` |
| `lessons/00-budget-alarm/README.md` | 13883 | `3ef99cd6b2903db4eac76a9b293119484d313edead8db3ae3060f6044e5a1fed` |
| `lessons/01-iam/README.md` | 34534 | `08d6e28694003076b8e39ddc9828a478a73bdbd4304f1cc6dfee6aba9e4fb23d` |
| `lessons/01-iam/lesson01.sh` | 29027 | `b5bb18215f1e9fbfb71dc5a8f625232345c9dde98dfffd4dcc9fe9593a5d7037` |
| `lessons/01-iam/policy.json` | 366 | `db82b3f6723424ea9f6e1984e3ca9987b922be054d9657c242e7b48b393fb97a` |
| `lessons/01-iam/report-full.md` | 19727 | `b0a0ac49df9d3a377a5307be953e2c5c9dbf67f863c683b9546e0036d93355a5` |
| `lessons/01-iam/trust.json` | 219 | `9127f51a8372d15c133961d889b99500aa12427baba9f1cb8838290cdfd77986` |
| `lessons/02-s3/README.md` | 12950 | `f975b3394ba8cb8bee0a237a823da61fed0ea6b80889e729fca323b071c95ebe` |
| `lessons/02-s3/index-v1.html` | 303 | `56f87155feb3df8122e5b1edf6c486d90b29e096a1f5bcff475ee01c7d76e790` |
| `lessons/02-s3/index-v2.html` | 327 | `b2a9868a051187fabd098a02f6e2964f56062bf2c121f573fe31e16ca16c3653` |
| `lessons/02-s3/lifecycle.json` | 307 | `ea6706363ca93c01398d4b3d48a84eefcdfd0a8143e69d4145eab76645a2ca80` |
| `lessons/02-s3/report-full.md` | 8231 | `502cf7133578f2765838f288239a747bba7e53456cfbe7c6ccb47c00f8e54783` |
| `lessons/03-ec2/README.md` | 8887 | `da9285c064600e68c588d52b3069c02677ef86fcae77efc9d2336a18caaab3d0` |
| `lessons/03-ec2/lesson3-userdata.sh` | 470 | `7a243aba907c5f629c1a71857f219fc73778f1a1ac3d93dd18cd7d06461b7880` |
| `lessons/03-ec2/report-full.md` | 4874 | `159d753ee08bf602b3708573c9106e48055bc50ce79e6fc01b2607ca217e6d08` |
| `lessons/04-cloudwatch/README.md` | 11269 | `2a4855fb471c9435471bdbbaaea099a60dee82db12a23628e758a180295b614d` |
| `lessons/04-cloudwatch/lesson4-dashboard.json` | 447 | `df6ffc80b829879a65ddd56089f11b3a8684a88d3d83d8378a6b4da947c852c1` |
| `lessons/04-cloudwatch/lesson4-userdata.sh` | 1128 | `c2afbb71236fd9b127777e0c20d13ac3c33e443e95574f935d6d4d6c93d7ba9a` |
| `lessons/04-cloudwatch/report-full.md` | 10291 | `d4caa9e159a7b2637d9134fb21451c11ee9f785c0140f6d83cb2d08d740bb8f9` |
| `lessons/05-cli-toolkit/README.md` | 19359 | `06dcb5996aa868d310d6b6b1f660c996b4d2bc04bc18702bf2546788b3e895cb` |
| `lessons/05-cli-toolkit/report-full.md` | 11177 | `c39289219d0c0e694fd26a03e6d445187321cd229847adc4befbb23439307f62` |
| `lessons/06-lambda/README.md` | 22475 | `9d50846197a5bcea63147ade646f7e73d4e2fced86de830b93796bc03888b75f` |
| `lessons/06-lambda/lambda_function.py` | 979 | `ba0cda0fd88164a49f535600a4c1fede609f96bc303b88d4f7caabd08fbf77ed` |
| `lessons/06-lambda/policy.json` | 562 | `fe473a6afc78d84e4732ffa1961515749a25e8a4c6e4ed871e556e3a85dd7f69` |
| `lessons/06-lambda/report-full.md` | 17091 | `e0ca25937f860bf7995af836bfcb70e3f0be15224ddf347af506776881773bdb` |
| `lessons/06-lambda/trust.json` | 194 | `337e225055e7f11b332ddbbf9b00d2e34b69ebcdceffaa7bffcb21297692dede` |
| `lessons/07-api-gateway/README.md` | 16009 | `59c58313d4888fb28d93e63deaf9a68be0b950aa9d8c196ecc1287d4a913a0f3` |
| `lessons/07-api-gateway/lambda_function.py` | 222 | `fee86595e0bd6fa2daeef5b7c96f498e21d86e3e79c12281f05b7cb00372d356` |
| `lessons/07-api-gateway/policy.json` | 306 | `2cada7cea1787d1c4e966ed6b7a204b79f05e972e4a0a6780251dc318122b289` |
| `lessons/07-api-gateway/report-full.md` | 14090 | `032466310daadc55d55f6e584e39c9973b046cd44f8751aba5ea7177dc08c268` |
| `lessons/07-api-gateway/trust.json` | 194 | `337e225055e7f11b332ddbbf9b00d2e34b69ebcdceffaa7bffcb21297692dede` |
| `lessons/08-dynamodb/README.md` | 17883 | `a31c16ffbc98046065620f04571cc2e43910a370d9fc2f67362fdafe1dce1740` |
| `lessons/08-dynamodb/lambda_function.py` | 3152 | `7b2c8949dc7393dcb5593ddd495777743212f9bd16858c06ff510e15c5be9c34` |
| `lessons/08-dynamodb/policy.json` | 674 | `3a69f869fd99aadc56cad141839d9b7e9bde3d4e6dcc4a57b4b86dd782ea6cc3` |
| `lessons/08-dynamodb/report-full.md` | 24934 | `9eb63eae796466d5ea8a19f2ef9b50f9264c08773286db7bc01c996daba8d76e` |
| `lessons/08-dynamodb/trust.json` | 194 | `337e225055e7f11b332ddbbf9b00d2e34b69ebcdceffaa7bffcb21297692dede` |
| `lessons/09-sqs-eventbridge/README.md` | 20374 | `8a9d1b910487122a229500122db0cb6918a94899605c4c86877c7572bab34e1a` |
| `lessons/09-sqs-eventbridge/lambda_function.py` | 957 | `efe30dcf71c16dfca995f5ecb8769a2c1255d7f2805ed5657fa3d02272e46e49` |
| `lessons/09-sqs-eventbridge/policy.json` | 628 | `c4300ccfb5efa2804009f15277f5f1f9af7d67cc8fec2abcfc1070ab4adfca9e` |
| `lessons/09-sqs-eventbridge/report-full.md` | 19749 | `dbbef6c4b54b75d1961f5f34428a07bed93a73d3291c76e08cc208168d6f1f98` |
| `lessons/09-sqs-eventbridge/trust.json` | 194 | `337e225055e7f11b332ddbbf9b00d2e34b69ebcdceffaa7bffcb21297692dede` |
| `lessons/10-step-functions/README.md` | 20642 | `6239354aa95c58f5dc54444999ef013fccdb203af44ef309a1df64376043dbdc` |
| `lessons/10-step-functions/lesson10-respond.py` | 1186 | `9da5a18b943f1fb88939645f731ad033723838f3462baa5ba5a0ab22260457b6` |
| `lessons/10-step-functions/lesson10-score.py` | 871 | `1bcd2e556a16a252f5f1f6348d7e522f77da50c7c897d9a0ee75815f1ba103b1` |
| `lessons/10-step-functions/lesson10-triage.py` | 951 | `2e120b4fee0437d6c841b70389cd8d7e3acec4beca7b31c6acab90cc9852bc69` |
| `lessons/10-step-functions/payload.json` | 127 | `0da3bf50d92e811328dbd3ea5dbcd7220c461d2e762c87c6c08f25453797553b` |
| `lessons/10-step-functions/report-full.md` | 29489 | `fe91888188d9d6ff4236cbdb14527c288b44228b26165584e43035a703be2827` |
| `lessons/10-step-functions/state-machine.json` | 2650 | `85833042ca7567900942360f5cc44c63cfc116fd4c6eaf3ad03ae68fb05bfe56` |
| `lessons/11-athena-glue/README.md` | 19030 | `7b487549e027b6922bfd8e9a12b604a48bfcc64d0b15202eb918e9a130171b77` |
| `lessons/11-athena-glue/lesson-calls.csv` | 517 | `82b043e679820c167efb9fda61b21e900c190b3b616d6bb60d405798e83a33aa` |
| `lessons/11-athena-glue/report-full.md` | 18285 | `34ec9da93cea1e1f65d365583e5eab304a3ec16bc5b78e57dc81d0caee2f7cd1` |
| `lessons/12-bedrock/README.md` | 11134 | `a99f68454251f2e675ae0805396d6d691b0a4a094ba1df5128073b9b1d2392ec` |
| `lessons/12-bedrock/report-full.md` | 21064 | `980381313f7866d91319468ce36e992b353a5f3c78372a4e1911b3c469c47908` |
| `lessons/13-polly-transcribe/README.md` | 10869 | `51dcfe361c7a0d7973f54dd9b035e68d81e9b6cb5a3a19d84c3184667c53f8d4` |
| `lessons/13-polly-transcribe/report-full.md` | 19811 | `0a6f6dc6f3d2c03cd7ec82f5c8fe1be93ee723a9ed8788c0e18a66c1f205e851` |
| `lessons/14-rekognition-textract/README.md` | 15072 | `347199f09e953db72be82a04df971b623138de08629b8e2b714b27043d058d90` |
| `lessons/14-rekognition-textract/document.png` | 33309 | `c3a390ac6298468dcce43f3df97f218d5385bae7c7b9cb9bc330f55add83a4fb` |
| `lessons/14-rekognition-textract/gen_images.py` | 1551 | `760e46274bcfe5dba3b6adf7f2753cfe371fa724d13d512a1b4e4a00267b3727` |
| `lessons/14-rekognition-textract/rekognition-labels.json` | 3950 | `0b8bedd52af5254aa20d4e9de24697ac86efb9ee827a35ab287e5a6d473f710d` |
| `lessons/14-rekognition-textract/report-full.md` | 25223 | `d170125f90c778c628f4eb403a7b566619efba2ec46308d19a2c35131c5f3fbe` |
| `lessons/14-rekognition-textract/shapes.png` | 4373 | `cb282ca10843168a6f888550d329bde49e5b6feecc5d04ecb589d79f0e877a98` |
| `lessons/14-rekognition-textract/textract-raw.json` | 29579 | `2bb0aaa7f6dd878bb58b75a5ded4cd692a53269d7e6d7397ff3c365eb755de70` |
| `lessons/15-ses-sns/README.md` | 14702 | `a042135bf3dada576b3ef450924821b14cd2845bea7aa379ff3e2b74e048242c` |
| `lessons/15-ses-sns/report-full.md` | 25185 | `fc7b3919cbafba7d251f55da1f58bb60af64ac1fee73340645cb057fc2517032` |
| `lessons/15-ses-sns/ses15-send.json` | 487 | `bdb54ee616404c45cdb35eefff0a9dd864173b6a4e78edcaa478ae17d4d67565` |
| `lessons/16-cloudfront/README.md` | 19413 | `e4d5954a32de3805479223e092768eca0c64ddd5c88626db6f02a8ac67b89945` |
| `lessons/16-cloudfront/cf-dist.json` | 2558 | `7f88dfe4719c22a54d677f9628f9e3bcf83294538fb1eb220347a047d705f1ed` |
| `lessons/16-cloudfront/report-full.md` | 19334 | `67b8f94e7f8e95daacb0afd10e5c698feafedf8fcf8407f4bee31f11d8cc7e89` |
| `lessons/17-cognito/README.md` | 13698 | `878e45c90306565d9e6e3d99f76fcb63e26faebaaab793d84f6953554795b810` |
| `lessons/17-cognito/report-full.md` | 14437 | `74f2ebaea0c0cd803348cf8a33ae796bd3846e77763a032f3701ffad8c65739d` |
| `lessons/18-cdk-cloudformation/README.md` | 11378 | `a3aa5713d3a3751f000a789b5940ab375e16df42e37c4a862b430a64a3ed2f9f` |
| `lessons/18-cdk-cloudformation/cdk-app/Lesson18CdkStack.template.json` | 20707 | `c65101f6bc6dda1be345b6e20e008314f419a2a7a751896649b1930397f1e285` |
| `lessons/18-cdk-cloudformation/cdk-app/bin/lesson18-cdk.ts` | 286 | `1a73aa9d712ef1373278fbda63884168c3571cdaa486ce34f172e780f267e26f` |
| `lessons/18-cdk-cloudformation/cdk-app/cdk.json` | 6198 | `77d5a3b37431bdb32a40bbf674a509d4c5d8858b89325a0ef311ad794c53274c` |
| `lessons/18-cdk-cloudformation/cdk-app/lib/lambda/index.py` | 1568 | `d507e8a067315ced662d3b4f27358620761d6b2d55487a04b2da9c9b645d8f4b` |
| `lessons/18-cdk-cloudformation/cdk-app/lib/lesson18-cdk-stack.ts` | 2344 | `e7468ddf0b7c533e53f900f517d626ad3cd6e37f45d053e8bd9d780fb0fc7b28` |
| `lessons/18-cdk-cloudformation/cdk-app/package.json` | 471 | `e1ba8e64dade7b9451895760734355c22566d9494e4483f2b10cf7fc1c5312d1` |
| `lessons/18-cdk-cloudformation/report-full.md` | 17981 | `502d3b09a87446a4b41626a6e5b5137e978d2776b659c6c6c5a38e6a694e336d` |
| `lessons/18-cdk-cloudformation/template.yaml` | 18609 | `736a40fdd32f98f32efc4794c85a3eab8cc6eb3075e4c7128d8df31168bf1855` |
| `lessons/19-amplify-apprunner/README.md` | 11960 | `3dc23e5902259e9c2feb66934e17e79b0fc8a0b703b615b23538090708ab217e` |
| `lessons/19-amplify-apprunner/report-full.md` | 18736 | `d7be182798b043534c38e9e42008ebdbb575aee5f066ed2be6ef016c870c569f` |
| `lessons/20-capstone/README.md` | 16843 | `698fa75d399c9ec5933a75e074990288e4c608c0cbf9c00112827fc4a6679ad7` |
| `lessons/20-capstone/report-full.md` | 14196 | `4716c7ecd9d5856dbdac7eec0282790a43c7fa268f9e2c51f42a46c1103f3d97` |
| `lessons/20-capstone/template.yaml` | 9639 | `46dd626649991c242516f4716e9f36740fd904aedda9067446009215bebc0ac7` |
| `lessons/INDEX.md` | 46641 | `867f2fac747901d40fee6995d99dd538e6a57ba74f89998a4b94c7949e89d606` |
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

