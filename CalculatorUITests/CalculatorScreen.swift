import XCTest

struct CalculatorScreen: AppScreen {
    enum BinaryOperation: String {
        case add, subtract, multiply, divide
    }

    enum Operation: String {
        case squareRoot, changeSign, pi, cosine
    }

    enum InputError: Error, Equatable {
        case invalidNumber(String)
    }

    private struct UnavailableKey: Error, CustomStringConvertible {
        let symbol: String
        var description: String { "Кнопка «\(symbol)» недоступна" }
    }

    private enum Locator {
        static let display = "calculator.display"
        static let keyPrefix = "calculator.key."
        static let decimal = "decimal"
        static let equals = "equals"
    }

    private let app: XCUIApplication
    private let timeout: TimeInterval = 5

    init(app: XCUIApplication) {
        self.app = app
    }

    private var display: XCUIElement {
        app.staticTexts.matching(identifier: Locator.display).element
    }

    func enter(_ number: String) throws {
        guard number.range(of: #"\A[0-9]+(?:\.[0-9]+)?\z"#, options: .regularExpression) != nil else {
            throw InputError.invalidNumber(number)
        }

        try XCTContext.runActivity(named: "Ввести \(number)") { _ in
            for character in number {
                try tapKey(character == "." ? Locator.decimal : String(character))
            }
        }
    }

    func calculate(_ left: String, _ operation: BinaryOperation, _ right: String) throws {
        try enter(left)
        try completeCalculation(operation, right)
    }

    func completeCalculation(_ operation: BinaryOperation, _ right: String) throws {
        try tapKey(operation.rawValue)
        try enter(right)
        try tapKey(Locator.equals)
    }

    func press(_ operation: Operation) throws {
        try XCTContext.runActivity(named: "Нажать \(operation.rawValue)") { _ in
            try tapKey(operation.rawValue)
        }
    }

    private func tapKey(_ symbol: String) throws {
        let button = app.buttons.matching(identifier: Locator.keyPrefix + symbol).element
        guard button.isHittable || button.wait(for: \.isHittable, toEqual: true, timeout: timeout) else {
            throw UnavailableKey(symbol: symbol)
        }

        button.tap()
    }

    func displayText(waitingFor expected: String) -> String? {
        let result = display
        guard result.exists || result.waitForExistence(timeout: timeout) else { return nil }
        let current = result.label
        if current == expected { return current }

        _ = result.wait(for: \.label, toEqual: expected, timeout: timeout)

        return result.exists ? result.label : nil
    }
}
