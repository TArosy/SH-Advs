// ========================================================================
// Reading-Template.typ
// Reusable English close-reading template for Typst.
// ========================================================================

// ---------- Global visual configuration ----------
#let color-importance-I = rgb("#D83A32")
#let color-importance-N = rgb("#1687C9")
#let color-importance-K = rgb("#222222")

#let color-pos-n = rgb("#E87524")
#let color-pos-v = rgb("#D83A32")
#let color-pos-adj = rgb("#329A64")
#let color-pos-adv = rgb("#16A6D2")
#let color-pos-prep = rgb("#873CB0")
#let color-pos-pron = rgb("#A36B36")
#let color-pos-conj = rgb("#687F91")
#let color-pos-other = black

#let color-sentence-marker-bg = rgb("#00EE00")
#let color-sentence-marker-fg = rgb("#D83A32")
#let color-locator = rgb("#1687C9")
#let note-font-size = 9pt
#let note-hanging-indent = 2.5em
#let note-line-leading = 0.5em
#let note-row-gap = 5pt
#let left-marker-offset = 3em
#let right-locator-offset = 4em
#let left-marker-width = 4em

#let reading-header(title) = align(center)[
  #text(font: "Consolas", size: 8.5pt)[#title]
]

#let reading-template(body, title: "Reading Notes") = {
  set page(
    paper: "a4",
    margin: (top: 25mm, bottom: 25mm, left: 19mm, right: 19mm),
    header: reading-header(title),
    header-ascent: 25pt,
    footer: align(center)[
      #context [
        #text(font: "Times New Roman", size: 9.5pt, weight: "bold")[
          #counter(page).display("1 / 1", both: true)
        ]
      ]
    ],
    footer-descent: 12pt,
  )

  set text(
    font: ("Times New Roman", "Microsoft YaHei"),
    size: 9.5pt,
    fill: black,
    lang: "en",
  )
  set par(leading: 1.1em, spacing: 0pt, justify: false)
  set block(spacing: 0pt)
  body
}

// ---------- Auto count all paragraphs ----------
#let count-all-paragraphs(groups) = {
  let sum = 0
  for g in groups {
    sum += g.paragraphs.len()
  }
  sum
}

// ---------- Note data constructor ----------
// Codes:
//   W/P/C/I  -> normal importance (N)
//   IW/IP/IC/II -> important (I)
//   KW/KP/KC/KI -> know-only (K)
// `match` is one string only. Omitted `match` defaults to `term`.
// For multi-POS entries such as "n/v", `cpos` must be supplied to determine color.
#let note(
  code,
  term,
  pos: none,
  cpos: none,
  ipa: none,
  match: none,
  en: none,
  zh: none,
) = {
  let normalized = upper(code)
  let level = if normalized.len() == 1 { "N" } else { normalized.slice(0, 1) }
  let kind = if normalized.len() == 1 { normalized } else { normalized.slice(1) }

  if not (level in ("I", "N", "K")) {
    panic("Invalid importance/type code: " + code)
  }
  if not (kind in ("W", "P", "C", "I")) {
    panic("Invalid note type code: " + code)
  }
  if kind == "W" and pos != none and pos.contains("/") and cpos == none {
    panic("A word with multiple POS values must specify cpos, e.g. cpos: \"v\".")
  }
  if match != none and type(match) != str {
    panic("match must be one string in this version; multiple forms are not supported.")
  }

  let actual-match = if match == none { term } else { match }
  let color-pos = if cpos != none { cpos } else { pos }

  (
    code: normalized,
    level: level,
    kind: kind,
    term: term,
    pos: pos,
    cpos: color-pos,
    ipa: ipa,
    match-form: actual-match,
    en: en,
    zh: zh,
  )
}

// ---------- Article data constructors ----------
// A story sentence owns its original text and all its notes.
// This shared data source is used to generate both the original-text area
// and the close-reading area, keeping sentence IDs and links synchronized.
#let story-sentence(text, ..notes) = (
  text: text,
  notes: notes.pos(),
)

