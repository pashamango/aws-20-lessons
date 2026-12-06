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
| `README.md` | 16529 | `98f528ac62237e7b4bbf7f4504e257c916a47da68e1e7ba9ffed82eaf03b089e` |
| `aws-study-plan-20-lessons.md` | 18627 | `8b97ff111abd737ab42bee3639a64b675404b11aea76d2f85bc37b9f87d60c7d` |
| `docs/aws-agent-rules.md` | 4107 | `f7246069033679ebb1e04a17e83571cccb35d2a511891b452b523966973bc286` |
| `docs/setup-troubleshooting.md` | 9248 | `4ba5ca83a857b7b23238c9bcde0ae894cbc4b547943a40b445b51bb6c50c6401` |
| `docs/setup.md` | 18803 | `4d21834580ef18cb50fae854456b8448a1951e1ca8d446643b738aec8e9c2fb7` |
| `graph/INDEX.md` | 20252 | `543102bb5094d3d543f6dfda45190c3ee2ac9eb4bb34a3ef2b547f572edec42f` |
| `graph/knowledge-graph.json` | 425422 | `474c05b8d1ef39b7916c1de3e6cfd6da949983e6c8212679a240167b37a2d1c1` |
| `lessons/00-budget-alarm/README.md` | 12167 | `c0c50ad947133c0fc8971f8fe066080e62106f3e2c7c69d89ad9ccf855d35584` |
| `lessons/01-iam/README.md` | 30368 | `1bcb2ec313e684dcff37706af55e628ea264ba3bb66340d5890d65c07bf07096` |
| `lessons/01-iam/lesson01.sh` | 17661 | `71296c978233ea1a779429bf8970b8cb5084e9cb80954427724c6e0b6d44aff4` |
| `lessons/01-iam/policy.json` | 374 | `c5d0e7985702cd6909ad3ba88093284d69a1491d6a3e648decaa9afb55a04e19` |
| `lessons/01-iam/report-full.md` | 19727 | `b0a0ac49df9d3a377a5307be953e2c5c9dbf67f863c683b9546e0036d93355a5` |
| `lessons/01-iam/trust.json` | 219 | `9127f51a8372d15c133961d889b99500aa12427baba9f1cb8838290cdfd77986` |
| `lessons/02-s3/README.md` | 12198 | `c5c59df74ba7a50513a6d01aa7f3096a7928e8f17cc624a3c47bc9ddde025b8c` |
| `lessons/02-s3/index-v1.html` | 303 | `56f87155feb3df8122e5b1edf6c486d90b29e096a1f5bcff475ee01c7d76e790` |
| `lessons/02-s3/index-v2.html` | 327 | `b2a9868a051187fabd098a02f6e2964f56062bf2c121f573fe31e16ca16c3653` |
| `lessons/02-s3/lifecycle.json` | 307 | `ea6706363ca93c01398d4b3d48a84eefcdfd0a8143e69d4145eab76645a2ca80` |
| `lessons/02-s3/report-full.md` | 8231 | `502cf7133578f2765838f288239a747bba7e53456cfbe7c6ccb47c00f8e54783` |
| `lessons/03-ec2/README.md` | 8608 | `68abdcd63b7b068a8a527bf887218c4e742b9a5df8c73037696b6aa9e7157742` |
| `lessons/03-ec2/lesson3-userdata.sh` | 470 | `7a243aba907c5f629c1a71857f219fc73778f1a1ac3d93dd18cd7d06461b7880` |
| `lessons/03-ec2/report-full.md` | 4874 | `159d753ee08bf602b3708573c9106e48055bc50ce79e6fc01b2607ca217e6d08` |
| `lessons/04-cloudwatch/README.md` | 11591 | `24318177d4c285423495bf34f09ae4147edca1729661964c59a1891df1635cba` |
| `lessons/04-cloudwatch/lesson4-dashboard.json` | 447 | `df6ffc80b829879a65ddd56089f11b3a8684a88d3d83d8378a6b4da947c852c1` |
| `lessons/04-cloudwatch/lesson4-userdata.sh` | 1128 | `c2afbb71236fd9b127777e0c20d13ac3c33e443e95574f935d6d4d6c93d7ba9a` |
| `lessons/04-cloudwatch/report-full.md` | 10401 | `a5cc32b4ff3e3ad083566bf822de8d5c118dfaa99698ae1c0849bcfb748473c0` |
| `lessons/05-cli-toolkit/README.md` | 19172 | `8112a14b112e1e1f18cb13764eb718ee8d42d008b9d2ddbe21ed789fb1e60e6a` |
| `lessons/05-cli-toolkit/report-full.md` | 11177 | `c39289219d0c0e694fd26a03e6d445187321cd229847adc4befbb23439307f62` |
| `lessons/06-lambda/README.md` | 20286 | `e084e1e3198643aa7bc149164353d5d63a3259af08bba0ea02e38b7611dcf632` |
| `lessons/06-lambda/lambda_function.py` | 992 | `802c6438f1d308f29a71178ad0f103fa657c77a98b05109ccffa1a08299adb07` |
| `lessons/06-lambda/policy.json` | 565 | `14a050dc3402e5174c558965468f98cba831f93a19888edceb32b3a5f82504ac` |
| `lessons/06-lambda/report-full.md` | 17091 | `e0ca25937f860bf7995af836bfcb70e3f0be15224ddf347af506776881773bdb` |
| `lessons/06-lambda/trust.json` | 194 | `337e225055e7f11b332ddbbf9b00d2e34b69ebcdceffaa7bffcb21297692dede` |
| `lessons/07-api-gateway/README.md` | 13473 | `97c563538c7ee8f96f7afb44d96b92e87ac92cf5fdf668aaf75b9e6e1f19a994` |
| `lessons/07-api-gateway/lambda_function.py` | 222 | `fee86595e0bd6fa2daeef5b7c96f498e21d86e3e79c12281f05b7cb00372d356` |
| `lessons/07-api-gateway/policy.json` | 301 | `17932e56f37fe9c76fad4b1c93f54490e9b790af8c8fad8c13a4f42d24a3636a` |
| `lessons/07-api-gateway/report-full.md` | 14090 | `032466310daadc55d55f6e584e39c9973b046cd44f8751aba5ea7177dc08c268` |
| `lessons/07-api-gateway/trust.json` | 194 | `337e225055e7f11b332ddbbf9b00d2e34b69ebcdceffaa7bffcb21297692dede` |
| `lessons/08-dynamodb/README.md` | 15402 | `a0865c46693eb8b1c0575733e3256f53e01374c0164b3667275790ef445123a7` |
| `lessons/08-dynamodb/lambda_function.py` | 3152 | `7b2c8949dc7393dcb5593ddd495777743212f9bd16858c06ff510e15c5be9c34` |
| `lessons/08-dynamodb/policy.json` | 659 | `a82a8651c2ed763319ecac933a81a97be4ac97f4bd3edfc0bafd7af13096354e` |
| `lessons/08-dynamodb/report-full.md` | 24934 | `9eb63eae796466d5ea8a19f2ef9b50f9264c08773286db7bc01c996daba8d76e` |
| `lessons/08-dynamodb/trust.json` | 194 | `337e225055e7f11b332ddbbf9b00d2e34b69ebcdceffaa7bffcb21297692dede` |
| `lessons/09-sqs-eventbridge/README.md` | 17328 | `6f5d71b77f2726e36ae1f9f1a6557a4de5f9e2263cada0fd0b3e4a8b4afea594` |
| `lessons/09-sqs-eventbridge/lambda_function.py` | 957 | `efe30dcf71c16dfca995f5ecb8769a2c1255d7f2805ed5657fa3d02272e46e49` |
| `lessons/09-sqs-eventbridge/policy.json` | 613 | `ee306eb51c6043d5d71685ff0ae16515e2a178e32bdd4d7e0ddc114778d3e2de` |
| `lessons/09-sqs-eventbridge/report-full.md` | 19749 | `dbbef6c4b54b75d1961f5f34428a07bed93a73d3291c76e08cc208168d6f1f98` |
| `lessons/09-sqs-eventbridge/trust.json` | 194 | `337e225055e7f11b332ddbbf9b00d2e34b69ebcdceffaa7bffcb21297692dede` |
| `lessons/10-step-functions/README.md` | 17153 | `01ddc8ed443f89cda5e4fb8d793cad522b795507d3c703ca142597cad37c51eb` |
| `lessons/10-step-functions/lesson10-respond.py` | 1186 | `9da5a18b943f1fb88939645f731ad033723838f3462baa5ba5a0ab22260457b6` |
| `lessons/10-step-functions/lesson10-score.py` | 871 | `1bcd2e556a16a252f5f1f6348d7e522f77da50c7c897d9a0ee75815f1ba103b1` |
| `lessons/10-step-functions/lesson10-triage.py` | 951 | `2e120b4fee0437d6c841b70389cd8d7e3acec4beca7b31c6acab90cc9852bc69` |
| `lessons/10-step-functions/payload.json` | 127 | `0da3bf50d92e811328dbd3ea5dbcd7220c461d2e762c87c6c08f25453797553b` |
| `lessons/10-step-functions/report-full.md` | 29489 | `fe91888188d9d6ff4236cbdb14527c288b44228b26165584e43035a703be2827` |
| `lessons/10-step-functions/state-machine.json` | 2635 | `a6a8f6ac5b1a62fcacdc73c759a2af21c00b8f6b4e36ed7ea31337b7e73c4503` |
| `lessons/11-athena-glue/README.md` | 17416 | `94953d68b527ec077c0f42a3dbed57592552a0bdc01403250a754ee05a471a43` |
| `lessons/11-athena-glue/lesson-calls.csv` | 517 | `82b043e679820c167efb9fda61b21e900c190b3b616d6bb60d405798e83a33aa` |
| `lessons/11-athena-glue/report-full.md` | 18285 | `34ec9da93cea1e1f65d365583e5eab304a3ec16bc5b78e57dc81d0caee2f7cd1` |
| `lessons/12-bedrock/README.md` | 10744 | `ec0ab0baad665d32859400f374c04d89475362473632b0ae30e4b99279c429ce` |
| `lessons/12-bedrock/report-full.md` | 21064 | `980381313f7866d91319468ce36e992b353a5f3c78372a4e1911b3c469c47908` |
| `lessons/13-polly-transcribe/README.md` | 10695 | `0d3af42c448d56d38d5ba8bdee42da189468aa5b13d367154c73e3c277a9f11a` |
| `lessons/13-polly-transcribe/report-full.md` | 19811 | `0a6f6dc6f3d2c03cd7ec82f5c8fe1be93ee723a9ed8788c0e18a66c1f205e851` |
| `lessons/14-rekognition-textract/README.md` | 12912 | `ce38c9226d9896c49e20db006edb60eb399d8a8e2ab4b9857576557dddcb9d3f` |
| `lessons/14-rekognition-textract/document.png` | 33309 | `c3a390ac6298468dcce43f3df97f218d5385bae7c7b9cb9bc330f55add83a4fb` |
| `lessons/14-rekognition-textract/gen_images.py` | 1114 | `b34bc292a2d0655d28797540663f7d52cfe688f87a9c39d9fce566ab96f14d9c` |
| `lessons/14-rekognition-textract/rekognition-labels.json` | 3950 | `0b8bedd52af5254aa20d4e9de24697ac86efb9ee827a35ab287e5a6d473f710d` |
| `lessons/14-rekognition-textract/report-full.md` | 24542 | `bbdcbd35d2b6275536cef98fa26476fd49c1e0d377daf9f73da6c70340730169` |
| `lessons/14-rekognition-textract/shapes.png` | 4373 | `cb282ca10843168a6f888550d329bde49e5b6feecc5d04ecb589d79f0e877a98` |
| `lessons/14-rekognition-textract/textract-raw.json` | 29579 | `2bb0aaa7f6dd878bb58b75a5ded4cd692a53269d7e6d7397ff3c365eb755de70` |
| `lessons/15-ses-sns/README.md` | 14732 | `be2dd1eb787b2087378d3363f2a60363aee5cddc5d006f4c5400239fb0f911ec` |
| `lessons/15-ses-sns/report-full.md` | 25185 | `fc7b3919cbafba7d251f55da1f58bb60af64ac1fee73340645cb057fc2517032` |
| `lessons/15-ses-sns/ses15-send.json` | 487 | `bdb54ee616404c45cdb35eefff0a9dd864173b6a4e78edcaa478ae17d4d67565` |
| `lessons/16-cloudfront/README.md` | 17742 | `58faf9b40a5af54bdeefc04cc5afeb8747ba0c29da85f665232f4217d5fc27da` |
| `lessons/16-cloudfront/cf-dist.json` | 2558 | `7f88dfe4719c22a54d677f9628f9e3bcf83294538fb1eb220347a047d705f1ed` |
| `lessons/16-cloudfront/report-full.md` | 19334 | `67b8f94e7f8e95daacb0afd10e5c698feafedf8fcf8407f4bee31f11d8cc7e89` |
| `lessons/17-cognito/README.md` | 13713 | `5aecfd18c0b0483462423ed6b12ad8e9ad9f7c71054a8553d5da8b6b54d7bdcf` |
| `lessons/17-cognito/report-full.md` | 14437 | `74f2ebaea0c0cd803348cf8a33ae796bd3846e77763a032f3701ffad8c65739d` |
| `lessons/18-cdk-cloudformation/README.md` | 9470 | `55671369503de1ee6ef2c46f2522c85a1fdf2fe9c64828530fe27a196abab9c5` |
| `lessons/18-cdk-cloudformation/cdk-app/Lesson18CdkStack.template.json` | 20707 | `c65101f6bc6dda1be345b6e20e008314f419a2a7a751896649b1930397f1e285` |
| `lessons/18-cdk-cloudformation/cdk-app/bin/lesson18-cdk.ts` | 286 | `1a73aa9d712ef1373278fbda63884168c3571cdaa486ce34f172e780f267e26f` |
| `lessons/18-cdk-cloudformation/cdk-app/cdk.json` | 6198 | `77d5a3b37431bdb32a40bbf674a509d4c5d8858b89325a0ef311ad794c53274c` |
| `lessons/18-cdk-cloudformation/cdk-app/lib/lambda/index.py` | 1568 | `d507e8a067315ced662d3b4f27358620761d6b2d55487a04b2da9c9b645d8f4b` |
| `lessons/18-cdk-cloudformation/cdk-app/lib/lesson18-cdk-stack.ts` | 2344 | `e7468ddf0b7c533e53f900f517d626ad3cd6e37f45d053e8bd9d780fb0fc7b28` |
| `lessons/18-cdk-cloudformation/cdk-app/package.json` | 471 | `e1ba8e64dade7b9451895760734355c22566d9494e4483f2b10cf7fc1c5312d1` |
| `lessons/18-cdk-cloudformation/report-full.md` | 17981 | `502d3b09a87446a4b41626a6e5b5137e978d2776b659c6c6c5a38e6a694e336d` |
| `lessons/18-cdk-cloudformation/template.yaml` | 17677 | `4312a920f213d80e6c682085467da3ec030841dadc0329d39026f28a4c498a4a` |
| `lessons/19-amplify-apprunner/README.md` | 11257 | `2fb6ca996b2a79bb18b1224b980c7b8ed1eda8559cd0098a41c3fe28813ba8b2` |
| `lessons/19-amplify-apprunner/report-full.md` | 18736 | `d7be182798b043534c38e9e42008ebdbb575aee5f066ed2be6ef016c870c569f` |
| `lessons/20-capstone/README.md` | 13564 | `93e3610a5467d5b002467ff2316c7e688e61970e128521213ef099427db879de` |
| `lessons/20-capstone/report-full.md` | 13330 | `e4ab91334a5263d2f589d0f5e8f7ee9fb2c0612388b44626bedd17429b875852` |
| `lessons/20-capstone/template.yaml` | 9639 | `46dd626649991c242516f4716e9f36740fd904aedda9067446009215bebc0ac7` |
| `lessons/INDEX.md` | 45714 | `737aaeb99c51a13b1f234c6c50becc55475cb92897b7741ba376245f8ab5fb5f` |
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

