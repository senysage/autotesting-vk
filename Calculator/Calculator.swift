//
//  Calculator.swift
//  Calculator
//
//  Created by 马红奇 on 2019/6/6.
//  Copyright © 2019 NSHotchner. All rights reserved.
//

import SwiftUI

struct Calculator: View {
  @State private var userIsInTheMiddleOfTyping = false
  @State private var display = "0"
  @State private var brain = CalculatorBrain()

  private enum Key: String {
    case zero = "0", one = "1", two = "2", three = "3", four = "4"
    case five = "5", six = "6", seven = "7", eight = "8", nine = "9"
    case add, subtract, divide, multiply, pi, squareRoot, cosine, changeSign, decimal, equals

    var symbol: String {
      switch self {
      case .add: return "+"
      case .subtract: return "−"
      case .divide: return "÷"
      case .multiply: return "×"
      case .pi: return "π"
      case .squareRoot: return "√"
      case .cosine: return "cos"
      case .changeSign: return "±"
      case .decimal: return "."
      case .equals: return "="
      default: return rawValue
      }
    }

    var identifier: String {
      "calculator.key.\(rawValue)"
    }
  }

  private let data: [[Key]] = [
    [.add, .subtract, .divide, .multiply],
    [.pi, .seven, .eight, .nine],
    [.squareRoot, .four, .five, .six],
    [.cosine, .one, .two, .three],
    [.changeSign, .decimal, .zero, .equals]
  ]

  var body: some View {
    let margin: CGFloat = 10
    return VStack(alignment: .center) {
      HStack {
        Spacer()

        Text(display)
          .accessibilityIdentifier("calculator.display")
          .foregroundColor(Color(red: 231 / 255.0, green: 76 / 255.0, blue: 60 / 255.0))
          .font(.largeTitle)
          .frame(height: 50)
      }
      .padding(margin)

      VStack(alignment: .center, spacing: margin) {
        ForEach(data, id: \.self) { items in
          HStack(alignment: .center, spacing: margin) {
            ForEach(items, id: \.self) { item in
              Button {
                touchAction(item.symbol)
              } label: {
                Text(item.symbol)
                  .font(.title)
                  .bold()
                  .foregroundColor(.blue)
                  .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
                  .background(Color(red: 234 / 255.0, green: 240 / 255.0, blue: 241 / 255.0))
              }
              .accessibilityIdentifier(item.identifier)
            }
          }
        }
      }
      .padding(.horizontal, margin)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }

  private func touchAction(_ symbol: String) {
    if Int(symbol) != nil || symbol == "." {
      touchDigit(symbol)
    } else {
      performOperation(symbol)
    }
  }

  private func touchDigit(_ digit: String) {
    print(#function)
    if userIsInTheMiddleOfTyping {
      display += digit
    } else {
      display = digit
      userIsInTheMiddleOfTyping = true
    }
  }

  private func performOperation(_ symbol: String) {
    print(#function)
    if userIsInTheMiddleOfTyping {
      brain.setOperand(Double(display)!)
      userIsInTheMiddleOfTyping = false
    }

    brain.performOperation(symbol)

    if let result = brain.result {
      display = String(result)
    }
  }
}

#if DEBUG
struct Calculator_Previews : PreviewProvider {
  static var previews: some View {
    Calculator()
  }
}
#endif
