import PDFKit
import SwiftUI

let ink = Color(red: 0.06, green: 0.20, blue: 0.21)
let teal = Color(red: 0.02, green: 0.40, blue: 0.36)
let paper = Color(red: 0.977, green: 0.971, blue: 0.948)
let mint = Color(red: 0.65, green: 0.89, blue: 0.80)
let days = [
  "First steps", "Document structure", "Math essentials", "Advanced math", "Tables & figures",
  "Custom commands", "Sources & debugging", "Final projects",
]
let symbols = [
  "doc.text", "list.number", "function", "sum", "tablecells", "curlybraces", "books.vertical",
  "graduationcap",
]
let prefs = UserDefaults.standard
struct Preview: View {
  let data: Data
  let focus: Bool
  var body: some View {
    GeometryReader { geo in
      ScrollView([.vertical, .horizontal]) {
        if let doc = PDFDocument(data: data) {
          VStack(spacing: 9) {
            ForEach(0..<doc.pageCount, id: \.self) { i in
              if let page = doc.page(at: i) {
                Sheet(page: page, focus: focus, width: geo.size.width)
              }
            }
          }
        }
      }
    }
  }
  struct Sheet: View {
    let page: PDFPage
    let focus: Bool
    let width: CGFloat
    var body: some View {
      let bounds = page.bounds(for: .mediaBox)
      let region = focus ? crop(bounds) : bounds
      let w = max(width, focus ? min(region.width * 1.4, width * 1.7) : width)
      let scale = w / region.width
      Image(nsImage: render(region)).resizable().frame(width: w, height: region.height * scale)
    }
    func render(_ region: CGRect) -> NSImage {
      let factor = min(2.5, 2500 / max(region.width, region.height))
      let c = CGContext(
        data: nil, width: max(1, Int(region.width * factor)),
        height: max(1, Int(region.height * factor)), bitsPerComponent: 8, bytesPerRow: 0,
        space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
      c.scaleBy(x: factor, y: factor)
      c.translateBy(x: -region.minX, y: -region.minY)
      c.setFillColor(gray: 1, alpha: 1)
      c.fill(region)
      if let ref = page.pageRef { c.drawPDFPage(ref) }
      return NSImage(cgImage: c.makeImage()!, size: region.size)
    }
    func crop(_ b: CGRect) -> CGRect {
      let lines = page.selection(for: b)?.selectionsByLine() ?? []
      let rect = lines.map { $0.bounds(for: page) }.filter { $0.midY > b.height * 0.1 }.reduce(
        CGRect.null
      ) { $0.union($1) }
      if rect.isNull { return b }
      let x = max(0, min(rect.minX - 20, (b.width - 260) / 2))
      return CGRect(x: x, y: 0, width: b.width - x * 2, height: min(b.height, rect.maxY + 32))
    }
  }
}
struct CodeBox: NSViewRepresentable {
  @Binding var value: String
  let edit: Bool
  class Delegate: NSObject, NSTextViewDelegate {
    var owner: CodeBox
    init(_ v: CodeBox) { owner = v }
    func textDidChange(_ note: Notification) {
      if let t = note.object as? NSTextView { owner.value = t.string }
    }
  }
  func makeCoordinator() -> Delegate { Delegate(self) }
  func makeNSView(context: Context) -> NSScrollView {
    let scroll = NSTextView.scrollableTextView()
    let t = scroll.documentView as! NSTextView
    t.isRichText = false
    t.allowsUndo = true
    t.isAutomaticQuoteSubstitutionEnabled = false
    t.isAutomaticDashSubstitutionEnabled = false
    t.isAutomaticSpellingCorrectionEnabled = false
    t.isAutomaticTextReplacementEnabled = false
    t.isContinuousSpellCheckingEnabled = false
    t.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
    t.textContainerInset = NSSize(width: 12, height: 14)
    t.backgroundColor = NSColor(ink)
    t.textColor = NSColor(white: 0.98, alpha: 1)
    t.insertionPointColor = .white
    t.delegate = context.coordinator
    t.isEditable = edit
    t.string = value
    scroll.scrollerKnobStyle = .light
    return scroll
  }
  func updateNSView(_ view: NSScrollView, context: Context) {
    context.coordinator.owner = self
    let t = view.documentView as! NSTextView
    if t.string != value { t.string = value }
  }
}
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
struct BuildSlide: View {
  let lessonIndex: Int
  @Binding var saved: [String: String]
  let navigate: (Int) -> Void
  let export: (Data, String) -> Void
  @State var local = 0
  @State var entry = ""
  @State var message = ""
  @State var busy = false
  @State var pdf: Data?
  @State var showPDF = false
  @State var focus = true
  @State var token = UUID()
  var project: Project { Project(day: lessonIndex / 3, values: saved) }
  var number: Int { project.before(lessonIndex) + local }
  var card: Slide { decks[lessonIndex][local] }
  @State var redo = false
  var last: Bool { local == decks[lessonIndex].count - 1 }
  var accepted: Bool { saved[project.key(number)] != nil && !redo }
  var draftKey: String { "slides.full.draft." + project.key(number) }
  var code: String { entry }
  func enter(_ target: Int) {
    token = UUID()
    busy = false
    pdf = nil
    showPDF = false
    message = ""
    focus = true
    local = target
    let p = project
    let n = p.before(lessonIndex) + target
    let k = p.key(n)
    let unfinished = prefs.string(forKey: "slides.full.draft." + k)
    redo = unfinished != nil && saved[k] != nil
    entry = unfinished ?? saved[k] ?? ""
    prefs.set(target, forKey: "slide.position.\(lessonIndex)")
  }
  func record() {
    saved[project.key(number)] = entry
    prefs.set(saved, forKey: "slides.full.saved")
    prefs.removeObject(forKey: draftKey)
    redo = false
  }
  func verify() {
    guard !busy else { return }
    let text = entry
    let id = UUID()
    let p = project
    let n = number
    busy = true
    token = id
    message = ""
    DispatchQueue.global(qos: .userInitiated).async {
      let result: Outcome
      if let issue = p.validate(n, text) {
        result = Outcome(message: issue)
      } else {
        result = compile(text)
      }
      DispatchQueue.main.async {
        guard id == token else { return }
        busy = false
        if let data = result.pdf, result.message.isEmpty {
          pdf = data
          if !accepted { record() }
          message = "File checked. The next exercise starts blank."
        } else {
          message = result.message
        }
      }
    }
  }
  func moveForward() {
    if last { if lessonIndex < 23 { navigate(lessonIndex + 1) } } else { enter(local + 1) }
  }
  @State var comparisonsRead = false
  var teaching: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 15) {
        if card.title == "Split a formula into cases" && !comparisonsRead {
          Text("Does 5 count?").font(.system(size: 24, weight: .semibold, design: .serif))
          Text(
            "A comparison tells you which values qualify. The little bar under the sign means equality counts too."
          ).font(.system(size: 16))
          Text("Greater than").bold().foregroundStyle(teal)
          Text(verbatim: "x > 5   means above 5.  5 is out.\nx ≥ 5   means 5 or above.  5 is in.")
            .lineSpacing(4)
          Text(
            verbatim:
              "In math mode, type x \\ge 5 for x ≥ 5. The letters g and e stand for greater and equal."
          )
          Text("Less than").bold().foregroundStyle(teal)
          Text(verbatim: "x < 5   means below 5.  5 is out.\nx ≤ 5   means 5 or below.  5 is in.")
            .lineSpacing(4)
          Text(verbatim: "Type x \\le 5 for x ≤ 5. The letters l and e stand for less and equal.")
          Text("When two rules meet at a number, include that number in just one rule.").bold()
          Button("Show how cases use this →") { comparisonsRead = true }.buttonStyle(
            Action(primary: true))
        } else {
          if card.title == "Split a formula into cases" {
            Button("Review ≥ and ≤") { comparisonsRead = false }.buttonStyle(Action())
          }
          Text(card.title).font(.system(size: 24, weight: .semibold, design: .serif))
          Text(
            "Write a complete article from scratch. Include the earlier skills from today and the new one below. Use a short sentence if this step only changes the setup."
          ).font(.system(size: 14, weight: .medium)).foregroundStyle(teal)
          Text(card.why).font(.system(size: 16)).lineSpacing(3)
          VStack(alignment: .leading, spacing: 8) {
            Text("EXAMPLE").font(.system(size: 11, weight: .bold)).tracking(1.2).foregroundStyle(
              teal)
            Text(verbatim: card.example).font(.system(size: 14, design: .monospaced)).lineSpacing(3)
          }.frame(maxWidth: .infinity, alignment: .leading).padding(13).background(
            teal.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
          Label("Your turn", systemImage: "pencil").foregroundStyle(teal).font(.headline)
          if !card.starter.isEmpty {
            Text("Repair this example in your own file").bold()
            Text(verbatim: card.starter).font(.system(.body, design: .monospaced))
          }
          Text(card.task).font(.system(size: 16, weight: .medium)).lineSpacing(3)
          DisclosureGroup("Today’s required skills") {
            ForEach(project.requirements(number), id: \.self) { i in
              Text("• " + project.cards[i].title).frame(maxWidth: .infinity, alignment: .leading)
            }
          }
        }
      }.textSelection(.enabled).frame(maxWidth: .infinity, alignment: .leading).padding(
        .trailing, 8)
    }.id("\(number)-\(comparisonsRead)")
  }
  var file: some View {
    CodeBox(
      value: Binding(
        get: { entry },
        set: { v in
          entry = v
          prefs.set(v, forKey: draftKey)
          message = ""
          pdf = nil
          token = UUID()
          busy = false
        }), edit: !accepted
    ).id("\(number)-\(accepted)")
  }
  var workspace: some View {
    VStack(spacing: 0) {
      HStack {
        Text("Day-\(project.day+1).tex").font(
          .system(size: 13, weight: .medium, design: .monospaced)
        ).foregroundStyle(mint)
        Spacer()
        if pdf != nil {
          Button(showPDF ? "Code" : "View PDF") { showPDF.toggle() }.buttonStyle(.plain)
            .foregroundStyle(.white).font(.system(size: 13, weight: .semibold))
        } else if accepted {
          Button("Build PDF") { verify() }.buttonStyle(.plain).foregroundStyle(.white).disabled(
            busy)
        }
        Menu("Export") {
          Button("Source (.tex)") { export(Data(code.utf8), "tex") }
          Button("Page (.pdf)") { if let pdf { export(pdf, "pdf") } }.disabled(pdf == nil)
        }.fixedSize().controlSize(.small)
      }.padding(.horizontal, 12).frame(height: 40).environment(\.colorScheme, .dark)
      Divider()
      if showPDF, let pdf {
        VStack(spacing: 0) {
          Picker("", selection: $focus) {
            Text("Focus").tag(true)
            Text("Page").tag(false)
          }.pickerStyle(.segmented).labelsHidden().frame(width: 140).padding(6)
          Preview(data: pdf, focus: focus).id(focus)
        }.background(.white)
      } else {
        file
      }
    }.background(ink).clipShape(RoundedRectangle(cornerRadius: 13))
  }
  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      HStack {
        Text("Slide \(number+1) of \(project.count)").font(.headline).foregroundStyle(teal)
        ProgressView(value: Double(project.reached), total: Double(project.count)).tint(teal).frame(
          maxWidth: 145)
        Spacer()
        Text(accepted ? "Saved file" : "Rewrite the complete file").foregroundStyle(.secondary)
      }
      HStack(alignment: .top, spacing: 18) {
        teaching.frame(maxWidth: .infinity, maxHeight: .infinity)
        workspace.frame(maxWidth: .infinity, maxHeight: .infinity)
      }
      if !message.isEmpty {
        Text(message).font(.system(size: 14)).foregroundStyle(
          accepted ? teal : Color(red: 0.62, green: 0.24, blue: 0.09)
        ).lineLimit(3).textSelection(.enabled)
      }
      HStack {
        Button("← Back") {
          if local > 0 {
            enter(local - 1)
          } else if lessonIndex % 3 > 0 {
            navigate(lessonIndex - 1)
          }
        }.buttonStyle(Action()).disabled(number == 0)
        Spacer()
        if accepted {
          Button("Rewrite") {
            redo = true
            entry = ""
            prefs.set("", forKey: draftKey)
            pdf = nil
            showPDF = false
            message = ""
            token = UUID()
            busy = false
          }.buttonStyle(Action())
          if last && lessonIndex == 23 {
            Text("Course complete").bold()
          } else {
            Button(last ? (lessonIndex % 3 == 2 ? "Next day →" : "Next lesson →") : "Next slide →")
            { moveForward() }.buttonStyle(Action(primary: true))
          }
        } else {
          Button(busy ? "Checking…" : "Check this step") { verify() }.buttonStyle(
            Action(primary: true)
          ).keyboardShortcut(.return, modifiers: .command).disabled(busy)
        }
      }
    }.onAppear {
      let available = max(0, project.reached - project.before(lessonIndex))
      enter(
        min(
          available, decks[lessonIndex].count - 1,
          prefs.integer(forKey: "slide.position.\(lessonIndex)")))
    }.onDisappear { token = UUID() }
  }
}

