"""Builds assets/fonts/Outfit from the website's Outfit files.

The website ships Outfit as two variable WOFF2 subsets, which Flutter cannot
load. Run after `next build` there:

    python tool/build_outfit_fonts.py <website>/.next/static/media

Needs fontTools and brotli.
"""

import pathlib
import sys
import tempfile

from fontTools.merge import Merger
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer

# App weight: (file suffix, Outfit weight drawn for it). The lighter weights are
# drawn heavier than named: true Outfit Regular is so thin at 13 and 14 px that
# muted text fails the contrast test.
WEIGHTS = {
    300: ("Light", 500),
    400: ("Regular", 600),
    500: ("Medium", 700),
    600: ("SemiBold", 750),
    700: ("Bold", 800),
    800: ("ExtraBold", 850),
    900: ("Black", 900),
}


def build(source: pathlib.Path, target: pathlib.Path) -> None:
    subsets = sorted(source.glob("*.woff2"), key=lambda file: ".p." not in file.name)
    if len(subsets) != 2:
        sys.exit(f"Expected the two Outfit subsets in {source}, found {len(subsets)}")
    with tempfile.TemporaryDirectory() as scratch:
        for weight, (suffix, drawn) in WEIGHTS.items():
            parts = []
            for index, subset in enumerate(subsets):
                font = instancer.instantiateVariableFont(TTFont(subset), {"wght": drawn})
                font.flavor = None
                if "STAT" in font:
                    del font["STAT"]
                parts.append(f"{scratch}/{weight}_{index}.ttf")
                font.save(parts[-1])
            merged = Merger().merge(parts)
            merged["OS/2"].usWeightClass = weight
            merged.save(target / f"Outfit-{suffix}.ttf")


if __name__ == "__main__":
    build(
        pathlib.Path(sys.argv[1]),
        pathlib.Path(__file__).parent.parent / "assets" / "fonts" / "Outfit",
    )
