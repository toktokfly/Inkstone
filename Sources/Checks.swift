import Foundation
import SwiftUI

extension WrittenFile {
  var normalized: String {
    body.replacingOccurrences(
      of: #"(?<![\\$])\$([^$\n]+)\$(?!\$)"#, with: #"\\($1\\)"#, options: .regularExpression
    )
    .replacingOccurrences(of: #"\\(?:dfrac|tfrac)"#, with: #"\\frac"#, options: .regularExpression)
    .replacingOccurrences(
      of: #"\s*\\label\s*\{([^{}]+)\}"#, with: #"\\label{$1}"#, options: .regularExpression)
  }
  var classOptions: Set<String> {
    let line = match(#"\\documentclass\s*\[[^\]]+\]"#, setup).first ?? ""
    return Set(
      (line.split(separator: "[").last ?? "").dropLast().split(separator: ",").map {
        $0.trimmingCharacters(in: .whitespacesAndNewlines)
      })
  }
  func extraIssue(_ n: Int, _ source: String) -> String? {
    if let error { return error }
    let lesson = lessons[n]
    let tail = normalized
    let compact = tail.filter { !$0.isWhitespace }
    let pre = setup.filter { !$0.isWhitespace }
    let names = match(#"\\(?:title|author|date)\s*\{[^{}]+\}"#, setup)
    let title = names.contains { $0.hasPrefix("\\title") && hasWord($0) }
    let author = names.contains { $0.hasPrefix("\\author") && hasWord($0) }
    let heading = meets(2, 0)
    let ok: Bool
    switch n {
    case 0: ok = has(#"(?i)\bfirst\s+draft\b"#) && has(#"(?m)^[ \t]*%[ \t]*\S"#, source)
    case 1: ok = has(#"(?s)50\s*\\%.*?(?:\n\s*\n|\\par\b).*?\\\$\s*12"#)
    case 2: ok = has(#"\\textbf\s*\{[^}]*\\emph\s*\{[^}]+\}"#) && has(#"\\texttt\s*\{[^}]+\.tex\}"#)
    case 3: ok = title && author && pre.contains("\\date{December23}") && has(#"\\maketitle\b"#)
    case 4:
      ok =
        has(#"\\tableofcontents\b"#)
        && has(
          #"(?s)\\section\s*\{[^}]+\}.*?\\subsection\s*\{[^}]+\}.*?\\section\s*\{[^}]+\}.*?\\section\*\s*\{[^}]+\}"#
        )
    case 5:
      ok = env("enumerate").contains {
        has(
          #"(?s)\\item\b[^\\]+\\begin\s*\{itemize\}.*?\\item\b.+?\\item\b.+?\\end\s*\{itemize\}\s*\\item\b[^\\]+"#,
          $0)
      }
    case 6: ok = compact.contains("\\(r\\)") && has(#"\\\[A=\\pir\^(?:2|\{2\})\\\]"#, compact)
    case 7: ok = compact.contains(#"\[\beta_{20}+x^{k+2}\]"#)
    case 8: ok = compact.contains(#"\[\left(\frac{x+1}{\sqrt{y+2}}\right)\]"#)
    case 9:
      ok =
        has(#"\\sum_\{i=1\}\^(?:n|\{n\})i"#, compact)
        && has(#"\\int_(?:0|\{0\})\^(?:1|\{1\})x\^(?:2|\{2\})\\,\\mathrm\{d\}x"#, compact)
    case 10:
      ok = env("align*").contains {
        has(#"2a\+4&=10\\\\2a&=6\\\\a&=3"#, $0.filter { !$0.isWhitespace })
      }
    case 11:
      ok =
        env("pmatrix").contains { $0.filter { !$0.isWhitespace }.contains(#"1&0\\0&1"#) }
        && env("cases").contains {
          has(
            #"x&.*?x\\geq?0\\\\-x&(?:\\text\{otherwise\}|.*?x<0)"#, $0.filter { !$0.isWhitespace })
        }
    case 12:
      ok = env("tabular").contains { t in
        let rows = t.components(separatedBy: "\\\\").filter { $0.filter { $0 == "&" }.count == 2 }
        return t.filter { !$0.isWhitespace }.contains("{lcr}") && t.contains("\\hline")
          && rows.count >= 3
      }
    case 13:
      ok = env("figure").contains { t in
        t.contains("\\centering") && t.contains("\\caption")
          && has(
            #"\\resizebox\{0?\.5\\linewidth\}\{!\}\{\\rule\{4cm\}\{1cm\}\}"#,
            t.filter { !$0.isWhitespace })
      }
    case 14:
      ok =
        env("equation").contains { $0.contains("eq:speed") } && compact.contains(#"v=\frac{d}{t}"#)
        && compact.contains(#"\ref{eq:speed}"#) && compact.contains(#"\pageref{eq:speed}"#)
    case 15:
      ok =
        classOptions.isSuperset(of: ["12pt", "letterpaper"]) && pre.contains("margin=1in")
        && pre.contains("geometry") && pre.contains("xcolor")
        && has(#"\\textcolor\s*\{red\}\s*\{[^}]+\}"#)
    case 16:
      ok =
        pre.contains(#"\newcommand{\sq}[1]{(#1)^2}"#) && compact.contains(#"\sq{a+b}"#)
        && compact.contains(#"\sq{t}"#)
    case 17:
      ok =
        pre.contains(#"\newtheorem{lemma}{Lemma}"#) && env("lemma").contains(where: hasWord)
        && env("proof").contains { has(#"\\\(|\$"#, $0) }
    case 18:
      ok = has(
        #"(?s)\\href\s*\{https://www\.learnlatex\.org/en/?\}\s*\{Learn\s+LaTeX\}.*?\\footnote\s*\{[^}]+\}"#
      )
    case 19:
      ok =
        compact.contains(#"\cite{guide}"#)
        && env("thebibliography").contains {
          $0.contains(#"\bibitem{guide}"#) && $0.contains(#"\emph{Learn LaTeX}"#)
            && $0.contains("https://www.learnlatex.org/en")
        }
    case 20:
      ok =
        compact.contains(#"\begin{enumerate}"#) && compact.contains(#"\textbf{Area}"#)
        && has(#"\\\(x\^(?:2|\{2\})\\\)"#, compact)
    case 21:
      ok =
        title && author && compact.contains("\\maketitle") && heading
        && has(#"\\\[.*?\\frac.*?\\\]"#, compact)
    case 22:
      ok =
        heading && !env("equation").isEmpty
        && env("table").contains { t in
          t.contains("\\caption") && t.contains("\\begin{tabular}")
            && t.components(separatedBy: "\\\\").count >= 3
            && match(#"\\label\s*\{[^}]+\}"#, t).contains { label in
              compact.contains(
                label.replacingOccurrences(of: "\\label", with: "\\ref").filter { !$0.isWhitespace }
              )
            }
        }
    default:
      ok =
        title && author
        && has(
          #"(?s)\\maketitle.*?\\begin\{abstract\}.*?\\section\s*\{.*?\\begin\{align\*?\}.*?&.*?\\\\.*?&.*?\\end\{align\*?\}.*?\\section\s*\{.*?\\cite\s*\{.*?\\begin\{thebibliography\}.*?\\bibitem"#
        )
    }
    return ok ? nil : "Your document compiled. Check this requirement — " + lesson.task
  }
}
extension Project {
  func requirements(_ n: Int) -> [Int] {
    var slots = [Int: Int]()
    for (i, c) in cards.prefix(n + 1).enumerated() { slots[c.slot] = i }
    return slots.values.sorted()
  }
  func validate(_ n: Int, _ source: String) -> String? {
    let f = WrittenFile(source)
    if let e = f.error { return e }
    if f.body.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
      return "Add printable words between the document boundaries so there is a page to compile."
    }
    let items = cards
    for i in requirements(n) {
      let c = items[i]
      let text = c.slot < 20 ? f.setup : f.normalized
      let ok: Bool
      switch c.title {
      case "Choose a layout", "Open the document", "Close the document": ok = true
      case "Set the base size": ok = f.classOptions.contains("12pt")
      case "Set the paper size": ok = f.classOptions.isSuperset(of: ["12pt", "letterpaper"])
      case "Print your first words": ok = f.meets(0, 0)
      case "Leave yourself a note": ok = f.has(#"(?m)^[ \t]*%[ \t]*\S"#, source)
      case "Start a paragraph": ok = f.has(#"\S[^\n]*(?:\n[ \t]*\n|\\par\b)\s*\S"#)
      case "Start your report", "Store the title": ok = f.has(#"\\title\s*\{[^}]+\}"#, text)
      case "Give the conclusion a heading": ok = f.match(#"\\section\s*\{[^}]+\}"#).count >= 2
      case "Add a smaller heading": ok = f.has(#"(?s)\\section\s*\{.+?\\subsection\s*\{[^}]+\}"#)
      case "Nest a bullet list":
        ok = f.env("enumerate").contains {
          f.has(
            #"(?s)\\item\b.+?\\begin\s*\{itemize\}.*?\\item\b.+?\\end\s*\{itemize\}.*?\\item\b.+?\\end"#,
            $0)
        }
      case "Split a formula into cases":
        ok = f.env("cases").contains { block in
          let flat = block.filter { !$0.isWhitespace }.replacingOccurrences(
            of: "\\geq", with: "\\ge"
          ).replacingOccurrences(of: "\\leq", with: "\\le")
          let pairs = [("\\ge", "<"), ("<", "\\ge"), ("\\le", ">"), (">", "\\le")]
          return pairs.contains { a, b in
            let first = NSRegularExpression.escapedPattern(for: a)
            let second = NSRegularExpression.escapedPattern(for: b)
            return f.has(
              #"^\\begin\{cases\}\d+&x"# + first + #"0\\\\\d+&x"# + second
                + #"0(?:\\\\)?\\end\{cases\}$"#, flat)
          } && f.has(#"f\(x\)=\\begin\{cases\}"#, text.filter { !$0.isWhitespace })
        }
      case "Write a Greek letter": ok = f.has(#"\\pi\s+[A-Za-z]"#)
      case "Set the limits", "Finish the differential":
        ok = f.match(c.rule, text).contains { c.issue($0) == nil }
      case "Add a font package", "Prepare the bullet symbols", "Enable links",
        "Load graphics tools", "Load a package", "Enable color", "Prepare a proof":
        let name = String(c.example.split(separator: "{").last!.dropLast())
        ok = f.match(#"\\usepackage\s*(?:\[[^\]]*\])?\s*\{[^}]+\}"#, text).contains { line in
          (line.split(separator: "{").last ?? "").dropLast().split(separator: ",").map {
            $0.trimmingCharacters(in: .whitespaces)
          }.contains(name)
        }
      case "A root inside a fraction": ok = f.has(c.rule, text)
      default:
        let fmt = text.replacingOccurrences(
          of: #"(\\[A-Za-z]+)\s+(?=\{)"#, with: "$1", options: .regularExpression)
        ok = f.has(c.rule, fmt) || f.has(c.rule, text)
      }
      if !ok {
        return (i == n ? "Current skill" : "Earlier skill") + " — " + c.title + ". " + c.task
      }
    }
    return nil
  }
}

struct RewriteReview: View {
  let name: String
  let instruction: String
  let evaluate: (String) -> String?
  @Environment(\.dismiss) private var close
  @State private var text = ""
  @State private var note = ""
  @State private var id = UUID()
  @State private var busy = false
  @State private var worked = false
  @State private var pdf: Data?
  @State private var showPDF = false
  @State private var confirm = false
  func check() {
    let code = text
    let key = UUID()
    if let error = WrittenFile(code).error {
      note = error
      return
    }
    id = key
    busy = true
    note = ""
    DispatchQueue.global(qos: .userInitiated).async {
      let result = compile(code)
      let problem =
        result.message.isEmpty && result.pdf != nil
        ? evaluate(code)
        : (result.message.isEmpty ? "Write printable content in your article." : result.message)
      DispatchQueue.main.async {
        guard key == id else { return }
        busy = false
        worked = problem == nil
        pdf = result.pdf
        note = problem ?? "Complete file checked. Your original work and scores are unchanged."
      }
    }
  }
  var body: some View {
    VStack(alignment: .leading, spacing: 13) {
      HStack {
        Text(name).font(.title2.bold())
        Spacer()
        Button("Close") { if text.isEmpty { close() } else { confirm = true } }.buttonStyle(
          Action())
      }
      Text(
        "Unscored practice  ·  Write a complete article yourself. Closing discards this scratch file."
      ).foregroundStyle(teal)
      Text(instruction).font(.system(size: 16, weight: .medium)).fixedSize(
        horizontal: false, vertical: true)
      if showPDF, let data = pdf {
        Preview(data: data, focus: false)
      } else {
        CodeBox(
          value: Binding(
            get: { text },
            set: {
              text = $0
              id = UUID()
              note = ""
              worked = false
              pdf = nil
              busy = false
            }), edit: true
        ).clipShape(RoundedRectangle(cornerRadius: 10))
      }
      if !note.isEmpty { Text(note).foregroundStyle(worked ? teal : ink).lineLimit(3) }
      HStack {
        if pdf != nil {
          Button(showPDF ? "Code" : "View PDF") { showPDF.toggle() }.buttonStyle(Action())
        }
        Spacer()
        Button(busy ? "Checking…" : "Check full file") { check() }.buttonStyle(
          Action(primary: true)
        ).disabled(busy)
      }
    }.padding(24).frame(width: 740, height: 570).background(paper).foregroundStyle(ink)
      .preferredColorScheme(.light)
      .interactiveDismissDisabled(!text.isEmpty)
      .alert("Discard this scratch file?", isPresented: $confirm) {
        Button("Keep writing", role: .cancel) {}
        Button("Discard", role: .destructive) { close() }
      }
  }
}
