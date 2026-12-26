import Foundation

struct Scheme {
  let correct: [Int]
  let reasons: [String]
  let targets: [String]
  let patterns: [String]
  init(
    _ a: Int, _ b: Int, _ whyA: String, _ whyB: String, _ x: String, _ y: String, _ p: String,
    _ q: String
  ) {
    correct = [a, b]
    reasons = [whyA, whyB]
    targets = [x, y]
    patterns = [p, q]
  }
}
let schemes = [
  Scheme(
    1, 2, "An unescaped percent sign hides the rest of that line.",
    "Emphasis responds to the current type style. Bold requests a particular weight.",
    "Bold scope around Alert", "Visible percent sign after 75", #"^\\textbf\s*\{Alert\}"#,
    #"75\\%$"#),
  Scheme(
    0, 2, "The title declaration stores information. The body needs a command to print it.",
    "The subsection counter belongs to the current section.", "Numbered Trips heading",
    "Two ordered list entries in sequence", #"^\\section\s*\{Trips\}"#,
    #"\\begin\s*\{enumerate\}\s*\\item\s+Walk\s*\\item\s+Cycle\s*\\end\s*\{enumerate\}$"#),
  Scheme(
    1, 0, "A caret takes one token unless braces group multiple characters.",
    "Inline math stays on the text baseline. A display starts a separate line.",
    "Display opening and fraction order", "Addition, root and display ending",
    #"^\\\[\s*\\frac\s*\{\s*5\s*\}\s*\{\s*9\s*\}"#, #"\+\s*\\sqrt\s*\{\s*7\s*\}\s*\\\]$"#),
  Scheme(
    2, 1, "The star suppresses numbering while keeping alignment.",
    "The lower limit goes below the operator. The upper limit sits above.",
    "Display and matrix boundaries", "Two rows with correctly placed entries",
    #"^\\\[\s*\\begin\s*\{pmatrix\}[\s\S]*\\end\s*\{pmatrix\}\s*\\\]$"#,
    #"\\begin\s*\{pmatrix\}\s*4\s*&\s*8\s*\\\\\s*1\s*&\s*3\s*(?:\\\\)?\s*\\end\s*\{pmatrix\}"#),
  Scheme(
    0, 1, "A figure floats so the typesetter can find suitable space.",
    "An object’s number and physical page are separate counters.",
    "Tabular with left and right alignment", "Header and data in the requested cells",
    #"^\\begin\s*\{tabular\}\s*\{\s*l\s*r\s*\}[\s\S]*\\end\s*\{tabular\}$"#,
    #"\}\s*Team\s*&\s*Wins\s*\\\\\s*Owls\s*&\s*6\s*(?:\\\\)?\s*\\end\s*\{tabular\}"#),
  Scheme(
    1, 0, "The first supplied argument replaces #1 in the definition.",
    "The first name is for the environment in your source. The second is the printed heading.",
    "Geometry with two-centimeter margins", "Color package loaded separately",
    #"^\\usepackage\s*\[\s*margin\s*=\s*(?:2cm|20mm)\s*\]\s*\{geometry\}"#,
    #"\\usepackage\s*\{xcolor\}$"#),
  Scheme(
    2, 0, "A citation needs the same key as its bibliography entry.",
    "LaTeX expects the most recently opened environment to close under the same name.",
    "Correct link destination and visible text", "Footnote following the link",
    #"^\\href\s*\{https://example\.org/?\}\s*\{Notes\}"#, #"\}\s*\\footnote\s*\{Draft\}$"#),
  Scheme(
    2, 1, "The caption advances the table counter. A later label saves that number.",
    "The source is editable. A PDF preserves the finished layout for readers.",
    "Numbered Results heading", "Numbered formula with the label inside",
    #"^\\section\s*\{Results\}"#,
    #"\\begin\s*\{equation\}\s*(?:\\label\s*\{eq:trip\}\s*d\s*=\s*v\s*t|d\s*=\s*v\s*t\s*\\label\s*\{eq:trip\})\s*\\end\s*\{equation\}$"#
  ),
]
func grade(_ d: Int, _ input: Attempt) -> Attempt {
  var result = input
  result.revision = 2
  result.marks = (0..<2).map { input.picks[$0] == schemes[d].correct[$0] }
  let f = WrittenFile(input.code)
  if let issue = f.error {
    result.error = issue
    result.marks += [false, false]
    return result
  }
  var checks = examChecks(d, f)
  let run = compile(input.code)
  if run.pdf == nil || !run.message.isEmpty {
    result.error = run.message.isEmpty ? "No printable page was produced." : run.message
    checks = [checks[0], !checks[0] && checks[1]]
  }
  result.marks += checks
  return result
}

func examChecks(_ d: Int, _ f: WrittenFile) -> [Bool] {
  let body = f.normalized
  let display = f.match(
    #"(?s)\\\[.*?\\\]|\$\$.*?\$\$|\\begin\{(?:equation\*?|displaymath)\}.*?\\end\{(?:equation\*?|displaymath)\}"#,
    body
  ).map { $0.filter { !$0.isWhitespace } }
  let heading = f.match(#"\\section\s*\{(?:[^{}]|\{[^{}]*\})+\}"#).first(where: f.hasWord)
  let after = heading.flatMap { body.range(of: $0) }.map { String(body[$0.upperBound...]) } ?? body
  var checks: [Bool]
  switch d {
  case 0:
    checks = [
      f.match(#"\\textbf\s*\{(?:[^{}]|\{[^{}]*\})+\}"#).contains(where: f.hasWord), f.meets(0, 2),
    ]
  case 1:
    checks = [
      heading != nil,
      f.meets(1, 2) && after.contains("\\begin")
        && f.env("enumerate").contains { after.contains($0) },
    ]
  case 2:
    let fraction = #"\\frac(?:5|\{5\})(?:9|\{9\})"#
    let root = #"\+\\sqrt(?:7|\{7\})"#
    let first = display.contains { f.has(fraction, $0) }
    checks = [first, display.contains { f.has((first ? fraction : "") + root, $0) }]
  case 3:
    checks = [
      display.contains { $0.contains(#"\begin{pmatrix}"#) && $0.contains(#"\end{pmatrix}"#) },
      f.env("pmatrix").contains {
        f.has(#"\}4&8\\\\1&3(?:\\\\)?\\end"#, $0.filter { !$0.isWhitespace })
      },
    ]
  case 4:
    let grids = f.env("tabular").map {
      $0.filter { !$0.isWhitespace }.replacingOccurrences(of: "\\hline", with: "")
    }
    checks = [
      grids.contains { f.has(#"\{\|?l\|?r\|?\}"#, $0) },
      grids.contains { f.has(#"(?i)Team&Wins\\\\Owls&6(?:\\\\)?\\end"#, $0) },
    ]
  case 5:
    let setup = f.setup.filter { !$0.isWhitespace }
    checks = [
      setup.contains("geometry") && f.has(#"margin=(?:2cm|20mm)(?:,|\]|\})"#, setup),
      f.has(#"\\usepackage(?:\[[^\]]*\])?\{(?:[^{}]*,)?xcolor(?:,[^{}]*)?\}"#, setup)
        && f.hasWord(body),
    ]
  case 6:
    let link = #"\\href\s*\{https://example\.org/?\}\s*\{[^{}]*\p{L}[^{}]*\}"#
    let first = f.has(link)
    checks = [first, f.has((first ? link + "\\s*" : "") + #"\\footnote\s*\{[^{}]*\p{L}[^{}]*\}"#)]
  default:
    checks = [
      heading != nil,
      f.env("equation").contains { t in
        let m = t.filter { !$0.isWhitespace }
        return after.contains(t) && m.contains(#"\label{eq:trip}"#)
          && m.replacingOccurrences(of: #"\label{eq:trip}"#, with: "").contains(#"}d=vt\end"#)
      },
    ]
  }
  return checks
}
