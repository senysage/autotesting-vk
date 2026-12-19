import XCTest

protocol AppScreen {
    init(app: XCUIApplication)
}

class UITestCase: XCTestCase {
    private static let resumeMessage = NSPredicate(format: "label == %@", "Resume calculation")
    private static let continueButton = NSPredicate(format: "label == %@", "Continue")
    private static let denyPermission = NSPredicate(
        format: "label IN %@", ["Don’t Allow", "Don't Allow", "Не разрешать"]
    )

    private let app = XCUIApplication()
    private var monitor: NSObjectProtocol?

    var launchArguments: [String] { [] }

    final func screen<S: AppScreen>(_ type: S.Type) -> S {
        type.init(app: app)
    }

    override func setUpWithError() throws {
        try super.setUpWithError()
        continueAfterFailure = false
        app.launchArguments = launchArguments
        monitor = addUIInterruptionMonitor(withDescription: "Прерывание работы приложения") { [weak self] alert in
            self?.dismissKnownAlert(alert) ?? false
        }

        app.launch()
    }

    final func resumeAfterInterruption() -> Bool {
        let alert = app.alerts.element
        guard alert.exists || alert.waitForExistence(timeout: 5) else { return false }

        return dismissKnownAlert(alert)
    }

    private func dismissKnownAlert(_ alert: XCUIElement) -> Bool {
        let isResumeAlert = alert.staticTexts.matching(Self.resumeMessage).element.exists
        let button = alert.buttons.matching(isResumeAlert ? Self.continueButton : Self.denyPermission).element
        guard button.exists, button.isHittable else { return false }

        return XCTContext.runActivity(named: "Закрыть прерывающий диалог") { activity in
            let screenshot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
            screenshot.name = "Диалог перед закрытием"
            screenshot.lifetime = .keepAlways
            activity.add(screenshot)
            button.tap()
            return !alert.exists || alert.waitForNonExistence(timeout: 5)
        }
    }

    override func tearDownWithError() throws {
        if let monitor {
            removeUIInterruptionMonitor(monitor)
        }

        if app.state == .runningForeground {
            attachScreen("Итог")
        }

        app.terminate()
        try super.tearDownWithError()
    }

    override func record(_ issue: XCTIssue) {
        if [.assertionFailure, .uncaughtException, .thrownError].contains(issue.type) {
            attachScreen("Сбой")
            let hierarchy = XCTAttachment(string: app.debugDescription)
            hierarchy.name = "Иерархия элементов"
            add(hierarchy)
        }

        super.record(issue)
    }

    private func attachScreen(_ title: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = "\(title) — \(name)"
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
