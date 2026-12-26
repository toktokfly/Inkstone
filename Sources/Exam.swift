import SwiftUI

// Version 1. Each original daily paper samples two reasoning targets (1 point each,
// ~1 minute per question) and two applications in one fragment (1 each, ~3 min).
struct Choice {
  let prompt: String
  let options: [String]
  init(_ prompt: String, _ options: String...) {
    self.prompt = prompt
    self.options = options
  }
}
struct Paper {
  let questions: [Choice]
  let task: String
  init(_ a: Choice, _ b: Choice, _ task: String) {
    questions = [a, b]
    self.task = task
  }
}
let originalPapers: [Paper] = [
  Paper(
    Choice(
      #"A line reads “Rain % bring boots”. What will the reader see?"#, "Rain bring boots", "Rain",
      "Rain % bring boots"),
    Choice(
      #"Why choose \emph for a stressed word instead of always forcing bold?"#,
      "It makes the letters equally wide.", "It prints the word in capital letters.",
      "It adapts emphasis to the surrounding type."),
    #"Write two lines of body text. On the first, make the word Alert bold using textbf. On the second, print 75% with the percent sign visible. No other text or punctuation."#
  ),
  Paper(
    Choice(
      #"You set \title{Forecast} but the PDF has no title block. What is missing?"#,
      "A command in the body to print the stored title", "A second title declaration",
      "A contents list"),
    Choice(
      "You move a numbered subsection beneath a different numbered section. What happens after recompiling?",
      "It keeps its previous number.", "It becomes an unnumbered heading.",
      "Its number follows its new parent section."),
    "Write a numbered section called Trips. Under it, create an enumerate list with two entries, Walk then Cycle. Write only the heading and the list."
  ),
  Paper(
    Choice(
      #"In math mode, how does x^12 differ from x^{12}?"#, "Both raise the full number.",
      "Without braces only the 1 is raised.", "Without braces neither digit is raised."),
    Choice(
      "A formula must stay inside a sentence. Which choice keeps the text flowing?", "Inline math",
      "Display math", "A numbered equation environment"),
    #"Write one display using \[ and \]. Put 5 over 9 using frac, then add the square root of 7 using sqrt. No equals sign or punctuation."#
  ),
  Paper(
    Choice(
      #"What changes if you replace align with align*?"#, "The equals signs disappear.",
      "The rows become columns.", "Automatic equation numbers disappear."),
    Choice(
      "A sum starts at j = 2 and ends at 6. Where does the starting condition belong?",
      "In the superscript", "In the subscript", "After the term being summed"),
    #"Use pmatrix inside \[ and \] to display a matrix. The top row contains 4 then 8. The bottom row contains 1 then 3. The amsmath package is loaded."#
  ),
  Paper(
    Choice(
      "A figure moves to the next page even though its source hasn’t moved. Why?",
      "LaTeX can move a float to fit the page.", "The caption forces a page break.",
      "The figure must always start a page."),
    Choice(
      #"Why might \ref and \pageref give different numbers for the same equation?"#,
      "One counts from zero.", "One gives the equation number and the other its page.",
      "They always refer to different labels."),
    "Write a tabular grid with two columns, left then right aligned. The header row is Team and Wins. Add one data row with Owls and 6. No extra rules or headings."
  ),
  Paper(
    Choice(
      "A custom greeting uses #1 in its definition. What happens when you call it with a name?",
      "The name becomes the new command name.", "The name replaces the first input placeholder.",
      "The name prints as a footnote."),
    Choice(
      #"After \newtheorem{result}{Finding}, which heading will readers see?"#,
      "Finding with a number", "result with a number", "newtheorem with a number"),
    "Write two preamble lines. Load geometry with a margin of 2cm on all sides. Then load xcolor. Use a separate usepackage command for each."
  ),
  Paper(
    Choice(
      "A citation still shows [?] after two runs. Which mismatch could explain it?",
      "The link text differs from its address.", "The paper has no footnotes.",
      "The citation key differs from the bibliography key."),
    Choice(
      #"A file opens a center environment and ends it with \end{itemize}. What should you inspect first?"#,
      "Whether the opening and closing names match", "Whether the page has enough room",
      "Whether the paragraph ends in a period"),
    "Use href to link the visible word Notes to https://example.org and immediately follow it with a footnote containing Draft. Write just this fragment. Hyperref is loaded."
  ),
  Paper(
    Choice(
      "Why put a table’s label after its caption?", "To center the table",
      "To move it to the next page", "To capture the number assigned by the caption"),
    Choice(
      "You need to revise a report next week and send a readable copy today. What should you keep and send?",
      "Keep the PDF and send the source.", "Keep the .tex source and send the PDF.",
      "Keep only the PDF."),
    #"Write a report fragment. Make a numbered section called Results. Add a numbered equation containing d=vt and give that equation the label eq:trip. Do not add a reference sentence."#
  ),
]

