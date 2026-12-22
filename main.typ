// ============================================================================
// The Adventure of the Blue Carbuncle
// ============================================================================
#import "Template.typ": *
#let article-title = "The Adventure of the Blue Carbuncle"
#let article-author = "Arthur Conan Doyle"
#show: reading-template.with(title: article-title)

// gp01-gp10
#import "Contents/gp01.typ": gp01
#import "Contents/gp02.typ": gp02
#import "Contents/gp03.typ": gp03
#import "Contents/gp04.typ": gp04
#import "Contents/gp05.typ": gp05
#import "Contents/gp06.typ": gp06
#import "Contents/gp07.typ": gp07
#import "Contents/gp08.typ": gp08
#import "Contents/gp09.typ": gp09
#import "Contents/gp10.typ": gp10
// gp11-gp20
#import "Contents/gp11.typ": gp11
#import "Contents/gp12.typ": gp12
#import "Contents/gp13.typ": gp13
#import "Contents/gp14.typ": gp14
#import "Contents/gp15.typ": gp15
#import "Contents/gp16.typ": gp16
#import "Contents/gp17.typ": gp17
#import "Contents/gp18.typ": gp18
#import "Contents/gp19.typ": gp19
#import "Contents/gp20.typ": gp20
// gp21-gp30
#import "Contents/gp21.typ": gp21
#import "Contents/gp22.typ": gp22
#import "Contents/gp23.typ": gp23
#import "Contents/gp24.typ": gp24
#import "Contents/gp25.typ": gp25
#import "Contents/gp26.typ": gp26
#import "Contents/gp27.typ": gp27
#import "Contents/gp28.typ": gp28
#import "Contents/gp29.typ": gp29
#import "Contents/gp30.typ": gp30
// gp31-gp40
#import "Contents/gp31.typ": gp31
#import "Contents/gp32.typ": gp32
// #import "Contents/gp33.typ": gp33
// #import "Contents/gp34.typ": gp34
// #import "Contents/gp35.typ": gp35
// #import "Contents/gp36.typ": gp36
// #import "Contents/gp37.typ": gp37
// #import "Contents/gp38.typ": gp38
// #import "Contents/gp39.typ": gp39
// #import "Contents/gp40.typ": gp40

#let article = (
  // gp01-gp10
  gp01,
  gp02,
  gp03,
  gp04,
  gp05,
  gp06,
  gp07,
  gp08,
  gp09,
  gp10,
  // gp11-gp20
  gp11,
  gp12,
  gp13,
  gp14,
  gp15,
  gp16,
  gp17,
  gp18,
  gp19,
  gp20,
  // gp21-gp30
  gp21,
  gp22,
  gp23,
  gp24,
  gp25,
  gp26,
  gp27,
  gp28,
  gp29,
  gp30,
  // gp31-gp40
  gp31,
  gp32,
  // gp33,
  // gp34,
  // gp35,
  // gp36,
  // gp37,
  // gp38,
  // gp39,
  // gp40,
)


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
