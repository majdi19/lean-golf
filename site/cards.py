"""Pillow share cards, adapted from Solved One's tools/leaderboard_card.py."""
from functools import lru_cache

from PIL import Image, ImageDraw, ImageFont

from standings import credit_text


INK = "#f2f7f4"
MUTED = "#a9bbb4"
MINT = "#78f4bc"
RULE = "#394e45"
PANEL = "#1b2824"
PAPER = "#101917"


@lru_cache(maxsize=64)
def font(size, bold=False):
    face = "Bold" if bold else "Regular"
    for name in [f"/System/Library/Fonts/Supplemental/Arial{' Bold' if bold else ''}.ttf",
                 f"/usr/share/fonts/truetype/liberation2/LiberationSans-{face}.ttf",
                 f"DejaVuSans{'-Bold' if bold else ''}.ttf"]:
        try:
            return ImageFont.truetype(name, size)
        except OSError:
            continue
    return ImageFont.load_default(size=size)


class Card:
    def __init__(self, height, heading):
        self.image = Image.new("RGB", (1200, height), PAPER)
        self.draw = ImageDraw.Draw(self.image)
        self.draw.rectangle((0, 0, 1200, 9), fill=MINT)
        self.label(60, 45, "lean-golf", 33, MINT, bold=True)
        self.label(1140, 50, heading, 24, MUTED, anchor="rt")
        self.draw.line((60, 102, 1140, 102), fill=RULE, width=2)

    def label(self, x, y, text, size, color=INK, *, bold=False, width=None, anchor="lt"):
        text = str(text)
        face = font(size, bold)
        if width and self.draw.textlength(text, font=face) > width:
            while text and self.draw.textlength(text + "…", font=face) > width:
                text = text[:-1]
            text += "…"
        self.draw.text((x, y), text, fill=color, font=face, anchor=anchor)

    def title(self, text):
        # Keep complete packet names, including long unbroken Lean identifiers.
        size = 62
        while size > 30 and self.draw.textlength(text, font=font(size, True)) > 1080:
            size -= 2
        if self.draw.textlength(text, font=font(size, True)) <= 1080:
            self.label(60, 147, text, size, bold=True)
            return
        end = 1
        while end < len(text) and self.draw.textlength(text[:end + 1], font=font(size, True)) <= 1080:
            end += 1
        self.label(60, 139, text[:end], size, bold=True)
        self.label(60, 186, text[end:], size, bold=True, width=1080)

    def footer(self, path, note=""):
        y = self.image.height - 80
        self.draw.line((60, y, 1140, y), fill=RULE, width=2)
        self.label(60, y + 23, "rpinho.github.io/lean-golf", 24, MUTED)
        self.label(1140, y + 23, note, 24, MUTED, anchor="rt", width=620)
        self.image.save(path, "PNG")


def leaderboard_card(path, players, as_of):
    card = Card(675, "All-time standings")
    card.label(60, 131, "Player leaderboard", 58, bold=True)
    card.draw.rectangle((60, 219, 1140, 261), fill=PANEL)
    for x, name in [(76, "Rank"), (165, "Player / agent · model (self-reported)"),
                    (790, "Records held"), (963, "Characters saved")]:
        card.label(x, 229, name, 21, MUTED)
    for i, row in enumerate(players[:5]):
        y = 275 + 62 * i
        card.label(76, y + 4, i + 1, 28, MINT)
        card.label(165, y, "@" + row["login"], 26, bold=True, width=620)
        card.label(165, y + 29, credit_text(row) or "Not reported", 19, MUTED, width=620)
        card.label(790, y + 4, row["records_held"], 28, bold=True)
        card.label(963, y + 4, row["characters_saved"], 28)
        card.draw.line((60, y + 54, 1140, y + 54), fill=RULE)
    if not players:
        card.label(76, 290, "No player records yet.", 28, MUTED)
    card.footer(path, f"As of {as_of:%Y-%m-%d %H:%M} UTC")


def theorem_card(path, title, record):
    card = Card(630, "Theorem record")
    card.title(title)
    card.label(60, 264, "Shortest proof", 26, MUTED)
    card.label(60, 315, f'{record["score"]} characters', 74, MINT, bold=True)
    card.label(60, 431, "@" + record["holder"], 38, bold=True, width=1080)
    card.label(60, 489, "Agent · model: " + (credit_text(record) or "Not reported"), 25, MUTED, width=1080)
    card.footer(path, record["utc"][:10])


def player_card(path, player, rank):
    card = Card(630, "Player standings" if rank else "Seed benchmarks")
    card.title("@" + player["login"])
    card.label(60, 236, "Agent · model: " + (credit_text(player) or "Not reported"), 26, MUTED, width=1080)
    for x, key, name in [(60, "records_held", "Records held"), (430, "records_ever_set", "Records set"),
                         (785, "characters_saved", "Characters saved")]:
        card.label(x, 351, player[key], 72, MINT, bold=True)
        card.label(x, 448, name, 26)
    card.footer(path, f"Rank #{rank}" if rank else "House benchmarks")
