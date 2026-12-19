# ДЗ №9. UI-тесты калькулятора для iOS

Тесты на Swift и XCUITest запускают [SwiftUICalculator](https://github.com/0xIce/SwiftUICalculator/tree/09e1216fd00c3d81898605d456f6cdff528f54ef) на симуляторе iPhone

Исходники приложения включены в проект согласно [лицензии MIT](Calculator/LICENSE)

## Что проверяют тесты

| Сценарий | Ожидаемый результат |
| --- | --- |
| Сложение двузначных чисел | 12 + 34 = `46.0` |
| Вычитание большего числа | 3 − 8 = `-5.0` |
| Дробное число | На экране `2.5`, после умножения на 3 — `7.5` |
| Деление на ноль и новый ввод | 7 ÷ 0 даёт `inf`, ввод 4 заменяет результат на `4` |
| Операция над результатом | 81 ÷ 9 = `9.0`, затем квадратный корень даёт `3.0` |
| Двойная смена знака | 6 → `-6.0` → `6.0` |
| Константа и функция | cos(π) = `-1.0` |
| Проверка ввода в CalculatorScreen | Пустая строка, `12+34`, `1.2.3` и `.` отклоняются до первого нажатия. Дисплей остаётся на `0` |
| Продолжение после прерывания | Обработчик закрывает диалог отладочной сборки, затем 2 + 3 = `5.0` |

## Архитектура

- [CalculatorTests](CalculatorUITests/CalculatorTests.swift) — сценарии и ожидаемые результаты
- [CalculatorScreen](CalculatorUITests/CalculatorScreen.swift) — Page Object с локаторами, ожиданиями и действиями пользователя
- [CalculatorAssertions](CalculatorUITests/CalculatorAssertions.swift) — проверки и сообщения об ошибках
- [UITestCase](CalculatorUITests/UITestCase.swift) — запуск и завершение приложения, обработка прерываний и снимки экрана

## Запуск

Требуются macOS, Xcode 16+, iOS Simulator 17+ и Python 3

```bash
./scripts/run.sh
```

Скрипт запускает тесты на временном симуляторе iPhone 15 и удаляет его после завершения

## CI и отчёты

[GitHub Actions](.github/workflows/ios.yml) запускает тесты при push в `homework-9` и при открытии или обновлении pull request

Отчёт Xcode (`Calculator.xcresult`), скриншоты (`screenshots/`) и логи (`tests.log`, `boot.log`) сохраняются локально в `artifacts/run-*/`, в CI — в артефакте `calculator-ui-results`
