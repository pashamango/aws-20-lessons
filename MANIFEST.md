# MANIFEST — опись репозитория

Опись файлов репозитория: что где лежит, источники, счётчики и хэши
(sha256). Секретов, ключей, телефонов, адресов и номеров карт в файлах
репозитория нет.

## Аккаунт курса

AWS-аккаунт, на котором пройден курс: ID 719388800987, регион us-east-2,
профиль CLI `hack-temple`; Agent Toolkit установлен 05.12.2026
(AWS CLI 2.43.3, MCP `aws-mcp`, 28 скиллов); бюджет-аларм
`zero-spend-alarm`: лимит $0.01/мес, траты $0.00 на 05.12.2026.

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
- Файлов в репо: 119 (+ сам MANIFEST.md — итого 120; себя манифест не хэширует,
  хэш самого себя посчитать нельзя).

### Файлы и хэши (sha256)

| Файл | Байт | sha256 |
|---|---|---|
| `README.md` | 14620 | `564aba2c0e6bf7d3c6926cf9f0bcdca1f644a8a4949aa0b0f2fcc410eb9d8856` |
| `aws-study-plan-20-lessons.md` | 18153 | `b9acb6d69a2731edd961555296dc3e40d64a86ea7806c284db4686a4ca9855dd` |
| `docs/aws-agent-rules.md` | 4107 | `f7246069033679ebb1e04a17e83571cccb35d2a511891b452b523966973bc286` |
| `docs/setup-troubleshooting.md` | 9248 | `4ba5ca83a857b7b23238c9bcde0ae894cbc4b547943a40b445b51bb6c50c6401` |
| `docs/setup.md` | 14346 | `fc4d0ad783c7ccc6951651e0ce9e9f571a75c368b6b5e8087512487423cbbad7` |
| `graph/INDEX.md` | 20252 | `543102bb5094d3d543f6dfda45190c3ee2ac9eb4bb34a3ef2b547f572edec42f` |
| `graph/knowledge-graph.json` | 425422 | `474c05b8d1ef39b7916c1de3e6cfd6da949983e6c8212679a240167b37a2d1c1` |
| `lessons/00-budget-alarm/README.md` | 9769 | `a6e753b022426cc069c792210093ca6c8044dd09bbdb764c7cf996f9ba06e5ec` |
| `lessons/01-iam/README.md` | 26484 | `709566949ebeac8c92217654ded9a3b96a5dc60dcbefa20eed36ea3e9e3eef5d` |
| `lessons/01-iam/policy.json` | 374 | `c5d0e7985702cd6909ad3ba88093284d69a1491d6a3e648decaa9afb55a04e19` |
| `lessons/01-iam/report-full.md` | 19590 | `270b13908017edb78723ee83b782c8201a85513ca98926632fda1185668275b9` |
| `lessons/01-iam/trust.json` | 219 | `9127f51a8372d15c133961d889b99500aa12427baba9f1cb8838290cdfd77986` |
| `lessons/02-s3/README.md` | 11934 | `446ec137f0ab1ce0c86728dcc0cff76adcda2436692ae1cfabeff4e20a68c091` |
| `lessons/02-s3/index-v1.html` | 303 | `56f87155feb3df8122e5b1edf6c486d90b29e096a1f5bcff475ee01c7d76e790` |
| `lessons/02-s3/index-v2.html` | 327 | `b2a9868a051187fabd098a02f6e2964f56062bf2c121f573fe31e16ca16c3653` |
| `lessons/02-s3/lifecycle.json` | 307 | `ea6706363ca93c01398d4b3d48a84eefcdfd0a8143e69d4145eab76645a2ca80` |
| `lessons/02-s3/report-full.md` | 7703 | `4d27fb705c7f5503c791e4b41e6b4c1f91cde7439fb918303fa872b37be2f8cf` |
| `lessons/03-ec2/README.md` | 7970 | `4de3e74b877566e31e1b00cab8cf57989a4048f3743c2d5672aba08a26b8d96c` |
| `lessons/03-ec2/lesson3-userdata.sh` | 470 | `7a243aba907c5f629c1a71857f219fc73778f1a1ac3d93dd18cd7d06461b7880` |
| `lessons/03-ec2/report-full.md` | 4874 | `159d753ee08bf602b3708573c9106e48055bc50ce79e6fc01b2607ca217e6d08` |
| `lessons/04-cloudwatch/README.md` | 10430 | `f1f277516daad06f8e85590fbee46bf02947c8cf303d8be35ae7ded07285a0b0` |
| `lessons/04-cloudwatch/lesson4-dashboard.json` | 450 | `55f9306a2bd96b56fb91a815325571c92bef8e750908c7aedafc2a703a0685d5` |
| `lessons/04-cloudwatch/lesson4-userdata.sh` | 1128 | `c2afbb71236fd9b127777e0c20d13ac3c33e443e95574f935d6d4d6c93d7ba9a` |
| `lessons/04-cloudwatch/report-full.md` | 8644 | `ce7d7678d754a3dbfb507621a7545602c82a373058e0d8a5463eb61f4258bd29` |
| `lessons/05-cli-toolkit/README.md` | 19054 | `487324d4db6a6a297c5cc6af059649e077ca9996ed2725ec96162e78e2875e2b` |
| `lessons/05-cli-toolkit/report-full.md` | 11016 | `8ef0047d399fc43bc0a480821596858eaf5662b59c9001779973f0d175c17e2b` |
| `lessons/06-lambda/README.md` | 19828 | `9fe992e8686e55daeccbc9ed2b665a3d24f734259f4bb8e3dadd79576a92260b` |
| `lessons/06-lambda/lambda_function.py` | 992 | `802c6438f1d308f29a71178ad0f103fa657c77a98b05109ccffa1a08299adb07` |
| `lessons/06-lambda/policy.json` | 565 | `14a050dc3402e5174c558965468f98cba831f93a19888edceb32b3a5f82504ac` |
| `lessons/06-lambda/report-full.md` | 16817 | `b21cfcb64d82d5320064ccb9f25873e7e8cc4f90e929464da0ebd531664470b0` |
| `lessons/06-lambda/trust.json` | 194 | `337e225055e7f11b332ddbbf9b00d2e34b69ebcdceffaa7bffcb21297692dede` |
| `lessons/07-api-gateway/README.md` | 12744 | `76447b1ff9f157ac13222036ae44fd4336e0e520adbd88a56709ac86cb8bb67c` |
| `lessons/07-api-gateway/lambda_function.py` | 222 | `fee86595e0bd6fa2daeef5b7c96f498e21d86e3e79c12281f05b7cb00372d356` |
| `lessons/07-api-gateway/policy.json` | 301 | `17932e56f37fe9c76fad4b1c93f54490e9b790af8c8fad8c13a4f42d24a3636a` |
| `lessons/07-api-gateway/report-full.md` | 13953 | `ab9c9a979bec0c8a1d9c4127b7d298a645fda0daf6ae389911ce4ccc736e103c` |
| `lessons/07-api-gateway/trust.json` | 194 | `337e225055e7f11b332ddbbf9b00d2e34b69ebcdceffaa7bffcb21297692dede` |
| `lessons/08-dynamodb/README.md` | 14673 | `32698f39ad605652eb8ea7d9b1fee791c05d9eb869d53ee2de1f5604afba68b9` |
| `lessons/08-dynamodb/lambda_function.py` | 3152 | `7b2c8949dc7393dcb5593ddd495777743212f9bd16858c06ff510e15c5be9c34` |
| `lessons/08-dynamodb/policy.json` | 659 | `a82a8651c2ed763319ecac933a81a97be4ac97f4bd3edfc0bafd7af13096354e` |
| `lessons/08-dynamodb/report-full.md` | 24797 | `28a96724f832f7074c18b271a6631094b6dd3b4e7872e67184666c94c395b74b` |
| `lessons/08-dynamodb/trust.json` | 194 | `337e225055e7f11b332ddbbf9b00d2e34b69ebcdceffaa7bffcb21297692dede` |
| `lessons/09-sqs-eventbridge/README.md` | 16221 | `7472877a2bbc302e59ca41dcde8157d8164ab43907dcf91fbf1d76e925e7c194` |
| `lessons/09-sqs-eventbridge/lambda_function.py` | 957 | `efe30dcf71c16dfca995f5ecb8769a2c1255d7f2805ed5657fa3d02272e46e49` |
| `lessons/09-sqs-eventbridge/policy.json` | 613 | `ee306eb51c6043d5d71685ff0ae16515e2a178e32bdd4d7e0ddc114778d3e2de` |
| `lessons/09-sqs-eventbridge/report-full.md` | 18908 | `648d0b0527c7b2177657751dbf3d841c22fa37a41995e2e266366b063c861acb` |
| `lessons/09-sqs-eventbridge/trust.json` | 194 | `337e225055e7f11b332ddbbf9b00d2e34b69ebcdceffaa7bffcb21297692dede` |
| `lessons/10-step-functions/README.md` | 15138 | `057dac875be0655887fb319459976f6ad4c461ac45428e489f13260a2d3d0e76` |
| `lessons/10-step-functions/lesson10-respond.py` | 1186 | `9da5a18b943f1fb88939645f731ad033723838f3462baa5ba5a0ab22260457b6` |
| `lessons/10-step-functions/lesson10-score.py` | 871 | `1bcd2e556a16a252f5f1f6348d7e522f77da50c7c897d9a0ee75815f1ba103b1` |
| `lessons/10-step-functions/lesson10-triage.py` | 951 | `2e120b4fee0437d6c841b70389cd8d7e3acec4beca7b31c6acab90cc9852bc69` |
| `lessons/10-step-functions/payload.json` | 127 | `0da3bf50d92e811328dbd3ea5dbcd7220c461d2e762c87c6c08f25453797553b` |
| `lessons/10-step-functions/report-full.md` | 27402 | `9e59f156376728fd71f53228b1e8b0ff7a054b81a30d2908119872629c836c35` |
| `lessons/10-step-functions/state-machine.json` | 2635 | `a6a8f6ac5b1a62fcacdc73c759a2af21c00b8f6b4e36ed7ea31337b7e73c4503` |
| `lessons/11-athena-glue/README.md` | 17261 | `f7f61af786ffcd5911905e2fb74a4f84fa9e5b49bf3157647c74c8458e4b78fd` |
| `lessons/11-athena-glue/lesson-calls.csv` | 517 | `82b043e679820c167efb9fda61b21e900c190b3b616d6bb60d405798e83a33aa` |
| `lessons/11-athena-glue/report-full.md` | 17540 | `61813e16698e219edbbe2f9810e96ab025c414005ff9f68a1d471bb5a8afa62f` |
| `lessons/12-bedrock/README.md` | 10470 | `42853eecb5af52634af42fd3e9100901c9e8632a48ccc6e82609d1ccb909e7ea` |
| `lessons/12-bedrock/report-full.md` | 20653 | `7394764a56ab7798b03d9b489b4f0ff52f8c92b3223939357a34d8d11db9d1ff` |
| `lessons/13-polly-transcribe/README.md` | 10421 | `520b2b35051d50d9f8c77a0196e7eb9eed3082df48d8a9028297c9c323545894` |
| `lessons/13-polly-transcribe/report-full.md` | 19537 | `885aed42257e3ca5d2a07360d6d2c1a0d396ee2afadcd978c7714fabad4f52a5` |
| `lessons/14-rekognition-textract/README.md` | 12638 | `974a57199502d5e50c11b5fd7d01b484fc52d770fd1f11cf1da161e1381b3111` |
| `lessons/14-rekognition-textract/document.png` | 33309 | `c3a390ac6298468dcce43f3df97f218d5385bae7c7b9cb9bc330f55add83a4fb` |
| `lessons/14-rekognition-textract/gen_images.py` | 1114 | `b34bc292a2d0655d28797540663f7d52cfe688f87a9c39d9fce566ab96f14d9c` |
| `lessons/14-rekognition-textract/rekognition-labels.json` | 3950 | `0b8bedd52af5254aa20d4e9de24697ac86efb9ee827a35ab287e5a6d473f710d` |
| `lessons/14-rekognition-textract/report-full.md` | 24268 | `614828c23978d1c52873296fc5740c10d547004a9c4c4fd5b5dbab398f5d3e66` |
| `lessons/14-rekognition-textract/shapes.png` | 4373 | `cb282ca10843168a6f888550d329bde49e5b6feecc5d04ecb589d79f0e877a98` |
| `lessons/14-rekognition-textract/textract-raw.json` | 29579 | `2bb0aaa7f6dd878bb58b75a5ded4cd692a53269d7e6d7397ff3c365eb755de70` |
| `lessons/15-ses-sns/README.md` | 14444 | `03db1d1f560b505666eda310b968831140e96196e40edc0b422475e5ce0eec72` |
| `lessons/15-ses-sns/report-full.md` | 24627 | `6526d1387d99cd473b1e52de6f510b241be36a70e8e4882cddff3e364638d673` |
| `lessons/15-ses-sns/ses15-send.json` | 487 | `bdb54ee616404c45cdb35eefff0a9dd864173b6a4e78edcaa478ae17d4d67565` |
| `lessons/16-cloudfront/README.md` | 14274 | `542497ca9b0f02e961e924fa2a975fcdd28ea178e627cc2a89066fcf60a370f5` |
| `lessons/16-cloudfront/cf-dist.json` | 2558 | `7f88dfe4719c22a54d677f9628f9e3bcf83294538fb1eb220347a047d705f1ed` |
| `lessons/16-cloudfront/report-full.md` | 19334 | `67b8f94e7f8e95daacb0afd10e5c698feafedf8fcf8407f4bee31f11d8cc7e89` |
| `lessons/17-cognito/README.md` | 13076 | `1c7740c3cc82131b996ee1ac50c8f4ade84af53038eb0d1d1926f50dd412edeb` |
| `lessons/17-cognito/report-full.md` | 14300 | `d73131e8b7734c6506501cf01dce2865d46cdbfb29d8d5c86f97dff1c463cd31` |
| `lessons/18-cdk-cloudformation/README.md` | 9333 | `ea3fda1af4fe85d8e4fb28c4548896c6cd8565b7117851f6239e6a07e510afb7` |
| `lessons/18-cdk-cloudformation/cdk-app/Lesson18CdkStack.template.json` | 20707 | `c65101f6bc6dda1be345b6e20e008314f419a2a7a751896649b1930397f1e285` |
| `lessons/18-cdk-cloudformation/cdk-app/bin/lesson18-cdk.ts` | 286 | `1a73aa9d712ef1373278fbda63884168c3571cdaa486ce34f172e780f267e26f` |
| `lessons/18-cdk-cloudformation/cdk-app/cdk.json` | 6198 | `77d5a3b37431bdb32a40bbf674a509d4c5d8858b89325a0ef311ad794c53274c` |
| `lessons/18-cdk-cloudformation/cdk-app/lib/lambda/index.py` | 1568 | `d507e8a067315ced662d3b4f27358620761d6b2d55487a04b2da9c9b645d8f4b` |
| `lessons/18-cdk-cloudformation/cdk-app/lib/lesson18-cdk-stack.ts` | 2344 | `e7468ddf0b7c533e53f900f517d626ad3cd6e37f45d053e8bd9d780fb0fc7b28` |
| `lessons/18-cdk-cloudformation/cdk-app/package.json` | 471 | `e1ba8e64dade7b9451895760734355c22566d9494e4483f2b10cf7fc1c5312d1` |
| `lessons/18-cdk-cloudformation/report-full.md` | 17821 | `c40d51df89199bbb27600b6f5017ac03ab771e5186f8d264e251671888eceab2` |
| `lessons/18-cdk-cloudformation/template.yaml` | 17677 | `4312a920f213d80e6c682085467da3ec030841dadc0329d39026f28a4c498a4a` |
| `lessons/19-amplify-apprunner/README.md` | 11120 | `3fcabb449879de5305dd6a1a016c3af1aad76eef1d51c02c7f58e9ff7b332361` |
| `lessons/19-amplify-apprunner/report-full.md` | 18599 | `74c3b2c4c87a76faf8d975467ec6c0dce95ee5840d9b342cf0305b1868d43ba4` |
| `lessons/20-capstone/README.md` | 12566 | `fb973354570c7a4ecad03d49b44a5ca71534897012984af92faf1bf86e050760` |
| `lessons/20-capstone/report-full.md` | 12178 | `f3673b6bcec4ec72aa9f0ac49c1cc716ceda1fba8645db09baca9014fb41f5bb` |
| `lessons/20-capstone/template.yaml` | 9606 | `f9bb185a4c5b9c3a889f2eb7ea7d00bed754b9262f9f5cb842c71d4c704c468c` |
| `lessons/INDEX.md` | 39658 | `570f3817c4dbdcbbea4cba2d04900e8aac8134b271787570ca26fee15a8b9a12` |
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
- Скан на секреты и персональные данные: секретов, ключей, телефонов, адресов, номеров карт в файлах репо нет.

