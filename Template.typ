// ========================================================================
// Template.typ
// Reusable English close-reading template for Typst.
// ========================================================================
#let paper-setting = "a5"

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

// ---------- 词级双向链接 ----------
// 试点范围：只给 P001-P010(gp01-gp03)生成链接；铺全篇时把 word-link-range 改成 none。
// word-link-range 是闭区间 (起段号, 止段号)。
#let word-link-range = none
// 被链接的词是否加虚线下划线(唯一提示"可点"的视觉手段，PDF 里没有悬停效果)。
#let word-link-underline = false
#let word-link-stroke = (paint: rgb("#B3B3B3"), thickness: 0.45pt, dash: "dotted")

#let word-links-enabled(paragraph-number) = {
  if word-link-range == none { true } else {
    paragraph-number >= word-link-range.at(0) and paragraph-number <= word-link-range.at(1)
  }
}

// 标签键 = 句 ID + 该 note 在句内的序号。原文区和精读区遍历的都是同一个
// item.notes，顺序必然一致，因此两侧能各自算出同一把键，无需预扫描。
#let link-key(id, index) = id + "-" + str(index)
#let word-label(id, index) = label("src-" + link-key(id, index))
#let note-label(id, index) = label("note-" + link-key(id, index))

// 分组级双向链接：以该组的起始段号为键，原文区分隔线右侧标记 ↔ 精读区 "Paragraphs: xxx-yyy/zzz" 标题。
#let group-src-label(start) = label("grp-src-" + str(start))
#let group-study-label(start) = label("grp-study-" + str(start))

#let reading-header(title) = align(center)[
  #text(font: "Consolas", size: 8.5pt)[#title]
]

#let reading-template(body, title: "Reading Notes") = {
  set page(
    paper: paper-setting,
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

// 判断哪些 note 真正占据了它自己那段文字(既不是被更短的重叠命中挤掉，
// 也没有被别的命中从内部切开)。只有这些 note 才允许生成双向链接：否则
// 原文区会出现"有链接但标签不存在"或标签重复，Typst 会直接报错。
#let linkable-note-hits(sentence-text, notes) = {
  let raw = ()
  for (index, item) in notes.enumerate() {
    let found = find-first-match(sentence-text, item.match-form)
    if found != none {
      raw.push((index: index, start: found.start, end: found.end))
    }
  }
  let linkable = ()
  for hit in raw {
    let covering = raw.filter(other => other.start <= hit.start and other.end >= hit.end)
    let winner = covering.sorted(key: other => (other.end - other.start, other.index)).first()
    let split = raw.any(other => other.index != hit.index and other.start >= hit.start and other.end <= hit.end)
    if winner.index == hit.index and not split {
      linkable.push(hit)
    }
  }
  linkable
}

#let find-linkable(linkable, start, end) = {
  for entry in linkable {
    if entry.start == start and entry.end == end { return entry.index }
  }
  none
}

#let render-highlighted-sentence(sentence-text, notes, id: none, links: false) = {
  let hits = collect-note-hits(sentence-text, notes)
  let linkable = if links and id != none { linkable-note-hits(sentence-text, notes) } else { () }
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
        pieces.push((kind: "plain", value: sentence-text.slice(cursor, start), item: none, link: none))
      }

      let active = hits.filter(hit => hit.start <= start and hit.end >= end)
      if active.len() == 0 {
        pieces.push((kind: "plain", value: sentence-text.slice(start, end), item: none, link: none))
      } else {
        let chosen = active.sorted(key: hit => hit.end - hit.start).first()
        pieces.push((
          kind: "marked",
          value: sentence-text.slice(start, end),
          item: chosen.item,
          link: find-linkable(linkable, start, end),
        ))
      }
      cursor = end
    }
  }

  if cursor < sentence-text.len() {
    pieces.push((kind: "plain", value: sentence-text.slice(cursor), item: none, link: none))
  }

  [
    #for piece in pieces {
      if piece.kind == "plain" {
        [#piece.value]
      } else if piece.link == none {
        text(fill: note-term-color(piece.item), weight: "bold")[#piece.value]
      } else {
        let styled = if word-link-underline {
          underline(stroke: word-link-stroke, offset: 1.2pt)[
            #text(fill: note-term-color(piece.item), weight: "bold")[#piece.value]
          ]
        } else {
          text(fill: note-term-color(piece.item), weight: "bold")[#piece.value]
        }
        [#link(note-label(id, piece.link))[#styled]#word-label(id, piece.link)]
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
    #render-highlighted-sentence(
      item.text,
      item.notes,
      id: id,
      links: word-links-enabled(paragraph-number),
    )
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
    [#link(group-study-label(start))[
        #text(font: "Arial", size: 9pt, weight: "bold", style: "italic", fill: rgb("#888888"))[
          #{
            if start == end { pad-three(start) + " / " + pad-three(total) } else {
              pad-three(start) + "-" + pad-three(end) + " / " + pad-three(total)
            }
          }
        ]
      ]#group-src-label(start)],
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
#let note-body(item, marker, anchor: none, target: none) = par(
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
        #{
          let label-text = text(
            font: "Courier New",
            size: 9pt,
            weight: "bold",
            fill: importance-color(item.level),
          )[#marker]
          if anchor == none { label-text } else { link(anchor)[#label-text] }
        }
      ]
    ]
  ]
  // 供原文区单词跳转的落点：标签必须"跟在内容后面"才能注册成位置，
  // 所以钉在零宽序号框之后，落点正好是这一行的行首。
  #if target != none { target }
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
    #link(group-src-label(start))[
      #text(font: "Courier New", size: 10pt, weight: "bold")[
        #{
          if start == end { "Paragraph: " + pad-three(start) + "/" + pad-three(total) } else {
            "Paragraphs: " + pad-three(start) + "-" + pad-three(end) + "/" + pad-three(total)
          }
        }
      ]
    ]
    #group-study-label(start)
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
    #render-highlighted-sentence(item.text, item.notes, links: false)
  ]
]

#let render-study-note(item, marker, id, index, anchor: none) = block(
  width: 100%,
  above: 0pt,
  below: note-row-gap,
)[
  // anchor：本行序号 → 原文词的链接；target：供原文词跳回来的标签。
  // 序号已并入 note-body 的同一段落，以行内基线对齐；不再使用独立的 place 定位。
  #note-body(item, marker, anchor: anchor, target: note-label(id, index))
]

#let render-study-sentence(item, paragraph-number, sentence-number, numbered-notes) = {
  let id = make-sentence-id(paragraph-number, sentence-number)
  let links = word-links-enabled(paragraph-number)
  let linkable = if links { linkable-note-hits(item.text, item.notes) } else { () }
  [
    #render-study-source(item, id)
    #for entry in numbered-notes {
      let note-item = entry.item
      let marker = note-item.kind + str(entry.number)
      let anchor = if linkable.any(hit => hit.index == entry.index) {
        word-label(id, entry.index)
      } else {
        none
      }
      render-study-note(note-item, marker, id, entry.index, anchor: anchor)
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
            for (note-index, note-item) in item.notes.enumerate() {
              let next-number = counters.at(note-item.kind) + 1
              counters.insert(note-item.kind, next-number)
              numbered-notes.push((item: note-item, number: next-number, index: note-index))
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
