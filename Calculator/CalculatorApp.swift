import SwiftUI

@main
struct CalculatorApp: App {
    #if DEBUG
    @State private var showInterruption = ProcessInfo.processInfo.arguments.contains("-showInterruption")
    #endif

    var body: some Scene {
        WindowGroup {
            Calculator()
                #if DEBUG
                .alert("Calculator", isPresented: $showInterruption) {
                    Button("Continue", role: .cancel) {}
                } message: {
                    Text("Resume calculation")
                }
                #endif
        }
    }
}
