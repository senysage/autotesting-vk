import XCTest

final class CalculatorAssertions {
    private let screen: CalculatorScreen

    init(screen: CalculatorScreen) {
        self.screen = screen
    }

    func assertInterruptionHandled(_ handled: Bool, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(handled, "Обработчик не закрыл диалог", file: file, line: line)
    }

    func assertInvalidInput(_ input: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertThrowsError(try screen.enter(input), file: file, line: line) { error in
            XCTAssertEqual(error as? CalculatorScreen.InputError, .invalidNumber(input), file: file, line: line)
        }
        assertDisplay("0", file: file, line: line)
    }

    func assertDisplay(_ expected: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTContext.runActivity(named: "Проверить значение на экране «\(expected)»") { _ in
            guard let actual = screen.displayText(waitingFor: expected) else {
                return XCTFail("Дисплей не найден", file: file, line: line)
            }

            XCTAssertEqual(actual, expected, "Неверное значение на дисплее", file: file, line: line)
        }
    }
}