#let story-paragraph(..sentences) = (
  sentences: sentences.pos(),
)

#let story-group(..paragraphs) = (
  paragraphs: paragraphs.pos(),
)

// ---------- Numbering and labels ----------
#let pad-three(n) = {
  let value = str(n)
  if n < 10 { "00" + value } else if n < 100 { "0" + value } else { value }
}

#let make-sentence-id(paragraph-number, sentence-number) = {
  "P" + pad-three(paragraph-number) + "S" + (if sentence-number < 10 { "0" } else { "" }) + str(sentence-number)
}

#let source-label(id) = label("source-" + id)
#let study-label(id) = label("study-" + id)

#let importance-color(level) = {
  if level == "I" { color-importance-I } else if level == "K" { color-importance-K } else { color-importance-N }
}

#let pos-color(pos) = {
  if pos == "n" { color-pos-n } else if pos == "v" { color-pos-v } else if pos == "adj" { color-pos-adj } else if (
    pos == "adv"
  ) { color-pos-adj } else if pos == "prep" { color-pos-prep } else if pos == "pron" { color-pos-prep } else if (
    pos == "conj"
  ) { color-pos-prep } else { color-pos-other }
}

#let note-term-color(item) = {
  if item.kind == "W" { pos-color(item.cpos) } else { black }
}

// ---------- Exact first-occurrence matching ----------
#let regex-escape(value) = {
  let special = ("\\", ".", "^", "$", "|", "?", "*", "+", "(", ")", "[", "]", "{", "}")
  let output = ""
  for cluster in value.clusters() {
    if cluster in special { output += "\\" }
    output += cluster
  }
  output
}

// Case-insensitive complete word / exact continuous phrase match.
// Each note is matched independently inside its own sentence. `match()` returns
// only the first hit: later repetitions of the same form in that sentence stay
// in the original style. A missing `match` was already defaulted to `term`.
#let find-first-match(sentence-text, needle) = {
  if needle == "" { none } else {
    let pattern = regex("(?i)\\b" + regex-escape(needle) + "\\b")
    sentence-text.match(pattern)
  }
}

// Find one first-occurrence range per note. Overlaps are currently handled
// silently: the shortest matching range controls the style in overlapping text.
// There is no duplicate/overlap warning in this first version.
#let collect-note-hits(sentence-text, notes) = {
  let hits = ()
  for item in notes {
    let found = find-first-match(sentence-text, item.match-form)
    if found != none {
      hits.push((
        start: found.start,
        end: found.end,
        text: found.text,
        item: item,
      ))
    }
  }
  hits
}

#let render-highlighted-sentence(sentence-text, notes) = {
  let hits = collect-note-hits(sentence-text, notes)
  let boundaries = ()
  for hit in hits {
    boundaries.push(hit.start)
    boundaries.push(hit.end)
  }
  let sorted-boundaries = boundaries.sorted()
  let unique-boundaries = ()
  for point in sorted-boundaries {
    if unique-boundaries.len() == 0 or unique-boundaries.at(unique-boundaries.len() - 1) != point {
      unique-boundaries.push(point)
    }
  }

  let pieces = ()
  let cursor = 0

  if unique-boundaries.len() > 1 {
    for index in range(unique-boundaries.len() - 1) {
      let start = unique-boundaries.at(index)
      let end = unique-boundaries.at(index + 1)

      if start > cursor {
        pieces.push((kind: "plain", value: sentence-text.slice(cursor, start), item: none))
      }

      let active = hits.filter(hit => hit.start <= start and hit.end >= end)
      if active.len() == 0 {
        pieces.push((kind: "plain", value: sentence-text.slice(start, end), item: none))
      } else {
        let chosen = active.sorted(key: hit => hit.end - hit.start).first()
        pieces.push((kind: "marked", value: sentence-text.slice(start, end), item: chosen.item))
      }
      cursor = end
    }
  }

  if cursor < sentence-text.len() {
    pieces.push((kind: "plain", value: sentence-text.slice(cursor), item: none))
  }

  [
    #for piece in pieces {
      if piece.kind == "plain" {
        [#piece.value]
      } else {
        text(fill: note-term-color(piece.item), weight: "bold")[#piece.value]
      }
    }
  ]
}

