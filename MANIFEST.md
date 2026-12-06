# amazon.git — MANIFEST (без PII)

Репозиторий-процессор, а не хранилище. PII здесь нет и не будет.

## Инвентарь Amazon 05.12.2026 (счётчики, без значений)

- Аккаунт: minutta@gmail.com (Hello, Pavel), Chrome Wolfram / profile minutta
- Prime: Annual $139 + tax, renewal 2027-11-02 — ПОДТВЕРЖДЕНО
- Адреса: 5 карточек (default Natalia / Mountain View; 3× Alisa: Los Altos, Northfield MN, San Francisco; 1× Whole Foods pickup Los Altos)
- Платёжные средства: 7 карт (только последние 4 цифры + держатель в vault) + Gift Card $0.00
- Заказы: 66 за последние 3 месяца (счётчик Amazon); первые 2 задокументированы в vault
- Списки: 4 (Egors, Egor Read Later, Wish List, Alisa)
- AWS: аккаунт Hack Temple, ID 719388800987, регион us-east-2, профиль hack-temple;
  Agent Toolkit установлен 05.12.2026 (AWS CLI 2.43.3, MCP aws-mcp в Codex, 28 скиллов);
  бюджет-аларм zero-spend-alarm: лимит $0.01/мес, траты $0.00 на 05.12.2026
- Где PII: `~/workspace/amazon-publishing/vault/inventory-2026-12-05.md` — внутренний vault, НЕ в git.
  Полные значения — только там. Сюда — только счётчики и хэши.

## Индекс ресурсов AWS для разработчиков — сборка 06.12.2026

### Источники

- 28 скиллов Agent Toolkit с Wolfram (`~/.agents/skills/`): 4981 строка SKILL.md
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
- Файлов в репо: 34 (+ сам MANIFEST.md — итого 35; себя манифест не хэширует,
  хэш самого себя посчитать нельзя).

### Файлы и хэши (sha256)

| Файл | Байт | sha256 |
|---|---|---|
| `README.md` | 11804 | `9f92da870e69efb938ca9ee1f2f729af093cba5fcb7a5c83a6fbcffba724d18b` |
| `docs/aws-agent-rules.md` | 4107 | `f7246069033679ebb1e04a17e83571cccb35d2a511891b452b523966973bc286` |
| `docs/setup-troubleshooting.md` | 9248 | `4ba5ca83a857b7b23238c9bcde0ae894cbc4b547943a40b445b51bb6c50c6401` |
| `docs/setup.md` | 14346 | `fc4d0ad783c7ccc6951651e0ce9e9f571a75c368b6b5e8087512487423cbbad7` |
| `graph/INDEX.md` | 20252 | `543102bb5094d3d543f6dfda45190c3ee2ac9eb4bb34a3ef2b547f572edec42f` |
| `graph/knowledge-graph.json` | 425422 | `474c05b8d1ef39b7916c1de3e6cfd6da949983e6c8212679a240167b37a2d1c1` |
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
   — файл в vault, парсер в amazon.git.
2. Сроки карт, Login & security, подписки, Subscribe & Save, Digital Orders.
3. Занятия по плану изучения AWS (20 занятий) — исполнение hello-world агентами.

## Маршрут (канон 05.12.2026)

Wolfram — Google Chrome, profile minutta — семейный Amazon.
Облачный браузер Muse для Amazon заблокирован (Access restricted).
Профессиональный AWS — отдельный профиль Chrome «Hackt», abbot@hackt.com;
рабочий AWS-аккаунт Hack Temple — профиль CLI hack-temple, регион us-east-2.

