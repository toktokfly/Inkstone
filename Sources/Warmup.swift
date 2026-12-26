import SwiftUI

struct Drill {
  let tag, why, sample, task, tip, pattern: String
  init(
    _ tag: String, _ why: String, _ sample: String, _ task: String, _ tip: String, _ pattern: String
  ) {
    self.tag = tag
    self.why = why
    self.sample = sample
    self.task = task
    self.tip = tip
    self.pattern = pattern
  }
  func issue(_ input: String) -> String? {
    let s = input.trimmingCharacters(in: .whitespacesAndNewlines)
    if s.isEmpty { return "Add this step inside your document." }
    if s.hasPrefix("/") && sample.hasPrefix("\\") {
      return "Use a backslash (\\) to start a command. Your slash faces the other way."
    }
    if s.filter({ $0 == "{" }).count != s.filter({ $0 == "}" }).count {
      return "Count your curly braces. Each opening brace needs a closing brace."
    }
    if s.contains("\\ %") { return "Remove the space between the backslash and percent sign." }
    if s.contains("\\subsection") && pattern.contains("enumerate") {
      return "A subsection makes a heading. Use a list environment for the entries."
    }
    if s.range(of: "\\A(?:" + pattern + ")\\z", options: .regularExpression) == nil {
      if s.range(of: "\\A(?:" + pattern + ")\\z", options: [.regularExpression, .caseInsensitive])
        != nil
      {
        return
          "Check upper and lower case against the instructions. Command names are case sensitive."
      }
      return tip
    }
    return nil
  }
}
let warmNames = [
  "Make a sale sign", "Plan a picnic", "Write a geometry note", "Show a calculation",
  "Record two measurements", "Style a field report", "Credit a guide", "Publish a short report",
]
let drills: [[Drill]] = [
  [
    Drill(
      "First words",
      "Plain text prints as you type it. Start with the article layout. The begin and end lines mark where your printable words go. Open Show file structure if you need a reminder.",
      "Winter market", "Write a short market name in plain text. Choose your own words.",
      "Include a plain-text name outside any formatting commands.", #"Summer\s+market"#),
    Drill(
      "Bold text",
      "A backslash starts a command. The command textbf makes the words inside its curly braces bold.",
      #"\textbf{Special}"#, "Make a word of your choice bold.",
      "Put a word inside the bold command.", #"\\textbf\s*\{Sale\}"#),
    Drill(
      "Print a symbol",
      "A bare % starts a hidden comment. Put a backslash directly before it to make the sign print.",
      #"10\%"#, "Write a discount with a number and a visible percent sign.",
      "Put a number before the escaped percent sign.", #"30\\%"#),
    Drill(
      "Combine two skills",
      "Commands can contain escaped symbols. Here the whole percentage prints in bold.",
      #"\textbf{40\%}"#, "Keep the first discount and add another percentage entirely in bold.",
      "Include two discounts. Put the second number and its escaped sign inside the same bold group.",
      #"\\textbf\s*\{15\\%\}"#),
  ],
  [
    Drill(
      "Review • Day 1",
      "Emphasis usually makes words slant. The braces tell LaTeX where that style stops.",
      #"\emph{Weekend}"#, "Emphasize a day of your choice.",
      "Use emph around the day in ordinary text.", #"\\emph\s*\{Saturday\}"#),
    Drill(
      "Today • Heading",
      "A section gives a main heading its number automatically. The heading text goes inside braces.",
      #"\section{Dinner}"#, "Make a numbered section with your own title.",
      "Use section without a star and supply a nonempty title.", #"\\section\s*\{Picnic\}"#),
    Drill(
      "Today • Numbered list",
      "A list needs matching boundaries. Each item starts a new entry. The number comes from enumerate.",
      "\\begin{enumerate}\n\\item Stir\n\\item Serve\n\\end{enumerate}",
      "Write a numbered list with at least two actions of your own. Use one item per action.",
      "Check that both item commands are between the opening and closing enumerate lines.",
      #"\\begin\s*\{enumerate\}\s*\\item\s+Pack\s*\\item\s+Leave\s*\\end\s*\{enumerate\}"#),
    Drill(
      "Combine • Days 1 + 2",
      "A smaller heading can contain a style command. Close the style before closing the heading.",
      #"\subsection{\emph{Menu}}"#,
      "Make a subsection under the main section. Emphasize its title.",
      "Use subsection on the outside and emph on the inside.",
      #"\\subsection\s*\{\s*\\emph\s*\{Drinks\}\s*\}"#),
  ],
  [
    Drill(
      "Review • Day 2",
      "A main heading starts a numbered section. You supply the name and LaTeX supplies the number.",
      #"\section{Lengths}"#, "Add a numbered section called Squares.",
      "Check the section command and the capital S in Squares.", #"\\section\s*\{Squares\}"#),
    Drill(
      "Review • Day 1",
      "Bold type makes a label stand out. Only the text inside the braces changes.",
      #"\textbf{Width}"#, "Add a bold label for a side length.",
      "Put a word inside the bold command.", #"\\textbf\s*\{Side\}"#),
    Drill(
      "Today • Inline math",
      "Backslash and parentheses keep a variable on the same line as the words beside it.",
      #"\(t\)"#, "Write the lowercase variable s in inline math. Include both math markers.",
      "Use parentheses with a backslash before each one.", #"\\\(\s*s\s*\\\)"#),
    Drill(
      "Today • Display math",
      "Backslash and square brackets center a formula. The caret raises the character that follows.",
      #"\[ B=t^3 \]"#,
      "Display A equal to s squared. Use a capital A, lowercase s and a caret for the power.",
      "Use square display markers around the equality. The exponent is 2.",
      #"\\\[\s*A\s*=\s*s\s*\^\s*(?:2|\{2\})\s*\\\]"#),
  ],
  [
    Drill(
      "Review • Day 2", "A section introduces the calculation you are about to show.",
      #"\section{Practice}"#, "Create a numbered section named Algebra.",
      "Check the command for a main heading and the spelling of Algebra.",
      #"\\section\s*\{Algebra\}"#),
    Drill(
      "Review • Day 3",
      "In math mode, frac puts the first group over the second. Inline math keeps it in the sentence.",
      #"\(\frac{2}{5}\)"#, "Write three quarters as a stacked fraction inside inline math.",
      "Put 3 in the numerator group and 4 in the denominator group. Use inline markers.",
      #"\\\(\s*\\frac\s*\{3\}\s*\{4\}\s*\\\)"#),
    Drill(
      "Today • Limits",
      "In a display, sum draws ∑. The underscore gives the starting index and the caret gives the last value.",
      #"\[ \sum_{j=1}^4 j \]"#,
      "Display the sum of k from k=1 through 6. Use k as the term after the limits.",
      "Group the starting condition in braces. Use 6 as the upper limit and finish with k.",
      #"\\\[\s*\\sum\s*_\s*\{\s*k\s*=\s*1\s*\}\s*\^\s*(?:6|\{6\})\s*k\s*\\\]"#),
    Drill(
      "Combine • Days 3 + 4",
      "The align* environment supplies math mode. Place & before each equals sign and finish the first row with two backslashes. The star hides row numbers.",
      #"\begin{align*}"# + "\n" + #"3t &= 9 \\"# + "\n" + #"t &= 3"# + "\n" + #"\end{align*}"#,
      "Use align* for two rows. Show 2x = 8 on top and x = 4 beneath. Line up the equals signs.",
      "Keep both rows inside align*. Use two backslashes only between the rows.",
      #"\\begin\s*\{align\*\}\s*2\s*x\s*&\s*=\s*8\s*\\\\\s*x\s*&\s*=\s*4\s*\\end\s*\{align\*\}"#),
  ],
  [
    Drill(
      "Review • Day 2", "A numbered heading organizes the measurements that follow.",
      #"\section{Heights}"#, "Make a numbered section named Times.",
      "Use a numbered section with a title.", #"\\section\s*\{Times\}"#),
    Drill(
      "Review • Days 3 + 4",
      "In a math display, text keeps units upright. A backslash and comma insert a thin space before the unit.",
      #"\[ d=3\,\text{m} \]"#,
      "Display t = 6 followed by a thin space and the unit s. Use text for the unit.",
      "Use the display markers. Insert the backslash and comma after 6, then put s inside text.",
      #"\\\[\s*t\s*=\s*6\s*\\,\s*\\text\s*\{s\}\s*\\\]"#),
    Drill(
      "Today • Make a grid",
      "The letters lr align two columns left and right. As in aligned equations, & separates cells and two backslashes end a row.",
      "\\begin{tabular}{lr}\n" + #"Food & Cost \\"# + "\nTea & 2\n\\end{tabular}",
      "Write a complete tabular grid with lr columns. Use Run and Time as headings, then A and 6 in the next row.",
      "Use one & per row. Put a double backslash between the header and data.",
      #"\\begin\s*\{tabular\}\s*\{lr\}\s*Run\s*&\s*Time\s*\\\\\s*A\s*&\s*6\s*(?:\\\\)?\s*\\end\s*\{tabular\}"#
    ),
    Drill(
      "Today • Number a formula",
      "An equation environment gives the formula a number and supplies math mode. You do not need extra display brackets.",
      "\\begin{equation}\nd=vt\n\\end{equation}",
      "Write a numbered equation showing t=6. Include both environment boundaries.",
      "Start and end equation around just the equality.",
      #"\\begin\s*\{equation\}\s*t\s*=\s*6\s*\\end\s*\{equation\}"#),
  ],
  [
    Drill(
      "Review • Day 5",
      "Inside a numbered equation, label stores the equation number under a private name.",
      "\\begin{equation}\nx=8\n\\label{eq:test}\n\\end{equation}",
      "Make a numbered equation showing h=9. Inside it, add the label eq:height after the equality.",
      "Put the label before the closing equation line. Use the exact key eq:height.",
      #"\\begin\s*\{equation\}\s*h\s*=\s*9\s*\\label\s*\{eq:height\}\s*\\end\s*\{equation\}"#),
    Drill(
      "Review • Day 5",
      "A reference looks up a saved number. The tilde keeps the word and number on the same line.",
      #"Formula~\ref{eq:test}"#,
      "Write Equation followed by a tilde and a reference to eq:height. Leave off the period.",
      "Use ref with the label key from the last step.", #"Equation~\\ref\s*\{eq:height\}"#),
    Drill(
      "Today • Color",
      "The textcolor command takes a color name and then the words to color. Load xcolor in the preamble.",
      #"\textcolor{red}{Stop}"#, "Print a label of your choice in blue.",
      "Use lowercase blue first and the label second.", #"\\textcolor\s*\{blue\}\s*\{Height\}"#),
    Drill(
      "Combine • Days 1 + 6",
      "One command can go inside another. The outer command picks the color. The inner command adds weight.",
      #"\textcolor{red}{\textbf{Stop}}"#,
      "Add a second word, both blue and bold. Use textcolor on the outside.",
      "Keep the entire bold command inside the second color group.",
      #"\\textcolor\s*\{blue\}\s*\{\s*\\textbf\s*\{Peak\}\s*\}"#),
  ],
  [
    Drill(
      "Review • Day 6",
      "Color takes two inputs. The color name comes before the words the reader sees.",
      #"\textcolor{red}{Tools}"#, "Make a heading word blue.",
      "Use lowercase blue and your chosen word.", #"\\textcolor\s*\{blue\}\s*\{Resources\}"#),
    Drill(
      "Today • Web link",
      "The first group of href is the destination. The second is the clickable text. Load hyperref in the preamble.",
      #"\href{https://example.org}{Visit}"#,
      "Use href to link your own words to https://www.learnlatex.org/en/.",
      "Use the full address in the first braces. Put visible text in the second.",
      #"\\href\s*\{https://www\.learnlatex\.org/en/\}\s*\{Course guide\}"#),
    Drill(
      "Today • Footnote",
      "A footnote places a small number here and prints your note at the bottom of the page.",
      #"\footnote{Draft}"#, "Add a footnote with a short note of your choice.",
      "Use the footnote command with your note inside one group.", #"\\footnote\s*\{Read later\}"#),
    Drill(
      "Combine • Days 1 + 7",
      "You can emphasize the visible words of a link without changing its address.",
      #"\href{https://example.org}{\emph{Read}}"#,
      "Link to https://www.latex-project.org/ and emphasize your link text.",
      "Leave the address unchanged. Put emph inside the second group of href.",
      #"\\href\s*\{https://www\.latex-project\.org/\}\s*\{\s*\\emph\s*\{Project\}\s*\}"#),
  ],
  [
    Drill(
      "Review • Day 2",
      "A section heading marks where the report moves from the summary into the evidence.",
      #"\section{Findings}"#, "Add the numbered heading Speed.",
      "Use a main section with a capital S in Speed.", #"\\section\s*\{Speed\}"#),
    Drill(
      "Today • Abstract",
      "An abstract gives readers a short summary before the first section. Put one sentence between matching boundaries.",
      "\\begin{abstract}\nWe compare routes.\n\\end{abstract}",
      "Insert an abstract above your first heading. Write a short summary in your own words.",
      "Check both abstract boundaries and place the summary before the first numbered section.",
      #"\\begin\s*\{abstract\}\s*We\s+record\s+speed\.\s*\\end\s*\{abstract\}"#),
    Drill(
      "Combine • Days 3 + 5",
      "A numbered equation already uses math mode. A fraction can sit inside it without display brackets.",
      "\\begin{equation}\na=\\frac{b}{c}\n\\end{equation}",
      "Make a numbered equation with v equal to the stacked fraction d over t. Use lowercase letters.",
      "Use equation around the equality. Put d above t using frac.",
      #"\\begin\s*\{equation\}\s*v\s*=\s*\\frac\s*\{d\}\s*\{t\}\s*\\end\s*\{equation\}"#),
    Drill(
      "Combine • Days 7 + 8",
      "A citation connects a claim to a bibliography entry. Create a bibliography entry with the key motion.",
      #"See~\cite{map}."#,
      "Write See followed by a tilde, a citation using the key motion, and a period. Then write a thebibliography environment with {9} and one bibitem keyed motion. Give it a short plain-text description.",
      "Use cite with the exact lowercase key. End the sentence outside the closing brace.",
      #"See~\\cite\s*\{motion\}\."#),
  ],
]

let recallGoals = [
  ["A plain-text name", "A word in bold", "A visible percentage", "A second percentage in bold"],
  [
    "An emphasized day", "A numbered section", "A list with at least two numbered items",
    "An emphasized subsection title",
  ],
  ["A numbered section", "A bold word", "Lowercase s in inline math", "A = s² in display math"],
  [
    "A numbered section", "Three quarters as an inline stacked fraction",
    "Display the sum of k from 1 to 6", "Two aligned rows for 2x = 8 and x = 4",
  ],
  [
    "A numbered section", "Display t = 6 with a thin space before the unit s",
    "Two columns with Run and Time over A and 6", "Numbered equation t = 6",
  ],
  [
    "Numbered equation h = 9 with key eq:height", "Equation followed by its number using a tilde",
    "A blue word", "A second word in blue and bold",
  ],
  [
    "A blue word", "A link to Learn LaTeX", "A footnote", "An emphasized link to the LaTeX Project",
  ],
  [
    "A numbered section", "An abstract before the first heading",
    "Numbered equation with v equal to d over t",
    "See followed by the motion citation and its source list",
  ],
]
let setupNotes = [
  "", "", "", "", "Load amsmath for the unit text.", "Load xcolor for colored text.",
  "Load xcolor and hyperref for color and links.", "",
]
func warmSetup(_ day: Int, _ step: Int) -> String {
  let extra = day == 3 && step == 3 ? "Load amsmath for aligned equations." : setupNotes[day]
  return "Write an article with both document boundaries. " + extra
}
func warmOrder(_ day: Int, _ step: Int) -> [Int] {
  var indices = Array(0...step)
  if day == 7 && step >= 1 { indices.swapAt(0, 1) }
  return indices
}
struct WrittenFile {
  let setup: String
  let body: String
  let error: String?
  init(_ raw: String) {
    let lines = raw.components(separatedBy: .newlines).map { line -> String in
      var escape = false
      for i in line.indices {
        if line[i] == "%" && !escape { return String(line[..<i]) }
        escape = line[i] == "\\" && !escape
      }
      return line
    }
    let s = lines.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
    guard let start = s.range(of: #"\\begin\s*\{document\}"#, options: .regularExpression) else {
      setup = s
      body = ""
      error = "Write a complete article. Open the document after your setup lines."
      return
    }
    setup = String(s[..<start.lowerBound])
    guard
      let stop = s.range(
        of: #"\\end\s*\{document\}"#, options: .regularExpression,
        range: start.upperBound..<s.endIndex)
    else {
      body = ""
      error = "Close the document after all the body content."
      return
    }
    body = String(s[start.upperBound..<stop.lowerBound])
      .replacingOccurrences(
        of:
          #"(?s)\\begin\{(?:verbatim\*?|comment)\}.*?\\end\{(?:verbatim\*?|comment)\}|\\verb\*?(.).*?\1|\\iffalse\b.*?\\fi\b"#,
        with: "", options: .regularExpression
      )
      .replacingOccurrences(
        of:
          #"\\(?:newcommand|renewcommand|providecommand)\*?\s*\{[^{}]*\}(?:\[\d\])?\s*\{(?:[^{}]|\{[^{}]*\})*\}"#,
        with: "", options: .regularExpression)
    if setup.range(
      of: #"^\\documentclass\s*(?:\[[^\]]*\])?\s*\{article\}"#, options: .regularExpression) == nil
    {
      error =
        "Start with an article class declaration. Write your own preamble and document boundaries."
    } else if !s[stop.upperBound...].trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
      error = "Put everything you want printed before the closing document line."
    } else {
      error = nil
    }
  }
  func match(_ p: String, _ text: String? = nil) -> [String] {
    let t = text ?? body
    guard let rx = try? NSRegularExpression(pattern: p) else { return [] }
    return rx.matches(in: t, range: NSRange(t.startIndex..., in: t)).compactMap {
      guard let r = Range($0.range, in: t) else { return nil }
      return String(t[r])
    }
  }
  func has(_ p: String, _ text: String? = nil) -> Bool { !match(p, text).isEmpty }
  func env(_ name: String) -> [String] {
    let escaped = NSRegularExpression.escapedPattern(for: name)
    return match(#"(?s)\\begin\s*\{"# + escaped + #"\}(.*?)\\end\s*\{"# + escaped + #"\}"#)
  }
  func content(_ s: String) -> String {
    s.replacingOccurrences(
      of: #"\\(?:begin|end|label|ref|cite)\s*\{[^{}]*\}|\\[A-Za-z]+\*?"#, with: "",
      options: .regularExpression)
  }
  func hasWord(_ s: String) -> Bool { content(s).contains(where: { $0.isLetter }) }
  func setupIssue(_ day: Int, _ step: Int) -> String? {
    if let error { return error }
    var needed = [String]()
    if day == 3 && step == 3 || day == 4 && step >= 1 { needed.append("amsmath") }
    if day == 5 && step >= 2 || day == 6 { needed.append("xcolor") }
    if day == 6 && step >= 1 { needed.append("hyperref") }
    let packages = match(#"\\usepackage\s*(?:\[[^\]]*\]\s*)?\{[^}]+\}"#, setup)
      .flatMap {
        String($0.split(separator: "{").last ?? "").dropLast().split(separator: ",").map {
          $0.trimmingCharacters(in: .whitespacesAndNewlines)
        }
      }
    for p in needed where !packages.contains(p) {
      return "Add the \(p) package in your preamble, above the document opening."
    }
    return nil
  }
  func meets(_ d: Int, _ i: Int) -> Bool {
    let heading = match(#"\\section\s*(?:\[[^\]]*\]\s*)?\{(?:[^{}]|\{[^{}]*\})*\}"#).first(
      where: hasWord)
    let bold = match(#"\\textbf\s*\{(?:[^{}]|\{[^{}]*\})*\}|\{\s*\\bfseries\b[^{}]*\}"#)
    let emph = #"\\emph\s*\{[^{}]*\p{L}[^{}]*\}"#
    let discount = #"(?<!\d)\d+(?:\.\d+)?\s*\\%"#
    let blue = #"\\textcolor\s*\{blue\}\s*\{[^{}]*\p{L}[^{}]*\}"#
    let math = body.filter { !$0.isWhitespace }
    func inline(_ expr: String) -> Bool {
      has(#"\\\("# + expr + #"\\\)|(?<![\\$])\$"# + expr + #"\$(?!\$)"#, math)
    }
    func display(_ expr: String) -> Bool {
      has(
        #"\\\["# + expr + #"\\\]|\$\$"# + expr + #"\$\$|\\begin\{(?:displaymath|equation\*?)\}"#
          + expr + #"\\end\{(?:displaymath|equation\*?)\}"#, math)
    }
    switch (d, i) {
    case (0, 0):
      var plain = body
      for _ in 0..<5 {
        plain = plain.replacingOccurrences(
          of: #"\\[A-Za-z]+\*?\s*\{[^{}]*\}"#, with: " ", options: .regularExpression)
      }
      return has(#"\p{L}+"#, content(plain))
    case (0, 1), (2, 1): return bold.contains(where: hasWord)
    case (0, 2): return has(discount)
    case (0, 3): return match(discount).count >= 2 && bold.contains { has(discount, $0) }
    case (1, 0):
      let outside = body.replacingOccurrences(
        of: #"\\subsection\s*\{(?:[^{}]|\{[^{}]*\})*\}"#, with: " ", options: .regularExpression)
      return has(emph, outside)
    case (1, 1), (2, 0), (3, 0), (4, 0), (7, 0): return heading != nil
    case (1, 2):
      for list in env("enumerate") {
        let flat = list.replacingOccurrences(
          of: #"(?s)\\begin\s*\{itemize\}.*?\\end\s*\{itemize\}"#, with: " ",
          options: .regularExpression)
        let items = match(#"(?s)\\item\b.*?(?=\\item\b|\\end\s*\{enumerate\})"#, flat)
        if items.filter({ hasWord($0) || content($0).contains(where: { $0.isNumber }) }).count >= 2
        {
          return true
        }
      }
      return false
    case (1, 3):
      guard let heading, let r = body.range(of: heading) else { return false }
      return has(#"\\subsection\s*\{\s*"# + emph + #"\s*\}"#, String(body[r.upperBound...]))
    case (2, 2): return inline(#"s"#)
    case (2, 3): return display(#"A=s\^(?:2|\{2\})"#)
    case (3, 1): return inline(#"\\(?:d|t)?frac(?:\{3\}|3)(?:\{4\}|4)"#)
    case (3, 2):
      return display(#"\\sum(?:\\limits)?(?:_\{k=1\}\^(?:6|\{6\})|\^(?:6|\{6\})_\{k=1\})k"#)
    case (3, 3):
      return env("align*").contains {
        has(#"2x(?:&=|=&)8\\\\x(?:&=|=&)4"#, $0.filter { !$0.isWhitespace })
      }
    case (4, 1): return display(#"t=6(?:\\,|\\thinspace)\\text\{s\}"#)
    case (4, 2):
      return env("tabular").contains {
        has(
          #"(?i)\{l\|?r\}(?:\\hline)*Run&Time\\\\(?:\\hline)*A&6(?:\\\\)?(?:\\hline)*\\end"#,
          $0.filter { !$0.isWhitespace })
      }
    case (4, 3):
      return env("equation").contains { has(#"\}t=6\\end"#, $0.filter { !$0.isWhitespace }) }
    case (5, 0):
      return env("equation").contains {
        has(#"h=9\\label\{eq:height\}"#, $0.filter { !$0.isWhitespace })
      }
    case (5, 1): return has(#"(?i:Equation)\s*~\s*\\ref\s*\{eq:height\}"#)
    case (5, 2), (6, 0): return has(blue)
    case (5, 3): return has(#"\\textcolor\s*\{blue\}\s*\{\s*\\textbf\s*\{[^{}]*\p{L}[^{}]*\}\s*\}"#)
    case (6, 1):
      return has(#"\\href\s*\{https://www\.learnlatex\.org/en/?\}\s*\{[^{}]*\p{L}[^{}]*\}"#)
    case (6, 2): return match(#"\\footnote\s*\{(?:[^{}]|\{[^{}]*\})*\}"#).contains(where: hasWord)
    case (6, 3):
      return has(#"\\href\s*\{https://www\.latex-project\.org/?\}\s*\{\s*"# + emph + #"\s*\}"#)
    case (7, 1):
      guard let heading, let h = body.range(of: heading) else { return false }
      return env("abstract").contains { hasWord($0) && body[..<h.lowerBound].contains($0) }
    case (7, 2):
      return env("equation").contains {
        has(#"v=\\(?:d|t)?frac(?:\{d\}|d)(?:\{t\}|t)"#, $0.filter { !$0.isWhitespace })
      }
    case (7, 3):
      return has(#"(?i:See)~\\cite\s*\{motion\}\."#)
        && env("thebibliography").contains { has(#"\\bibitem\s*\{motion\}\s*\S+"#, $0) }
    default: return false
    }
  }
}
func rewriteIssue(day: Int, step: Int, source: String) -> String? {
  let file = WrittenFile(source)
  if let problem = file.setupIssue(day, step) { return problem }
  for n in warmOrder(day, step) where !file.meets(day, n) {
    if day == 0 && n >= 2 && source.contains("\\ %") {
      return "The backslash needs to touch the percent sign."
    }
    if n < step { return "Still needed from step \(n+1) — " + recallGoals[day][n] + "." }
    return drills[day][n].tip
  }
  return nil
}
struct WarmProgress: Codable {
  var accepted = [String]()
  var draft = ""
  var finished: Bool { accepted.count == 4 }
  static func load(_ day: Int) -> Self {
    for version in [2, 1] {
      if let d = prefs.data(forKey: "warm.v\(version).\(day)"),
        let p = try? JSONDecoder().decode(Self.self, from: d)
      {
        if version == 2 { return p }
        return Self(accepted: [], draft: p.draft)
      }
    }
    return Self()
  }
  func save(_ day: Int) { prefs.set(try? JSONEncoder().encode(self), forKey: "warm.v2.\(day)") }
}
struct WarmupView: View {
  let day: Int
  let leave: () -> Void
  let summary: () -> Void
  @State var progress = WarmProgress()
  @State var step = 0
  @State var pdf: Data?
  @State var status = ""
  @State var checking = false
  @State var pending = UUID()
  @State var focus = true
  @State var retry = false
  @State var review = false
  var drill: Drill { drills[day][step] }
  var passed: Bool { step < progress.accepted.count }
  func check() {
    guard !checking else { return }
    let input = progress.draft
    if !passed, let issue = rewriteIssue(day: day, step: step, source: input) {
      status = issue
      return
    }
    let parts = passed ? Array(progress.accepted.prefix(step + 1)) : progress.accepted + [input]
    let source = parts[step]
    let id = UUID()
    pending = id
    checking = true
    status = ""
    DispatchQueue.global(qos: .userInitiated).async {
      let result = compile(source)
      DispatchQueue.main.async {
        guard id == pending else { return }
        checking = false
        if result.pdf != nil && result.message.isEmpty {
          if !passed {
            progress.accepted = parts
            progress.draft = ""
            progress.save(day)
          }
          pdf = result.pdf
        } else {
          status = result.message + " " + warmSetup(day, step)
        }
      }
    }
  }
  func move(_ n: Int) {
    step = n
    pending = UUID()
    status = ""
    checking = false
    pdf = nil
    focus = day != 6
    if passed { check() }
  }
  var lesson: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 13) {
        Text(drill.tag).font(.headline).foregroundStyle(teal)
        Text(drill.why).font(.system(size: 16)).lineSpacing(3)
        VStack(alignment: .leading, spacing: 8) {
          Text("EXAMPLE").font(.caption.bold()).tracking(1).foregroundStyle(teal)
          Text(verbatim: drill.sample).font(.system(size: 14, design: .monospaced)).lineSpacing(3)
        }.padding(13).frame(maxWidth: .infinity, alignment: .leading).background(
          teal.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
        Text(step == 0 ? "Write the first page" : "Add this to your rewrite").font(.headline)
          .foregroundStyle(teal)
        Text(drill.task).font(.system(size: 16, weight: .medium)).lineSpacing(3)
        if !passed {
          DisclosureGroup("Required skills") {
            ForEach(warmOrder(day, step), id: \.self) { i in
              Text("• " + recallGoals[day][i]).frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 2)
            }
          }
          Button("Hint") { status = drill.tip }.buttonStyle(Action())
        } else {
          Text(verbatim: progress.accepted[step]).font(.system(size: 14, design: .monospaced))
            .foregroundStyle(.white).frame(maxWidth: .infinity, alignment: .leading).padding(13)
            .background(ink, in: RoundedRectangle(cornerRadius: 10))
        }
      }.frame(maxWidth: .infinity, alignment: .leading).textSelection(.enabled).padding(
        .trailing, 6)
    }.id(step)
  }
  var workspace: some View {
    VStack(alignment: .leading, spacing: 10) {
      if passed {
        HStack {
          Label("Your page", systemImage: "doc.richtext").bold()
          Spacer()
          Picker("", selection: $focus) {
            Text("Focus").tag(true)
            Text("Page").tag(false)
          }.labelsHidden().pickerStyle(.segmented).frame(width: 130)
        }
        if let pdf {
          Preview(data: pdf, focus: focus).id(focus).clipShape(RoundedRectangle(cornerRadius: 10))
        } else if checking {
          ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
          Button("Rebuild preview") { check() }.buttonStyle(Action())
          Spacer()
        }
      } else {
        Text(step == 0 ? "Write the full file" : "Rewrite the full file from scratch").font(
          .headline)
        Text(
          warmSetup(day, step)
            + (step == 0
              ? "Include today’s first task in the body."
              : "Retype your packages and earlier body content. Include the new task.")
        ).fixedSize(horizontal: false, vertical: true)
        DisclosureGroup("Show file structure") {
          Text(
            verbatim:
              "\\documentclass{article}\n% Package lines go here\n\\begin{document}\n% Write the full body here\n\\end{document}"
          ).font(.system(size: 13, design: .monospaced)).frame(
            maxWidth: .infinity, alignment: .leading)
        }.id(step)
        CodeBox(
          value: Binding(
            get: { progress.draft },
            set: { v in
              progress.draft = v
              progress.save(day)
              status = ""
              pending = UUID()
              checking = false
            }), edit: true
        ).id(step).clipShape(RoundedRectangle(cornerRadius: 12)).frame(minHeight: 125)
        if step > 0 {
          Menu("Review earlier steps") {
            ForEach(0..<step, id: \.self) { i in
              Button("Step \(i+1)   ·   " + drills[day][i].tag) { move(i) }
            }
          }.fixedSize()
        }
      }
    }.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
  }
  var body: some View {
    VStack(alignment: .leading, spacing: 15) {
      HStack {
        Text("DAY \(day+1)   /   WARM-UP").tracking(1).font(.headline).foregroundStyle(teal)
        Spacer()
        Button("Day summary") { summary() }.buttonStyle(Action())
        Button("Go to slides") { leave() }.buttonStyle(Action())
      }
      Text(warmNames[day]).font(.system(size: 30, weight: .medium, design: .serif))
      HStack {
        Text("Step \(step+1) of 4").bold()
        ProgressView(value: Double(progress.accepted.count), total: 4).frame(width: 140).tint(teal)
        Spacer()
        Text("Full-document practice  ·  Untimed").foregroundStyle(.secondary)
      }
      Divider()
      HStack(alignment: .top, spacing: 22) {
        lesson.frame(maxWidth: .infinity)
        workspace
      }
      if !status.isEmpty {
        ScrollView {
          Text(status).foregroundStyle(teal).font(.system(size: 15)).frame(
            maxWidth: .infinity, alignment: .leading)
        }.frame(height: 53)
      }
      HStack {
        Button("← Back") { move(step - 1) }.buttonStyle(Action()).disabled(step == 0)
        Spacer()
        if passed {
          Button("Rewrite") { review = true }.buttonStyle(Action())
          if step < 3 {
            Label("File complete", systemImage: "checkmark.circle.fill").foregroundStyle(teal)
            Button("Next rewrite →") { move(step + 1) }.buttonStyle(Action(primary: true))
          } else {
            Button("Repeat warm-up") { retry = true }.buttonStyle(Action())
            Button("Continue to slides →") { leave() }.buttonStyle(Action(primary: true))
          }
        } else {
          Text("Autosaved").foregroundStyle(.secondary)
          Button(checking ? "Checking…" : "Check full file") { check() }.keyboardShortcut(
            .return, modifiers: .command
          ).buttonStyle(Action(primary: true)).disabled(checking)
        }
      }
    }.onAppear {
      progress = WarmProgress.load(day)
      move(min(3, progress.accepted.count))
    }
    .onDisappear { pending = UUID() }
    .sheet(isPresented: $review) {
      RewriteReview(
        name: "Warm-up review • Step \(step+1)",
        instruction: warmSetup(day, step) + "Include "
          + warmOrder(day, step).map { recallGoals[day][$0] }.joined(separator: ", ") + "."
      ) { source in
        rewriteIssue(day: day, step: step, source: source)
      }
    }
    .alert("Start this warm-up again?", isPresented: $retry) {
      Button("Cancel", role: .cancel) {}
      Button("Repeat") {
        progress = WarmProgress()
        progress.save(day)
        move(0)
      }
    } message: {
      Text(
        "This replaces just this warm-up. Your slides, practice drafts and exam scores stay saved.")
    }
  }
}
