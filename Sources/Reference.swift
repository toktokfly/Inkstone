import SwiftUI

struct RefRow: Identifiable {
  let id: Int
  let day: Int
  let group, code, meaning: String
}
struct Handbook {
  var titles = [String](), introductions = [String](), rows = [RefRow]()
  init(_ source: String) {
    var group = ""
    for line in source.split(separator: "\n").map(String.init) {
      let parts = line.split(separator: "|", maxSplits: 1).map(String.init)
      if line.first == "#" {
        titles.append(String(parts[0].dropFirst()))
        introductions.append(parts[1])
      } else if line.first == ":" {
        group = String(line.dropFirst())
      } else {
        rows.append(
          RefRow(
            id: rows.count, day: titles.count - 1, group: group, code: parts[0], meaning: parts[1]))
      }
    }
  }
  func find(day: Int, query: String) -> [RefRow] {
    let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
    return rows.filter { r in
      q.isEmpty
        ? r.day == day
        : [r.code, r.meaning, r.group, titles[r.day]].contains {
          $0.localizedCaseInsensitiveContains(q)
        }
    }
  }
}
let handbook = Handbook(
  try! String(
    contentsOf: Bundle.main.resourceURL!.appendingPathComponent("Summary.txt"), encoding: .utf8))
struct SummaryView: View {
  @Environment(\.dismiss) private var close
  @State var day: Int
  @State private var query = ""
  @State private var copied: Int?
  let savePDF: () -> Void
  var rows: [RefRow] { handbook.find(day: day, query: query) }
  var searching: Bool { !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
  var body: some View {
    VStack(alignment: .leading, spacing: 13) {
      HStack {
        Text("Daily summaries").font(.system(size: 25, weight: .semibold, design: .serif))
        Spacer()
        Button("Save all 8 as PDF") { savePDF() }.buttonStyle(Action())
        Button("Done") { close() }.buttonStyle(Action(primary: true)).keyboardShortcut(
          .cancelAction)
      }
      Picker(
        "",
        selection: Binding(
          get: { day },
          set: {
            day = $0
            query = ""
          })
      ) {
        ForEach(0..<8, id: \.self) { i in Text("Day \(i+1)").tag(i) }
      }.pickerStyle(.segmented).labelsHidden()
      HStack {
        Image(systemName: "magnifyingglass")
        TextField("Search all days by command or purpose", text: $query).textFieldStyle(.plain)
        if !query.isEmpty {
          Button {
            query = ""
          } label: {
            Image(systemName: "xmark.circle.fill")
          }.buttonStyle(.plain)
        }
      }.padding(10).background(.white, in: RoundedRectangle(cornerRadius: 9))
      if !searching {
        Text("Dec \(day+22)   ·   " + handbook.titles[day]).font(.title2.bold())
        Text(handbook.introductions[day]).font(.system(size: 15)).fixedSize(
          horizontal: false, vertical: true)
      } else {
        Text("\(rows.count) matches across all days").bold()
      }
      if rows.isEmpty {
        Text("Try a shorter term such as “list”, “bold” or “fraction”.").padding(.top)
        Spacer()
      } else {
        ScrollView {
          let matches = rows
          LazyVStack(alignment: .leading, spacing: 7) {
            ForEach(matches.indices, id: \.self) { i in
              let r = matches[i]
              if i == 0 || r.group != matches[i - 1].group || r.day != matches[i - 1].day {
                Text((searching ? "Day \(r.day+1)   ·   " : "") + r.group).foregroundStyle(teal)
                  .font(.headline).padding(.top, 7)
              }
              HStack(alignment: .top, spacing: 13) {
                Text(verbatim: r.code).font(.system(size: 14, weight: .medium, design: .monospaced))
                  .frame(width: 260, alignment: .leading).textSelection(.enabled)
                Text(verbatim: r.meaning).font(.system(size: 14)).lineSpacing(2).frame(
                  maxWidth: .infinity, alignment: .leading
                ).textSelection(.enabled)
                if r.code.contains("\\") {
                  Button {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(r.code, forType: .string)
                    copied = r.id
                  } label: {
                    Image(systemName: copied == r.id ? "checkmark" : "doc.on.doc")
                  }.buttonStyle(.plain).foregroundStyle(teal).help("Copy example")
                }
              }.fixedSize(horizontal: false, vertical: true).padding(12).background(
                .white, in: RoundedRectangle(cornerRadius: 9))
            }
          }.padding(.trailing, 6)
        }.id("\(day)" + query)
      }
      Text("The dots (…) mark where your own content goes. Leave them out when you type.")
        .foregroundStyle(.secondary)
    }.padding(23).frame(width: 785, height: 625).foregroundStyle(ink).background(paper)
      .preferredColorScheme(.light)
  }
}
