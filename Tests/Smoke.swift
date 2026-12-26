import Foundation

@main struct Smoke {
  static func main() {
    precondition(decks.count == 24 && decks.flatMap { $0 }.count == 97)
    precondition(handbook.titles.count == 8 && !handbook.find(day: 1, query: "list").isEmpty)
    precondition(drills.count == 8 && drills.allSatisfy { $0.count == 4 })
    precondition(examTasks.count == 8 && schemes.count == 8)
    precondition(lessons.count == 24)
    precondition(WrittenFile("Just a fragment").error != nil)
    for lesson in lessons {
      let result = compile(lesson.example)
      guard result.pdf != nil && result.message.isEmpty else {
        fatalError("Could not compile \(lesson.name). \(result.message)")
      }
    }
    print("Checked course structure and compiled all 24 lesson examples.")
  }
}