func savedFiles() -> [String: String] {
  var files = prefs.dictionary(forKey: "slides.full.saved") as? [String: String] ?? [:]
  let old = prefs.dictionary(forKey: "slide.saved") as? [String: String] ?? [:]
  for d in 0..<8 {
    let p = Project(day: d, values: old)
    for i in 0..<p.reached where files[p.key(i)] == nil {
      files[p.key(i)] = p.source(i, old[p.key(i)]!)
    }
  }
  return files
}
struct Studio: View {
  @State var warming = false
  func startDay(_ d: Int) {
    load(firstOpen(d))
    warming = !WarmProgress.load(d).finished
  }
  func nextSlide(_ n: Int) {
    if n / 3 > day { startDay(n / 3) } else { load(n) }
  }
  @State private var summary = false
  @State var practiceReview = false
  @State var legacy = false
  func saveReference() {
    let file = Bundle.main.resourceURL!.appendingPathComponent("Inkstone-Daily-Summaries.pdf")
    let panel = NSSavePanel()
    panel.nameFieldStringValue = file.lastPathComponent
    panel.begin { result in
      if result == .OK, let target = panel.url {
        do { try Data(contentsOf: file).write(to: target, options: .atomic) } catch {
          NSAlert(error: error).runModal()
        }
      }
    }
  }
  @State var exam = false
  @State var saved = savedFiles()
  func unlocked(_ n: Int) -> Bool {
    let p = Project(day: n / 3, values: saved)
    return p.reached >= p.before(n)
  }
  func complete(_ n: Int) -> Bool {
    let p = Project(day: n / 3, values: saved)
    return p.reached >= p.before(n) + decks[n].count
  }
  func firstOpen(_ d: Int) -> Int {
    (d * 3..<d * 3 + 3).first { !complete($0) } ?? d * 3
  }

