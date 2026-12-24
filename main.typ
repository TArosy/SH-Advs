// ============================================================================
// The Adventure of the Blue Carbuncle
// ============================================================================
#import "template.typ": *
#import "import.typ": article


#let article-title = "The Adventure of the Blue Carbuncle"
#let article-author = "Arthur Conan Doyle"
#show: reading-template.with(title: article-title)


// ---------- Cover ----------
#v(76mm)
#align(center)[
  #text(font: ("Noto Sans SC", "Arial"), size: 20pt, weight: "bold")[
    #article-title
  ]
  #v(4pt)
  #line(length: 100%, stroke: 0.8pt + rgb("#4472C4"))
  #v(3pt)
  #text(font: "Times New Roman", size: 15pt, weight: "bold", style: "italic")[
    #article-author
  ]
]

#pagebreak()

// ---------- Original text area ----------
// The running title is used on the cover, original text, and close-reading pages.
// Original-text page margins retain the previous 19 mm setting.
#render-original(article)

#pagebreak()

// ---------- Close-reading area ----------
// Left/right labels are overlaid into the page margins and do not narrow the body text.
#set page(margin: (top: 22mm, bottom: 22mm, left: 16mm, right: 16mm))
#render-study(article)