let examTasks = [
  "In your article, make a word bold with textbf. Then print a percentage with a visible percent sign. Choose your own word and number.",
  "Create a numbered section with your own heading. Under it, write an enumerate list containing at least two entries of your choice.",
  "Display a stacked fraction with 5 above 9, then add the square root of 7 in the same display. Use frac and sqrt.",
  "Load amsmath yourself. Display a pmatrix with 4 and 8 on the top row and 1 and 3 on the bottom row.",
  "Create a tabular grid. Align the first column left and the second right. The headings are Team and Wins. Add a row with Owls and 6.",
  "Use geometry for 2 cm margins and load xcolor. Include a short printable sentence of your choice in the body.",
  "Load hyperref. Link a word of your choice to https://example.org with href. Follow it with a footnote you write.",
  "Add a numbered section with your own heading. In it, write a numbered equation containing d=vt and label that equation eq:trip.",
]
let examTargets = [
  ["A word in bold using textbf", "A percentage with a visible sign"],
  ["A numbered heading", "Two entries in a numbered list under the heading"],
  [
    "Displayed fraction with correct numerator and denominator",
    "Addition and square root in that display",
  ],
  ["Displayed matrix using pmatrix", "Correct entries in both rows"],
  ["Left and right column alignment", "Correct headings and data cells"],
  ["Geometry with 2 cm margins", "Color package and printable text"],
  ["Clickable link to the requested address", "A footnote after the link"],
  ["A numbered heading", "Numbered equation with the matching label"],
]
struct Attempt: Codable {
  var revision: Int?
  var picks = [-1, -1]
  var code = ""
  var page = 0
  var marks: [Bool] = []
  var error = ""
  var submitted: Bool { marks.count == 4 }
  var score: Int { marks.filter { $0 }.count }
}
struct ExamRecord: Codable {
  var attempts = [Attempt(revision: 2)]
  var active: Int { attempts.count - 1 }
  static func key(_ d: Int) -> String { "inkstone.exams.v1.\(d)" }
  static func load(_ d: Int) -> ExamRecord {
    if let raw = prefs.data(forKey: key(d)),
      let stored = try? JSONDecoder().decode(Self.self, from: raw), !stored.attempts.isEmpty
    {
      return stored
    }
    return Self()
  }
  func save(_ d: Int) { prefs.set(try? JSONEncoder().encode(self), forKey: Self.key(d)) }
}
struct ExamView: View {
  let day: Int
  let leave: () -> Void
  @State private var record = ExamRecord()
  @State private var busy = false
  @State private var history: Int?
  @State private var runID = UUID()
  @State private var confirm = false
  @State private var rewrite = false
  var paper: Paper { originalPapers[day] }
  var old: Bool { attempt.submitted && attempt.revision != 2 }
  var number: Int { history ?? record.active }
  var attempt: Attempt { record.attempts[number] }
  var page: Int { attempt.page }
  func change(_ f: (inout Attempt) -> Void) {
    guard history == nil && !busy && !attempt.submitted else { return }
    let n = record.active
    f(&record.attempts[n])
    record.save(day)
  }
  func submit() {
    guard !busy && !attempt.submitted else { return }
    let input = attempt
    let id = UUID()
    let d = day
    busy = true
    runID = id
    DispatchQueue.global(qos: .userInitiated).async {
      let result = grade(d, input)
      DispatchQueue.main.async {
        guard id == runID else { return }
        busy = false
        change { $0 = result }
      }
    }
  }
  var question: some View {
    VStack(alignment: .leading, spacing: 18) {
      HStack {
        Text("Question \(page+1) of 3").bold()
        ProgressView(value: Double(page + 1), total: 3).frame(width: 120).tint(teal)
        Spacer()
        Text(page == 2 ? "Code  ·  2 points" : "Concept  ·  1 point").foregroundStyle(teal).bold()
      }
      if page < 2 {
        let q = paper.questions[page]
        Text(verbatim: q.prompt).font(.system(size: 21, weight: .medium)).fixedSize(
          horizontal: false, vertical: true
        ).lineSpacing(3)
        ForEach(q.options.indices, id: \.self) { i in
          let selected = attempt.picks[page] == i
          Button {
            change { $0.picks[page] = i }
          } label: {
            HStack(spacing: 13) {
              Image(systemName: selected ? "largecircle.fill.circle" : "circle").foregroundStyle(
                teal)
              Text(verbatim: q.options[i]).font(.system(size: 16)).multilineTextAlignment(.leading)
              Spacer()
            }.padding(17).background(
              selected ? mint.opacity(0.32) : .white, in: RoundedRectangle(cornerRadius: 11)
            )
            .overlay(RoundedRectangle(cornerRadius: 11).stroke(teal.opacity(selected ? 0.9 : 0.12)))
          }.buttonStyle(.plain)
        }
        Spacer()
      } else {
        Text(verbatim: examTasks[day]).font(.system(size: 18, weight: .medium)).fixedSize(
          horizontal: false, vertical: true
        ).lineSpacing(3)
        Text(
          "Write a complete article from scratch, including all setup, package lines and document boundaries. No code is supplied."
        ).foregroundStyle(.secondary)
        CodeBox(
          value: Binding(get: { attempt.code }, set: { v in change { $0.code = v } }), edit: !busy
        ).frame(minHeight: 125, maxHeight: .infinity).clipShape(RoundedRectangle(cornerRadius: 12))
      }
      HStack {
        Button("← Back") {
          let p = page
          change { $0.page = p - 1 }
        }.buttonStyle(Action()).disabled(page == 0 || busy)
        Spacer()
        Text(busy ? "Compiling…" : "Saved on this Mac").foregroundStyle(.secondary)
        if page < 2 {
          Button("Next question →") {
            let p = page
            change { $0.page = p + 1 }
          }.buttonStyle(Action(primary: true)).disabled(attempt.picks[page] < 0)
        } else {
          Button("Submit exam") { confirm = true }.buttonStyle(Action(primary: true)).disabled(
            attempt.code.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || busy)
        }
      }
    }
  }
  var review: some View {
    VStack(alignment: .leading, spacing: 13) {
      HStack {
        Text("\(attempt.score) / 4").font(.system(size: 28, weight: .bold, design: .serif))
          .foregroundStyle(teal)
        Text(
          "Concepts  \(attempt.marks.prefix(2).filter{$0}.count)/2    Code  \(attempt.marks.suffix(2).filter{$0}.count)/2"
        )
        Spacer()
        Text("Attempt \(number+1)")
      }
      ScrollView {
        VStack(alignment: .leading, spacing: 14) {
          ForEach(0..<2, id: \.self) { i in
            let item = paper.questions[i]
            VStack(alignment: .leading, spacing: 7) {
              Label(
                item.prompt,
                systemImage: attempt.marks[i] ? "checkmark.circle.fill" : "minus.circle"
              ).bold()
              Text("You chose “\(item.options[attempt.picks[i]])”")
              Text(schemes[day].reasons[i]).foregroundStyle(teal)
            }
          }
          Divider()
          Text(old ? paper.task : examTasks[day]).bold()
          Text(verbatim: attempt.code).font(.system(.body, design: .monospaced)).padding(12).frame(
            maxWidth: .infinity, alignment: .leading
          ).background(ink).foregroundStyle(.white).clipShape(RoundedRectangle(cornerRadius: 9))
          ForEach(0..<2, id: \.self) { i in
            Label(
              (old ? schemes[day].targets[i] : examTargets[day][i])
                + (attempt.marks[2 + i] ? "   1/1" : "   0/1"),
              systemImage: attempt.marks[2 + i] ? "checkmark.circle.fill" : "minus.circle")
          }
          if !attempt.error.isEmpty { Text("Compilation issue • " + attempt.error) }
          Text(
            old
              ? "Earlier version • Original fragment score preserved. New attempts require a complete file."
              : "A complete article is required for coding credit. A compile error limits coding credit to one point. The local checker may miss some equivalent forms."
          ).font(.callout).foregroundStyle(.secondary)
        }.textSelection(.enabled).font(.system(size: 15)).frame(
          maxWidth: .infinity, alignment: .leading
        ).padding(18)
      }.background(.white, in: RoundedRectangle(cornerRadius: 12)).id(number)
      HStack {
        Button("Slides") { leave() }.buttonStyle(Action())
        Button("Redo code") { rewrite = true }.buttonStyle(Action())
        Spacer()
        if history != nil {
          Button("Latest attempt") { history = nil }.buttonStyle(Action(primary: true))
        } else {
          Button("New attempt from scratch") {
            record.attempts.append(Attempt(revision: 2))
            record.save(day)
          }.buttonStyle(Action(primary: true))
        }
      }
    }
  }
  var body: some View {
    VStack(alignment: .leading, spacing: 17) {
      HStack {
        Text("DEC \(day+22)    /    DAILY EXAM").tracking(1.5).font(
          .system(size: 12, weight: .bold)
        ).foregroundStyle(teal)
        Spacer()
        if record.active > 0 && attempt.submitted {
          Menu("Past attempts") {
            ForEach(0..<record.active, id: \.self) { i in
              Button("Attempt \(i+1)   ·   \(record.attempts[i].score)/4") { history = i }
            }
          }.fixedSize()
        }
        Button("Close exam") { leave() }.buttonStyle(Action()).disabled(busy)
      }
      Text(days[day]).font(.system(size: 32, weight: .medium, design: .serif))
      if attempt.submitted {
        review
      } else {
        Text("About 5–10 minutes  ·  Open notes  ·  No timer  ·  Feedback after submission")
          .foregroundStyle(.secondary)
        Divider()
        question
      }
    }.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
      .onAppear {
        record = ExamRecord.load(day)
        if !attempt.submitted && attempt.revision == nil { change { $0.revision = 2 } }
      }
      .onDisappear { runID = UUID() }
      .sheet(isPresented: $rewrite) {
        RewriteReview(name: "Exam review • Day \(day+1)", instruction: examTasks[day]) { source in
          let checks = examChecks(day, WrittenFile(source))
          if let i = checks.firstIndex(of: false) {
            return "Check this goal — " + examTargets[day][i]
          }
          return nil
        }
      }
      .alert("Submit all three answers?", isPresented: $confirm) {
        Button("Keep editing", role: .cancel) {}
        Button("Submit") { submit() }
      } message: {
        Text("This attempt will be saved. You can review your results and retry afterward.")
      }
  }
}