  @AppStorage("slidesIndex") var index = 0
  @State var practice = false
  @AppStorage("done") var done = 0
  @State var draft = ""
  @State var pdf: Data?
  @State var status = ""
  @State var busy = false
  @State var success = false
  @State var hint = false
  @State var token = UUID()
  @State var reset = false
  @State var about = false
  @State var focus = true
  var day: Int { index / 3 }
  var lesson: Lesson { lessons[index] }
  var key: String { "rewrite.work.\(index).\(step)" }
  var source: String { practice ? draft : lesson.example }
  func passed(_ n: Int) -> Bool { done & (1 << n) != 0 }
  func load(_ requested: Int, _ exercise: Bool = false) {
    exam = false
    warming = false
    let n = !exercise && !unlocked(requested) ? firstOpen(requested / 3) : requested
    reference = n
    showGuide = true
    fullTask = false
    step = min(max(0, prefs.integer(forKey: "step\(n)")), lessons[n].steps.count - 1)
    index = n
    practice = exercise
    focus = n != 13
    draft = prefs.string(forKey: key) ?? ""
    token = UUID()
    pdf = nil
    status = ""
    busy = false
    success = false
    hint = false

  }
  func run(_ assess: Bool = true) {
    let code = source
    let id = UUID()
    if let issue = WrittenFile(code).error {
      status = issue
      return
    }
    token = id
    busy = true
    success = false
    status = ""
    pdf = nil
    DispatchQueue.global(qos: .userInitiated).async {
      let result = compile(code)
      DispatchQueue.main.async {
        guard token == id else { return }
        busy = false
        pdf = result.pdf
        status = result.message
        if practice && !assess && pdf != nil { showGuide = false }
        if practice && assess && status.isEmpty && pdf != nil {
          if let reason = WrittenFile(code).extraIssue(index, code) {
            status = reason
          } else {
            success = true
            showGuide = false
            done |= 1 << index
            status =
              done.nonzeroBitCount == 24
              ? "All 24 checks passed. Review your final PDF and export both files."
              : "Structure check passed. Review the PDF and compare it with the task."
          }
        }
      }
    }
  }
  func save(_ data: Data, _ ext: String) {
    let panel = NSSavePanel()
    panel.nameFieldStringValue = "Dec-\(day+22)-\(index%3+1)." + ext
    if panel.runModal() == .OK, let u = panel.url {
      do { try data.write(to: u, options: .atomic) } catch { NSAlert(error: error).runModal() }
    }
  }
  var sidebar: some View {
    VStack(alignment: .leading, spacing: 0) {
      HStack {
        Image(systemName: "textformat").font(.title).foregroundStyle(mint)
        Text("Inkstone").font(.system(size: 27, weight: .medium, design: .serif))
      }.padding(.bottom, 6)
      Text("LaTeX   /   Dec 22–29, 2026").foregroundStyle(mint).font(
        .system(size: 13, weight: .medium))
      HStack {
        Text("Slides complete")
        Spacer()
        Text("\(saved.count) / \(decks.flatMap{$0}.count)").monospacedDigit()
      }.padding(.top, 26)
      ProgressView(value: Double(saved.count), total: Double(decks.flatMap { $0 }.count)).tint(mint)
        .padding(.vertical, 10)
      ScrollView {
        VStack(spacing: 5) {
          ForEach(0..<8, id: \.self) { d in
            Button {
              startDay(d)
            } label: {
              HStack(spacing: 12) {
                Image(systemName: symbols[d]).font(.system(size: 17)).frame(width: 23)
                VStack(alignment: .leading, spacing: 4) {
                  Text("DEC \(22+d)").font(.system(size: 10, weight: .bold)).tracking(1)
                    .foregroundStyle(mint)
                  Text(days[d]).font(.system(size: 14, weight: .medium))
                }
                Spacer(minLength: 0)
                if (0..<3).allSatisfy({ complete(d * 3 + $0) }) {
                  Image(systemName: "checkmark.circle.fill").foregroundStyle(mint)
                }
              }.padding(.horizontal, 10).frame(height: 57).background(
                day == d ? Color.white.opacity(0.15) : .clear,
                in: RoundedRectangle(cornerRadius: 10)
              ).contentShape(Rectangle())
            }.buttonStyle(.plain)
          }
        }
      }.padding(.top, 10)
      Button {
        about = true
      } label: {
        Label("Study guide & resources", systemImage: "book")
      }.buttonStyle(.plain).padding(.top, 14)
    }.padding(.horizontal, 16).padding(.top, 35).padding(.bottom, 22).frame(width: 246)
      .foregroundStyle(.white).background(ink.ignoresSafeArea())
  }
  var top: some View {
    VStack(alignment: .leading, spacing: 13) {
      HStack {
        Text("DAY 0\(day+1)    /    DECEMBER \(22+day)").tracking(1.4).font(
          .system(size: 12, weight: .bold)
        ).foregroundStyle(teal)
        Spacer()
        Button {
          warming = true
        } label: {
          Label("Warm-up", systemImage: "pencil")
        }.buttonStyle(Action())
        Button {
          summary = true
        } label: {
          Label("Day summary", systemImage: "book.closed")
        }.buttonStyle(Action())
        Button {
          exam = true
        } label: {
          Label("Day \(day+1) exam", systemImage: "checklist")
        }.buttonStyle(Action(primary: true))
      }
      HStack(spacing: 10) {
        ForEach(0..<3, id: \.self) { j in
          let n = day * 3 + j
          Button {
            load(n, practice)
          } label: {
            HStack(spacing: 6) {
              Image(
                systemName: (practice ? passed(n) : complete(n))
                  ? "checkmark.circle.fill" : (!practice && !unlocked(n) ? "lock" : "\(j+1).circle")
              )
              Text(lessons[n].name).lineLimit(2).multilineTextAlignment(.leading)
              Spacer(minLength: 0)
            }.font(.system(size: 13, weight: .medium)).foregroundStyle(
              n == index ? teal : ink.opacity(0.74)
            ).frame(maxWidth: .infinity, minHeight: 33, alignment: .leading)
              .padding(.bottom, 6).overlay(alignment: .bottom) {
                Rectangle().fill(n == index ? teal : ink.opacity(0.12)).frame(
                  height: n == index ? 3 : 1)
              }
          }.buttonStyle(.plain).disabled(!practice && !unlocked(n)).help(
            !practice && !unlocked(n)
              ? "Complete the previous slides to build this part of your file." : lessons[n].name)
        }
      }
      HStack {
        Text(lesson.name).font(.system(size: 31, weight: .medium, design: .serif))
          .minimumScaleFactor(0.7).lineLimit(1)
        Spacer()
        Picker("", selection: Binding(get: { practice }, set: { load(index, $0) })) {
          Text("Slides").tag(false)
          Text("Extra practice").tag(true)
        }.labelsHidden().pickerStyle(.segmented).frame(width: 210)
      }
    }
  }
  @State var step = 0
  @State var reference = 0
  @State var showGuide = true
  @State var fullTask = false
  func moveStep(_ next: Int) {
    step = next
    fullTask = false
    hint = false
    token = UUID()
    pdf = nil
    busy = false
    success = false
    status = ""
    draft = prefs.string(forKey: "rewrite.work.\(index).\(next)") ?? ""
    prefs.set(next, forKey: "step\(index)")
  }
  var coach: some View {
    VStack(alignment: .leading, spacing: 9) {
      HStack(spacing: 12) {
        Text("Step \(step+1) of \(lesson.steps.count)").bold().foregroundStyle(teal)
        Button("Back") { moveStep(step - 1) }.disabled(step == 0)
        if step < lesson.steps.count - 1 {
          Button("Next rewrite →") { moveStep(step + 1) }
        }
        Spacer()
        Button(fullTask ? "One step at a time" : "Full task") {
          fullTask.toggle()
          hint = false
        }
      }
      ScrollView {
        VStack(alignment: .leading, spacing: 5) {
          Text("Retype setup and steps 1–\(step+1). Check task grades the entire exercise.")
            .foregroundStyle(teal)
          Text(fullTask ? lesson.task : lesson.steps[step]).font(.system(size: 16, weight: .medium))
            .lineSpacing(2)
          if hint { Text(lesson.hint).foregroundStyle(teal).font(.system(size: 14)) }
        }.frame(maxWidth: .infinity, alignment: .leading).textSelection(.enabled)
      }.id("\(index)-\(step)-\(fullTask)").frame(height: hint || fullTask ? 102 : 76)
    }
  }
  var guide: some View {
    VStack(alignment: .leading, spacing: 0) {
      HStack {
        Menu {
          ForEach(0..<8, id: \.self) { d in
            Section("Day \(d+1) • " + days[d]) {
              ForEach(d * 3..<d * 3 + 3, id: \.self) { n in
                Button(lessons[n].name) { reference = n }
              }
            }
          }
        } label: {
          Text(lessons[reference].name).lineLimit(1)
        }
        if reference != index { Button("This lesson") { reference = index } }
      }.padding(10)
      ScrollView {
        VStack(alignment: .leading, spacing: 12) {
          if reference == 20 {
            Text("Broken sample • retype your correction").bold()
            Text(verbatim: lessons[reference].start).font(.system(size: 13, design: .monospaced))
          }
          Text(lessons[reference].example).font(.system(size: 14, design: .monospaced)).lineSpacing(
            3
          ).fixedSize(horizontal: false, vertical: true).frame(
            maxWidth: .infinity, alignment: .leading
          ).padding(12).background(teal.opacity(0.07), in: RoundedRectangle(cornerRadius: 8))
          Text("How it works").font(.headline).foregroundStyle(teal)
          ForEach(
            Array(lessons[reference].why.components(separatedBy: "\n").enumerated()), id: \.offset
          ) { i, line in
            Text(line).font(.system(size: 14)).lineSpacing(2).fixedSize(
              horizontal: false, vertical: true)
          }
        }.textSelection(.enabled).padding(.horizontal, 12).padding(.bottom, 16)
      }.id(reference)
    }.frame(maxWidth: .infinity, maxHeight: .infinity)
  }
  var panels: some View {
    HStack(spacing: 14) {
      VStack(spacing: 0) {
        HStack {
          Text(practice ? "main.tex" : "Example.tex").font(.system(.body, design: .monospaced))
          Spacer()
          if practice {
            if prefs.string(forKey: "work\(index)") != nil {
              Button("Older draft") { legacy = true }.buttonStyle(.plain)
            }
            Button("Clear") { reset = true }.buttonStyle(.plain)
          } else {
            Text("Read only").font(.caption)
          }
        }.padding(.horizontal, 16).frame(height: 38).foregroundStyle(mint).background(ink)
        Divider()
        CodeBox(
          value: practice
            ? Binding(
              get: { draft },
              set: { s in
                draft = s
                prefs.set(s, forKey: key)
                token = UUID()
                busy = false
                pdf = nil
                success = false
                status = ""
              }) : .constant(lesson.example), edit: practice
        ).id(key)
      }.frame(maxWidth: .infinity).clipShape(RoundedRectangle(cornerRadius: 12))
      VStack(spacing: 0) {
        HStack {
          if practice {
            Picker("", selection: $showGuide) {
              Text("Guide").tag(true)
              Text("PDF").tag(false)
            }.labelsHidden().pickerStyle(.segmented).frame(width: 125)
          } else {
            Label("PDF", systemImage: "doc.richtext")
          }
          Spacer()
          if !practice || !showGuide {
            Picker("", selection: $focus) {
              Text("Focus").tag(true)
              Text("Page").tag(false)
            }.labelsHidden().pickerStyle(.segmented).frame(width: 109)
          }
          Menu("Export") {
            Button("LaTeX source (.tex)") { save(Data(source.utf8), "tex") }
            Button("Document (.pdf)") { if let pdf { save(pdf, "pdf") } }.disabled(pdf == nil)
          }.fixedSize()
        }.padding(.horizontal, 14).frame(height: 38)
        Divider()
        if practice && showGuide {
          guide
        } else if let pdf {
          Preview(data: pdf, focus: focus).id(focus)
        } else if busy {
          ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
          Label("Compile to see your page", systemImage: "doc.text.magnifyingglass")
            .foregroundStyle(.secondary).frame(maxWidth: .infinity, maxHeight: .infinity)
        }
      }.frame(maxWidth: .infinity).background(.white, in: RoundedRectangle(cornerRadius: 12))
        .clipShape(RoundedRectangle(cornerRadius: 12)).overlay(
          RoundedRectangle(cornerRadius: 12).stroke(ink.opacity(0.12)))
    }.frame(minHeight: 200, maxHeight: .infinity)
  }
  var footer: some View {
    VStack(spacing: 10) {
      if !status.isEmpty {
        ScrollView {
          Text(status).frame(maxWidth: .infinity, alignment: .leading).textSelection(.enabled)
        }.frame(height: 42).foregroundStyle(
          success ? teal : Color(red: 0.62, green: 0.24, blue: 0.09))
      }
      HStack {
        if practice {
          Button("Rewrite") { practiceReview = true }.buttonStyle(Action())
          Button(hint ? "Hide hint" : "Show hint") { hint.toggle() }.buttonStyle(Action())
          Spacer()
          Button("Preview only") { run(false) }.buttonStyle(Action()).disabled(busy)
          Button("Check task") { run() }.keyboardShortcut(.return, modifiers: .command).buttonStyle(
            Action(primary: !success)
          ).disabled(busy)
          if success && index < 23 {
            Button("Next lesson →") { load(index + 1) }.buttonStyle(Action(primary: true))
          }
        } else {
          Button {
            summary = true
          } label: {
            Label("Day summary", systemImage: "book.closed")
          }.buttonStyle(Action())
          Button {
            exam = true
          } label: {
            Label("Day \(day+1) exam", systemImage: "checklist")
          }.buttonStyle(Action(primary: true))
          Spacer()

        }
      }
    }
  }
  var body: some View {
    HStack(spacing: 0) {
      sidebar
      VStack(alignment: .leading, spacing: 16) {
        if warming {
          WarmupView(day: day, leave: { warming = false }, summary: { summary = true }).id(day)
        } else if exam {
          ExamView(day: day, leave: { exam = false }).id(day)
        } else {
          top
          if practice {
            coach
            panels
            footer
          } else {
            BuildSlide(lessonIndex: index, saved: $saved, navigate: nextSlide, export: save).id(
              index)
          }
        }
      }.padding(.horizontal, 30).padding(.vertical, 23)
    }.background(paper).foregroundStyle(ink).preferredColorScheme(.light).frame(
      minWidth: 1030, minHeight: 720
    )
    .onAppear {
      load(index, false)
      warming = !WarmProgress.load(day).finished
    }
    .alert("Clear this draft and start from scratch?", isPresented: $reset) {
      Button("Cancel", role: .cancel) {}
      Button("Reset draft", role: .destructive) {
        prefs.removeObject(forKey: key)
        moveStep(step)
      }
    }
    .sheet(isPresented: $summary) { SummaryView(day: day, savePDF: saveReference) }
    .sheet(isPresented: $practiceReview) {
      RewriteReview(name: lesson.name, instruction: lesson.task) { source in
        WrittenFile(source).extraIssue(index, source)
      }
    }
    .sheet(isPresented: $legacy) {
      VStack {
        Text("Earlier draft • Read only").font(.title2)
        CodeBox(value: .constant(prefs.string(forKey: "work\(index)") ?? ""), edit: false)
        Button("Done") { legacy = false }
      }.padding(20).frame(width: 600, height: 440)
    }
    .sheet(isPresented: $about) {
      VStack(alignment: .leading, spacing: 16) {
        Text("Your eight-day plan").font(.largeTitle)
        Text(
          "Rewrite the entire file in each of four warm-up rounds. Only the current unfinished draft resumes automatically. Each new coding task starts blank. Write the class, packages, document boundaries and body. Check saves your version. Move forward when you are ready."
        )
        Text(
          "Back shows earlier versions. Once the document has printable content, use View PDF or Build PDF. Export saves this slide’s version. Extra practice keeps your previous independent drafts separate."
        )
        Text(
          "In Extra practice, each step has its own blank editor. Retype prior steps and add the next skill. Preview only builds a PDF without grading. Check task (⌘ Return) checks the whole exercise. Drafts save automatically on this Mac. Checks use local rules and compilation. Some equivalent forms may need manual review. Review the meaning, math and layout yourself."
        )
        Text(
          "The local pdfLaTeX compiler runs twice. Use your own trusted code. Each build starts in an empty folder, so external images and bibliography files are unavailable. Use LaTeX commands for math symbols."
        )
        Text("Optional reading • opens in your browser").font(.headline)
        Link(
          "LearnLaTeX • course and extended topics",
          destination: URL(string: "https://www.learnlatex.org/en/")!)
        Link(
          "Overleaf • Learn LaTeX in 30 minutes",
          destination: URL(
            string: "https://www.overleaf.com/learn/latex/Learn_LaTeX_in_30_minutes")!)
        Button("Done") { about = false }.keyboardShortcut(.defaultAction)
      }.padding(30).frame(width: 520).fixedSize(horizontal: false, vertical: true)
    }
  }
}
#if !TESTING
  @main struct Inkstone: App {
    var body: some Scene {
      Window("Inkstone • LaTeX Studio", id: "studio") { Studio() }.defaultSize(
        width: 1200, height: 810
      ).windowResizability(.contentMinSize)
    }
  }
#endif
