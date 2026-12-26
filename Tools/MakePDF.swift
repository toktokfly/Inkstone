import AppKit
import PDFKit

@main struct Make {
  static func main() throws {
    let book = Handbook(try String(contentsOfFile: "Summary.txt", encoding: .utf8))
    let url = URL(fileURLWithPath: "Inkstone-Daily-Summaries.pdf")
    var box = CGRect(x: 0, y: 0, width: 612, height: 792)
    let c = CGContext(url as CFURL, mediaBox: &box, nil)!
    let ink = NSColor(red: 0.05, green: 0.19, blue: 0.2, alpha: 1)
    let teal = NSColor(red: 0.02, green: 0.39, blue: 0.35, alpha: 1)
    let soft = NSColor(red: 0.93, green: 0.97, blue: 0.96, alpha: 1)
    let light = NSColor(white: 0.36, alpha: 1)
    let title = NSFont(name: "Georgia-Bold", size: 23) ?? NSFont.boldSystemFont(ofSize: 23)
    let heading = NSFont.boldSystemFont(ofSize: 11)
    let small = NSFont.systemFont(ofSize: 9, weight: .medium)
    func draw(
      _ s: String, _ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ font: NSFont, _ color: NSColor,
      _ show: Bool = true
    ) -> CGFloat {
      let p = NSMutableParagraphStyle()
      p.lineBreakMode = .byWordWrapping
      let a = NSAttributedString(
        string: s, attributes: [.font: font, .foregroundColor: color, .paragraphStyle: p])
      let opts: NSString.DrawingOptions = [.usesLineFragmentOrigin, .usesFontLeading]
      let h = ceil(a.boundingRect(with: NSSize(width: w, height: 1000), options: opts).height) + 1
      if show { a.draw(with: NSRect(x: x, y: y, width: w, height: h), options: opts) }
      return h
    }
    for d in 0..<8 {
      c.beginPDFPage(nil)
      c.saveGState()
      c.translateBy(x: 0, y: 792)
      c.scaleBy(x: 1, y: -1)
      NSGraphicsContext.saveGraphicsState()
      NSGraphicsContext.current = NSGraphicsContext(cgContext: c, flipped: true)
      _ = draw("INKSTONE    /    LaTeX", 33, 25, 290, heading, teal)
      _ = draw("DAY 0\(d+1)    /    DECEMBER \(22+d)", 437, 25, 150, small, teal)
      _ = draw(book.titles[d], 33, 47, 550, title, ink)
      _ = draw(book.introductions[d], 33, 83, 545, .systemFont(ofSize: 11), ink)
      func layout(_ size: CGFloat, _ pad: CGFloat, _ show: Bool) -> CGFloat {
        let mono = NSFont.monospacedSystemFont(ofSize: size - 0.6, weight: .medium)
        let body = NSFont.systemFont(ofSize: size)
        var y: CGFloat = 118
        var g = ""
        for r in book.find(day: d, query: "") {
          if r.group != g {
            g = r.group
            if show {
              soft.setFill()
              NSRect(x: 32, y: y, width: 548, height: 21).fill()
            }
            _ = draw(g, 39, y + 3, 524, heading, teal, show)
            y += 23
          }
          let a = draw(r.code, 39, y + pad, 221, mono, ink, show)
          let b = draw(r.meaning, 271, y + pad, 301, body, ink, show)
          y += max(a, b) + pad * 2
          if show {
            soft.setFill()
            NSRect(x: 33, y: y - 1, width: 546, height: 0.8).fill()
          }
        }
        return y
      }
      var size: CGFloat = 11.5
      while layout(size, 3, false) > 740 { size -= 0.25 }
      var pad: CGFloat = 3
      while layout(size, pad + 0.25, false) < 740 { pad += 0.25 }
      print(d + 1, size, layout(size, pad, true))
      _ = draw(
        "Replace … with your own content. Keep the paired commands around it.", 33, 756, 495, small,
        light)
      _ = draw("\(d+1) / 8", 551, 756, 33, small, teal)
      NSGraphicsContext.restoreGraphicsState()
      c.restoreGState()
      c.endPDFPage()
    }
    c.closePDF()
    let pdf = PDFDocument(url: url)!
    precondition(pdf.pageCount == 8)
    for i in 0..<8 {
      let p = pdf.page(at: i)!
      precondition(p.string!.contains(book.titles[i]))
    }
  }
}