// ---------- Original-text area ----------
#let sentence-marker(number) = box(
  fill: color-sentence-marker-bg,
  inset: (x: 0.3pt, y: 2.5pt),
)[
  #super(typographic: false, size: 0.66em, baseline: -0.35em)[
    #text(font: "Courier New", fill: color-sentence-marker-fg, weight: "bold")[#str(number)]
  ]
]

#let render-original-sentence(item, paragraph-number, sentence-number) = {
  let id = make-sentence-id(paragraph-number, sentence-number)
  let marker = sentence-marker(sentence-number)
  let linked-marker = if item.notes.len() > 0 {
    link(study-label(id))[#marker]
  } else {
    marker
  }
  [
    #render-highlighted-sentence(item.text, item.notes)
    #linked-marker
    #source-label(id)
  ]
}

#let render-original-paragraph(paragraph, paragraph-number) = block(
  width: 100%,
  above: 8pt,
  below: 10pt,
)[
  #set text(
    font: ("Comic Sans MS", "Sitka Text", "Times New Roman", "Microsoft YaHei"),
    size: 11.5pt,
  )
  #set par(first-line-indent: 8em, justify: true, leading: 0.8em, spacing: 0pt)
  #h(2em)
  #for (sentence-number, item) in paragraph.sentences.enumerate() {
    render-original-sentence(item, paragraph-number, sentence-number + 1)
  }
]

#let story-marker(start, end, total) = block(
  width: 100%,
  above: 0pt,
  below: 0pt,
)[
  #grid(
    columns: (1fr, auto),
    gutter: 3pt,
    align: horizon,
    [#line(length: 100%, stroke: 1pt + rgb("#9A9A9A"))],
    [#text(font: "Arial", size: 9pt, weight: "bold", style: "italic", fill: rgb("#888888"))[
      #{
        if start == end { pad-three(start) + "/" + pad-three(total) } else {
          pad-three(start) + "-" + pad-three(end) + "/" + pad-three(total)
        }
      }
    ]],
  )
]

#let render-original(groups) = {
  let total = count-all-paragraphs(groups)
  let paragraph-number = 0
  [
    #for group in groups {
      let group-start = paragraph-number + 1
      for paragraph in group.paragraphs {
        paragraph-number += 1
        render-original-paragraph(paragraph, paragraph-number)
      }
      story-marker(group-start, paragraph-number, total)
    }
  ]
}

// ---------- Close-reading area ----------
#let note-body(item, marker) = par(
  hanging-indent: note-hanging-indent,
  leading: note-line-leading,
  spacing: 0pt,
  justify: false,
)[
  // 序号作为正文段落中的零宽行内元素，与首行正文共享同一条基线。
  // 外层 box 不占用正文宽度；move 只负责将序号视觉上移至左侧页边距。
  #box(width: 0pt)[
    #move(dx: -left-marker-offset)[
      #box(width: left-marker-width)[
        #text(
          font: "Courier New",
          size: 9pt,
          weight: "bold",
          fill: importance-color(item.level),
        )[#marker]
      ]
    ]
  ]
  #show "|": c => box(
    fill: rgb("#8cf28c"),
    inset: (top: 1pt, bottom: 2pt, left: 0.2pt, right: 0.2pt),
    baseline: 0pt, // 保持和正文文字基线对齐
    radius: 1pt,
  )[#text(font: "Comic Sans MS", weight: "bold", fill: red)[#c]]
  #set text(font: "Times New Roman", size: note-font-size)
  #text(weight: "bold", fill: note-term-color(item))[#item.term]
  #if item.pos != none [ #h(0.34em) #text(fill: black)[#item.pos] ]
  #if item.ipa != none [ #h(0.34em) #text(fill: black)[#item.ipa] ]
  #if item.en != none [ #h(0.34em) #text(fill: black)[#item.en] ]
  #if item.zh != none [ #h(0.34em) #text(font: ("Times New Roman", "STKaiti"), fill: black)[#item.zh] ]
]

