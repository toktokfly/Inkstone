import PDFKit
import SwiftUI

let ink = Color(red: 0.06, green: 0.20, blue: 0.21)
let teal = Color(red: 0.02, green: 0.40, blue: 0.36)
let paper = Color(red: 0.977, green: 0.971, blue: 0.948)
struct Action: ButtonStyle {
  var primary = false
  func makeBody(configuration c: Configuration) -> some View {
    c.label.font(.system(size: 14, weight: .semibold)).padding(.horizontal, 16).frame(height: 37)
      .foregroundStyle(primary ? .white : ink).background(
        primary ? teal : Color.white, in: RoundedRectangle(cornerRadius: 9)
      )
      .overlay(RoundedRectangle(cornerRadius: 9).stroke(ink.opacity(0.12))).opacity(
        c.isPressed ? 0.6 : 1)
  }
}
