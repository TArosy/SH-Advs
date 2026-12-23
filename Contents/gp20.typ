#import "../template.typ": *
// Paragraphs: 080-082
#let gp20 = {
  story-group(
    story-paragraph(
      story-sentence(
        "I had been delayed at a case, and it was a little after half-past six when I found myself in Baker Street once more.",
        note("IC", "find myself in", match: "found myself in", zh: "不知不觉来到; 抵达某处（文学表达，不是刻意去找）"),
      ),
      story-sentence(
        "As I approached the house I saw a tall man in a Scotch bonnet with a coat which was buttoned up to his chin waiting outside in the bright semicircle which was thrown from the fanlight.",
        note(
          "W",
          "bonnet",
          pos: "n",
          ipa: "/'bɑːnɪt/",
          en: "A bonnet is a hat with ribbons that are tied under the chin. Bonnets are now worn by babies. In the past, they were also worn by women. | The bonnet of a car is the metal cover over the engine at the front.",
          zh: "(用带子系于颏下的)童帽，旧时女帽",
        ),
        note("P", "buttoned upon to his chin", zh: "扣子扣到下巴，裹得很严实"),
        note(
          "W",
          "chin",
          pos: "n",
          ipa: "/tʃɪn/",
          en: "Your chin is the part of your face that is below your mouth and above your neck.",
        ),
        note(
          "W",
          "bright",
          pos: "adj",
          ipa: "/braɪt/",
          en: "A bright light, object, or place is shining strongly or is full of light.",
        ),
        note(
          "W",
          "fanlight",
          pos: "n",
          ipa: "/'fænlaɪt/",
          en: "A fanlight is a small window over a door or above another window.",
          zh: "(门或窗上端的)顶窗，横楣窗",
        ),
      ),
      story-sentence(
        "Just as I arrived the door was opened, and we were shown up together to Holmes’ room.",
        note("IC", "Just as", zh: "正当…… 的时候，就在…… 之际"),
        note(
          "C",
          "show sb up",
          match: "shown up",
          zh: "带领某人上楼 | be shown up：被领上楼",
        ),
      ),
    ),
    story-paragraph(
      story-sentence(
        "“Mr. Henry Baker, I believe,” said he, rising from his armchair and greeting his visitor with the easy air of geniality which he could so readily assume.",
        note(
          "W",
          "genial",
          match: "geniality",
          pos: "adj",
          ipa: "/'dʒiːniəl/",
          en: "Someone who is genial is kind and friendly.",
        ),
        note(
          "W",
          "readily",
          pos: "adv",
          ipa: "/'redɪli/",
          en: "You also use readily to say that something can be done or obtained quickly and easily.",
        ),
        note(
          "W",
          "assume",
          pos: "v",
          ipa: "/ə'suːm/",
          en: "f you assume a particular expression or way of behaving, you start to look or behave in this way.",
          zh: "表现出（某种表情）；装出，做出（某种样子）",
        ),
      ),
      story-sentence("“Pray take this chair by the fire, Mr. Baker."),
      story-sentence(
        "It is a cold night, and I observe that your circulation is more adapted for summer than for winter.",
        note(
          "W",
          "circulation",
          pos: "n",
          ipa: "/ˌsɜːrkjə'leɪʃn/",
          en: "Your circulation is the movement of blood through your body.",
          zh: "血液循环",
        ),
      ),
      story-sentence("Ah, Watson, you have just come at the right time.", note(
        "IC",
        "at the right time",
        zh: "正是时候，来得正好",
      )),
      story-sentence("Is that your hat, Mr. Baker?”"),
    ),
    story-paragraph(
      story-sentence("“Yes, sir, that is undoubtedly my hat.”"),
    ),
  )
}
