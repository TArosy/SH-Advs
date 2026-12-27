// ============================================================================
#import "Template.typ": *


// ============================================================================
#let target = "Advs02"
#let Advs02 = "Advs02"
#let Advs07 = "Advs07"

#let meta = if target == Advs02 {
  import "Advs02-Main/Advs02.typ": Advs02-article, Advs02-author, Advs02-title
  (title: Advs02-title, author: Advs02-author, content: Advs02-article)
} else if target == Advs07 {
  import "Advs07-Main/Advs07.typ": Advs07-article, Advs07-author, Advs07-title
  (title: Advs07-title, author: Advs07-author, content: Advs07-article)
}


// ============================================================================
#show: reading-template.with(title: meta.title)


// ============================================================================
// 先定义参数，根据页面尺寸自动分支
#let cover-settings = (
  "a4": (offset: 96mm, title: 20pt, author: 17pt),
  "a5": (offset: 56mm, title: 17pt, author: 15pt),
)
#let cover = cover-settings.at(paper-setting)

// ---------- Cover Layout ----------
#v(cover.offset)
#align(center)[
  #text(font: "Noto Sans SC", weight: "bold", size: cover.title)[#meta.title]
  #v(8pt)
  #line(length: 100%, stroke: 0.8pt + rgb("#4472C4"))
  #v(6pt)
  #text(font: "Times New Roman", weight: "bold", style: "italic", size: cover.author)[#meta.author]
]

#pagebreak()

// ---------- Original text area ----------
// The running title is used on the cover, original text, and close-reading pages.
// Original-text page margins retain the previous 19 mm setting.
#render-original(meta.content)

#pagebreak()

// ---------- Close-reading area ----------
// Left/right labels are overlaid into the page margins and do not narrow the body text.
#set page(margin: (top: 22mm, bottom: 22mm, left: 16mm, right: 16mm))
#render-study(meta.content)