#let study-group-heading(start, end, total) = block(
  width: 100%,
  above: 5pt,
  below: 5pt,
)[
  #align(center)[
    #text(font: "Courier New", size: 10pt, weight: "bold")[
      #{
        if start == end { "Paragraph: " + pad-three(start) + "/" + pad-three(total) } else {
          "Paragraphs: " + pad-three(start) + "-" + pad-three(end) + "/" + pad-three(total)
        }
      }
    ]
  ]
]

#let render-study-source(item, id) = block(
  width: 100%,
  above: 0pt,
  below: 2pt,
  stroke: (top: 1.5pt + rgb("#000000"), bottom: 1pt + rgb("#615959")),
)[
  // The locator is overlaid in the right page margin and does not reduce
  // the width available to the sentence itself.
  #place(right, dx: right-locator-offset)[
    #link(source-label(id))[
      #text(
        font: ("Noto Sans SC", "Consolas"),
        size: 7.2pt,
        weight: "bold",
        fill: color-locator,
      )[#id]
    ]
  ]
  #study-label(id)
  // 灰色背景包裹精读区原句
  #block(
    width: 100%,
    fill: rgb("#cbc7c7"),
    inset: (top: 2pt, bottom: 3pt, left: 2pt, right: 2pt),
  )[
    #set text(font: "Sitka Text", size: 10pt)
    #set par(leading: 0.7em, justify: true)
    #h(2em)
    #render-highlighted-sentence(item.text, item.notes)
  ]
]

#let render-study-note(item, marker) = block(
  width: 100%,
  above: 0pt,
  below: note-row-gap,
)[
  // 序号已并入 note-body 的同一段落，以行内基线对齐；不再使用独立的 place 定位。
  #note-body(item, marker)
]

#let render-study-sentence(item, paragraph-number, sentence-number, numbered-notes) = {
  let id = make-sentence-id(paragraph-number, sentence-number)
  [
    #render-study-source(item, id)
    #for entry in numbered-notes {
      let note-item = entry.item
      let marker = note-item.kind + str(entry.number)
      render-study-note(note-item, marker)
    }
  ]
}

#let render-study(groups) = {
  let total = count-all-paragraphs(groups)
  let paragraph-number = 0
  let counters = (W: 0, P: 0, C: 0, I: 0)
  [
    #for group in groups {
      let group-start = paragraph-number + 1
      let group-end = paragraph-number + group.paragraphs.len()
      study-group-heading(group-start, group-end, total)
      for paragraph in group.paragraphs {
        paragraph-number += 1
        for (sentence-index, item) in paragraph.sentences.enumerate() {
          if item.notes.len() > 0 {
            let numbered-notes = ()
            for note-item in item.notes {
              let next-number = counters.at(note-item.kind) + 1
              counters.insert(note-item.kind, next-number)
              numbered-notes.push((item: note-item, number: next-number))
            }
            render-study-sentence(item, paragraph-number, sentence-index + 1, numbered-notes)
          }
        }
      }
    }
  ]
}

// ---------- Usage summary ----------
// #note("W", "intention", pos: "n", ipa: "/ɪn'tenʃn/", en: "...")
// #note("IW", "shrink", pos: "n/v", cpos: "v", match: "shrinking", en: "...")
// #note("P", "a pile of", en: "...")
// #note("IC", "be devoid of", match: "is devoid of", en: "...")
//
// A note's match is case-insensitive and matches a complete word or an exact,
// continuous phrase. Only the first occurrence in its own sentence is styled;
// later repetitions in the same sentence remain unstyled. `match` defaults to
// `term`. `match` accepts one string only (not an array) in this version.
// Overlapping declarations are silently handled; no warning is issued yet.
