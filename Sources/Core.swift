import Foundation

struct Lesson: Codable {
  let name, why, example, task, hint, start: String
  let checks: [String]
  let steps: [String]
  func feedback(_ source: String) -> String? {
    let clean = source.replacingOccurrences(
      of: #"(?<!\\)%[^\n]*"#, with: "", options: .regularExpression)
    var s = clean.replacingOccurrences(of: #"\n\s*\n"#, with: "¶", options: .regularExpression)
      .filter { !$0.isWhitespace }
    s = s.replacingOccurrences(
      of: #"([_^])\{([a-zA-Z0-9])\}"#, with: "$1$2", options: .regularExpression)
    for c in checks {
      switch c {
      case "COMMENT":
        if source.range(of: #"(?m)^\s*%\s*\S"#, options: .regularExpression) == nil {
          return "Add a note on its own line using the comment character."
        }
      case "NEST":
        if clean.range(of: #"\\textbf\{[^}]*\\emph\{[^}]+\}"#, options: .regularExpression) == nil {
          return "Check that emphasis is inside the bold group."
        }
      default:
        let part = c == "PARA" ? "¶" : c.filter { !$0.isWhitespace }
        guard let r = s.range(of: part) else {
          if c == "PARA" { return "Separate the paragraphs with a blank line." }
          if c.hasPrefix("\\") {
            let cmd = c.dropFirst().prefix { $0.isLetter }
            if cmd.count > 1 {
              return "Check the placement and arguments of \\" + cmd + " against the task."
            }
          }
          return "Check the requested content, grouping and order. " + hint
        }
        s = String(s[r.upperBound...])
      }
    }
    if clean.range(
      of:
        #"\\(title|author|section|caption|texttt|textcolor|emph|footnote|textbf|subsection)\*?\{\s*\}"#,
      options: .regularExpression) != nil
    {
      return "Fill in the empty text argument."
    }
    return nil
  }
}
let root = Bundle.main.resourceURL!
let lessons = try! JSONDecoder().decode(
  [Lesson].self, from: Data(contentsOf: root.appendingPathComponent("course.json")))
struct Outcome {
  var pdf: Data? = nil
  var message: String = ""
}
func compile(_ source: String) -> Outcome {
  let fm = FileManager.default
  let folder = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
  let candidates = [
    ProcessInfo.processInfo.environment["INKSTONE_PDFLATEX"],
    "/Library/TeX/texbin/pdflatex", "/opt/homebrew/bin/pdflatex",
    "/usr/local/bin/pdflatex",
  ].compactMap { $0 }
  guard let path = candidates.first(where: { $0.hasPrefix("/") && fm.isExecutableFile(atPath: $0) })
  else {
    return Outcome(
      message: "Install BasicTeX or MacTeX, or set INKSTONE_PDFLATEX to an absolute pdflatex path.")
  }
  let tex = URL(fileURLWithPath: path)
  do {
    try fm.createDirectory(at: folder, withIntermediateDirectories: true)
    defer { try? fm.removeItem(at: folder) }
    try source.write(
      to: folder.appendingPathComponent("main.tex"), atomically: true, encoding: .utf8)
    var log = ""
    for _ in 0..<2 {
      let p = Process()
      p.executableURL = tex
      p.currentDirectoryURL = folder
      p.environment = [
        "HOME": folder.path, "PATH": "/usr/bin:/bin", "openin_any": "p", "openout_any": "p",
        "MKTEXPK": "0", "MKTEXMF": "0", "MKTEXTFM": "0", "TEXMFHOME": folder.path,
      ]
      p.arguments = [
        "-no-shell-escape", "-halt-on-error", "-interaction=nonstopmode", "-file-line-error",
        "main.tex",
      ]
      let out = folder.appendingPathComponent("output")
      try Data().write(to: out)
      let h = try FileHandle(forWritingTo: out)
      p.standardOutput = h
      p.standardError = h
      p.standardInput = FileHandle.nullDevice
      try p.run()
      let until = Date().addingTimeInterval(7)
      while p.isRunning {
        if Date() > until || ((try? h.offset()) ?? 0) > 2_000_000 {
          p.terminate()
          return Outcome(message: "Compilation stopped. Check for a repeating command.")
        }
        Thread.sleep(forTimeInterval: 0.025)
      }
      try h.close()
      log = String(decoding: try Data(contentsOf: out), as: UTF8.self)
      if p.terminationStatus != 0 {
        let lines = log.components(separatedBy: "\n")
        let issue =
          lines.first {
            $0.contains("main.tex:") || $0.hasPrefix("!") || $0.contains("pdfTeX error")
          } ?? "Check for a missing document boundary or a command with an open argument."
        let line = lines.first { $0.hasPrefix("l.") } ?? ""
        return Outcome(
          message: issue.replacingOccurrences(of: "./main.tex:", with: "Line ") + " " + line)
      }
    }
    guard let data = try? Data(contentsOf: folder.appendingPathComponent("main.pdf")) else {
      return Outcome(message: "No printable content yet. Add something inside the document.")
    }
    let warning =
      log.contains("undefined references") || log.contains("undefined citations")
      || log.contains("multiply defined")
    return Outcome(
      pdf: data, message: warning ? "Check your keys. A reference is missing or duplicated." : "")
  } catch { return Outcome(message: error.localizedDescription) }
}

struct Concept: Decodable {
  let name, why, example, effect, prompt, left, right, hint: String
  let answers: [String]
  func matches(_ reply: String) -> Bool {
    let input = reply.trimmingCharacters(in: .whitespacesAndNewlines)
    return answers.contains(input)
  }
  func advice(_ reply: String) -> String {
    let input = reply.trimmingCharacters(in: .whitespacesAndNewlines)
    if input.isEmpty { return "The box is just for the missing part. " + hint }
    if answers.contains(where: { $0.lowercased() == input.lowercased() }) {
      return "Check the capital letters. LaTeX pays attention to upper and lower case."
    }
    if left.hasSuffix("\\") && input.hasPrefix("\\") {
      return "The backslash is already there. Type only the letters that come after it."
    }
    if left.hasSuffix("{") && input.hasPrefix("{") && !answers[0].hasPrefix("{") {
      return "The braces are already there. Only enter what goes inside."
    }
    if input.hasPrefix("/") && answers[0].hasPrefix("\\") {
      return "That’s a forward slash. Look for the backslash key, usually above Return."
    }
    return hint
  }
}
let topics = try! JSONDecoder().decode(
  [[Concept]].self, from: Data(contentsOf: root.appendingPathComponent("teach.json")))

struct Slide: Decodable {
  let title, why, example, task, rule, starter: String
  let slot: Int
  func issue(_ raw: String) -> String? {
    let code = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    if code.isEmpty {
      return "Write the new line in the highlighted area. The example stays on this slide."
    }
    if code.first == "/" && example.first == "\\" {
      return "Start with a backslash (\\). The slash you used faces the other way."
    }
    if code.filter({ $0 == "{" }).count != code.filter({ $0 == "}" }).count {
      return "Check the curly braces. Each opening brace needs its own closing brace."
    }
    if code.range(of: "\\A(?:" + rule + ")\\z", options: .regularExpression) == nil {
      if (slot == 0 || slot == 20 || slot == 999) && !code.contains("\n") {
        return "Compare the command with the example, including the brackets and capital letters."
      }
      if title == "Start a paragraph" {
        return "Leave one completely blank line between your two sentences."
      }
      return "Compare the new part with the example. " + task
    }
    if title == "Set the limits" || title == "Finish the differential" {
      let letters = code.filter { $0.isLetter }
      if title == "Set the limits", letters.suffix(2).first != letters.last {
        return "Use the same letter in the lower limit and the term being added."
      }
      if title == "Finish the differential", letters.dropFirst(3).first != letters.last {
        return "Match the variable after the upright d to the variable in your integral."
      }
    }
    return nil
  }
}
let decks = try! JSONDecoder().decode(
  [[Slide]].self, from: Data(contentsOf: root.appendingPathComponent("slides.json")))
struct Project {
  let day: Int
  let values: [String: String]
  var first: Int { day * 3 }
  var count: Int { decks[first..<first + 3].reduce(0) { $0 + $1.count } }
  func before(_ lesson: Int) -> Int { decks[first..<lesson].reduce(0) { $0 + $1.count } }
  var cards: [Slide] { Array(decks[first..<first + 3].joined()) }
  func key(_ n: Int) -> String { "\(day).\(n)" }
  var reached: Int { (0..<count).first { values[key($0)] == nil } ?? count }
  func parts(_ n: Int) -> [Int: String] {
    var doc: [Int: String] =
      day == 0
      ? [:] : [0: "\\documentclass{article}", 20: "\\begin{document}", 999: "\\end{document}"]
    let all = cards
    for i in 0..<n { if let s = values[key(i)] { doc[all[i].slot] = s } }
    return doc
  }
  func source(_ n: Int, _ entry: String) -> String {
    var doc = parts(n)
    doc[cards[n].slot] = entry
    return doc.keys.sorted().map { doc[$0]! }.joined(separator: "\n")
  }
  func ready(_ n: Int) -> Bool {
    let seen = cards.prefix(n + 1)
    return seen.contains { $0.slot > 20 && $0.slot < 999 }
  }
}
