"""Rebuild the four DICES 0.21 portrait icons from the game palette."""
from pathlib import Path

OUT = Path(__file__).resolve().parents[1] / "assets/icons"
INK = "0a1e25"
GOLD = "f9b743"
BONE = "fff0c8"


def path(color, d, stroke=INK, width=5):
    return f'<path fill="#{color}" d="{d}" stroke="#{stroke}" stroke-width="{width}"/>'


def circle(color, x, y, radius, stroke=INK, width=5):
    return f'<circle fill="#{color}" cx="{x}" cy="{y}" r="{radius}" stroke="#{stroke}" stroke-width="{width}"/>'


def sides(shape):
    return shape + '<g transform="translate(160 0) scale(-1 1)">' + shape + '</g>'


def icon(name, *shapes):
    header = ('<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 160 160">'
              '<g stroke-linejoin="round" stroke-linecap="round">')
    (OUT / f"{name}.svg").write_text("\n".join((header, *shapes, "</g></svg>")), encoding="utf-8", newline="\n")


def collar(color, gem):
    return (path(color, "M14 109L52 101H108L146 109L137 137L80 154L23 137Z")
            + path(GOLD, "M80 119L98 136L80 154L62 136Z")
            + path(gem, "M80 129L87 136L80 143L73 136Z", width=0))


def cube(color):
    return f'<rect x="30" y="39" width="100" height="88" rx="18" stroke="#{INK}" stroke-width="5" fill="#{color}"/>'


def face(accent):
    return sides(path(INK, "M45 75L72 84L70 96H52Z") + path(accent, "M52 82L66 87V92H56Z", width=0))


def generate():
    ice = "87f2ff"
    icon("mage21",
         collar("2367b9", ice), cube("1c3455"),
         sides(path(ice, "M31 70L45 73L39 113L27 98Z")),
         path("287ad1", "M28 66L61 13L122 6L99 27L130 66Z"),
         path("79cfff", "M50 54L65 18L106 11L78 25L72 54Z", width=0),
         path("29459a", "M15 57L80 47L140 57L156 74L80 70L4 74Z"),
         path("e9ffff", "M80 30L101 58L80 78L59 58Z"),
         path(ice, "M80 43L91 58L80 68L69 58Z", width=0),
         face(ice),
         path("c1efff", "M28 90L59 106L80 96L101 106L132 90L117 137L104 127L80 157L56 127L43 137Z"),
         path("72b9f1", "M55 108L80 115L105 108L80 148Z", width=0),
         path("f5ffff", "M67 115L88 114L80 136Z", width=0))

    icon("brute21",
         collar("a62b23", "ff7730"), cube(BONE),
         sides(path("e6521a", "M34 79L53 114L80 100L80 154L32 131Z")),
         path("d74024", "M47 98L80 103L113 98L108 136L80 156L52 136Z"),
         path("fd8429", "M61 122L80 112L99 122L80 147Z", width=0),
         sides(path(BONE, "M44 40L22 34L14 7Q-9 63 42 73Z")
               + path(GOLD, "M36 35L45 44L39 72L25 65Z")),
         path("44516b", "M27 72L34 36L68 16H92L126 36L133 72Z"),
         path("a9bad3", "M36 55L40 40L66 25L58 52Z", width=0),
         path("e04a23", "M61 22L80 4L99 22L90 64H70Z"),
         path(GOLD, "M27 55H133V72H88L80 92L72 72H27Z"),
         sides(circle("fff1b5", 44, 64, 4, width=0)), face("ff6722"),
         path(INK, "M56 117L80 103L104 117L80 113Z"),
         sides(path(BONE, "M41 104L55 120L43 127Z", width=3)))

    lime = "c1fd44"
    icon("chemist21",
         collar("30785c", lime),
         sides(path("476963", "M21 77L5 35L24 25L47 63Z")
               + path(lime, "M12 43L32 34L42 61L22 72Z", width=3)),
         cube("37795e"),
         path("52ae72", "M32 65L27 35L46 17L76 9L111 13L133 32L128 65Z"),
         path("94d683", "M47 49L51 25L91 15L74 34L79 48Z", width=0),
         path("20393e", "M20 49H140V89H20Z"),
         sides(circle("e2a53a", 48, 69, 30) + circle(lime, 48, 69, 22)
               + path("ffffff", "M32 63L41 54L56 52L35 75Z", width=0)
               + path("266452", "M54 84L65 68Q66 81 54 84Z", width=0)),
         path("23414b", "M39 112L80 82L121 112L80 142Z"),
         sides(circle("459769", 37, 117, 18) + circle(lime, 37, 117, 9, width=3)),
         path(GOLD, "M80 88L94 102L86 131H74L66 102Z"),
         path(INK, "M77 100H83L82 121H78Z", width=0))

    mint = "49ffcc"
    icon("necro21",
         collar("763da9", mint),
         path("583783", "M12 131L23 49L80 4L137 49L148 131L80 151Z"),
         path("9464da", "M18 121L46 37L80 8L114 37L142 121L80 89Z", width=0),
         path("281c3e", "M25 92L44 51L80 32L116 51L135 92L115 136L80 146L45 136Z"),
         path(BONE, "M36 73Q80 32 124 73L119 105L101 112V132H59V112L41 105Z"),
         sides(path(INK, "M49 73L72 86L66 99H51L45 89Z")
               + circle(mint, 59, 88, 6, width=0)
               + path(INK, "M72 120V131")),
         path(INK, "M80 99L86 109H74Z", width=3),
         path(GOLD, "M80 14L97 37L80 57L63 37Z"),
         path(mint, "M80 24L89 37L80 47L71 37Z", width=0),
         sides(path(mint, "M28 67Q-5 41 17 10Q16 38 40 38Z")))


if __name__ == "__main__":
    generate()
