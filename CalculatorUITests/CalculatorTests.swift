final class CalculatorTests: UITestCase {
    private lazy var calculator = screen(CalculatorScreen.self)
    private lazy var assertions = CalculatorAssertions(screen: calculator)

    override func setUpWithError() throws {
        try super.setUpWithError()
        assertions.assertDisplay("0")
    }

    func testAddingTwoDigitNumbers() throws {
        try calculator.calculate("12", .add, "34")
        assertions.assertDisplay("46.0")
    }

    func testSubtractingLargerNumberProducesNegativeResult() throws {
        try calculator.calculate("3", .subtract, "8")
        assertions.assertDisplay("-5.0")
    }

    func testMultiplicationPreservesDecimalPart() throws {
        try calculator.enter("2.5")
        assertions.assertDisplay("2.5")
        try calculator.completeCalculation(.multiply, "3")
        assertions.assertDisplay("7.5")
    }

    func testDivisionByZeroAndNewInput() throws {
        try calculator.calculate("7", .divide, "0")
        assertions.assertDisplay("inf")
        try calculator.enter("4")
        assertions.assertDisplay("4")
    }

    func testSquareRootOfDivisionResult() throws {
        try calculator.calculate("81", .divide, "9")
        assertions.assertDisplay("9.0")
        try calculator.press(.squareRoot)
        assertions.assertDisplay("3.0")
    }

    func testChangingSignTwiceRestoresValue() throws {
        try calculator.enter("6")
        try calculator.press(.changeSign)
        assertions.assertDisplay("-6.0")
        try calculator.press(.changeSign)
        assertions.assertDisplay("6.0")
    }

    func testCosineOfPi() throws {
        try calculator.press(.pi)
        try calculator.press(.cosine)
        assertions.assertDisplay("-1.0")
    }

    func testInvalidNumberDoesNotPressAnyKeys() {
        for input in ["", "12+34", "1.2.3", "."] {
            assertions.assertInvalidInput(input)
        }
    }
}

final class CalculatorInterruptionTests: UITestCase {
    override var launchArguments: [String] { ["-showInterruption"] }

    func testCalculationResumesAfterAlert() throws {
        let calculator = screen(CalculatorScreen.self)
        let assertions = CalculatorAssertions(screen: calculator)
        assertions.assertInterruptionHandled(resumeAfterInterruption())
        assertions.assertDisplay("0")
        try calculator.calculate("2", .add, "3")
        assertions.assertDisplay("5.0")
    }
}
