#!/usr/bin/env python3
"""Edits the teaser: studio cards + game footage from record.sh + English captions + logo + hits.

    python3 tools/trailer/edit.py h|v FOOTAGE_DIR OUT.mp4

FOOTAGE_DIR holds Movie Maker's f%08d.png and f.wav. All times below are on the output clock: the
two studio cards (as in ui/intro.gd) fill the first INTRO seconds, standing in for the cut's
opening black, so the cut's timeline (trailer_cut.gd `TRAILER`) runs SHIFT seconds behind.
"""
import os
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
FONT = os.path.join(ROOT, "ui/fonts/DejaVuSerifCondensed-Bold.ttf")
LOGO = os.path.join(ROOT, "itch/logo_transparent.png")
VKS = os.path.join(ROOT, "ui/intro/vks.png")
PORTO = os.path.join(ROOT, "ui/intro/porto_indie.svg")
LENGTH = 45.0
LEAD = 0.1 # the cut starts 3 frames into the recording
INTRO = 4.0
SKIP = 3.0 # the cut's opening black, replaced by the cards
SHIFT = INTRO - SKIP
CARD = 2.0

BONE = "0xE6DFC8"
SAGE = "0x9DC08F"
BLOOD = "0xB0201A"

# (start, end, text, place, size, color); place: "low" dialogue line, "mid" title card.
# The vertical cut wraps the long lines (second text, after "|").
CAPTIONS = [
	(0.1, 1.9, "A PRODUCTION BY", "card", 0.7, "0xB3B8B3"),
	(2.1, 3.9, "PRESENTED BY", "card", 0.7, "0xB3B8B3"),
	(4.3, 7.6, "LIGHTHOUSE SEVEN", "top", 1.2, SAGE),
	(4.6, 7.6, "Sealed for thirty years.", "top2", 0.8, BONE),
	(4.4, 6.8, "“Nobody asks for Seven.”", "low", 1.0, BONE),
	(7.0, 9.3, "“You did.”", "low", 1.0, BONE),
	(10.0, 13.8, "“The light hasn't turned|since that night.”", "low", 1.0, BONE),
	(14.4, 17.3, "“Ten keepers,|counting you.”", "low", 1.0, BONE),
	(17.5, 20.9, "“The ninth vanished the night|the Santa Aurora went down.”", "low", 1.0, BONE),
	(21.4, 25.4, "“I'll be back at six.|If the light is still burning.”", "low", 1.0, BONE),
	(28.3, 31.8, "KEEP THE LIGHT|BURNING.", "low", 1.25, SAGE),
	(32.2, 34.9, "Some ships lie|about their cargo.", "low", 1.0, BONE),
	(35.1, 37.4, "Until midnight,|the sea is just the sea.", "low", 1.0, BONE),
	(37.8, 41.1, "Then it starts|to answer.", "mid", 1.3, BLOOD),
	(41.8, 45.0, "BACK US ON KICKSTARTER", "end", 1.15, SAGE),
	(42.4, 45.0, "Help us reach $15,000", "end2", 0.9, BONE),
]
HITS = [0.0, CARD, 37.4, 39.4, 41.2] # low booms on the cards and the cuts to black
LOGO_IN = 41.3


def caption_filter(tmp, n, cap, vertical, w, h):
	start, end, text, place, scale, color = cap
	lines = text.split("|")
	if not vertical and len(" ".join(lines)) <= 42:
		lines = [" ".join(lines)]
	size = int((h / 1080 * 50 if not vertical else w / 1080 * 56) * scale)
	step = size * 1.3
	block = len(lines) * step
	top = {
		"low": h * (0.82 if not vertical else 0.70) - block / 2,
		"mid": h * 0.5 - block / 2,
		"mid_up": h * 0.5 - block - size * 0.2,
		"mid_down": h * 0.5 + size * 0.5,
		"end": h * (0.70 if not vertical else 0.62),
		"end2": h * (0.78 if not vertical else 0.665),
		"card": h * (0.36 if not vertical else 0.41),
		"top": h * (0.07 if not vertical else 0.16),
		"top2": h * (0.135 if not vertical else 0.20),
	}[place]
	fade = 0.35
	alpha = ("if(lt(t,{s}+{f}),(t-{s})/{f},if(gt(t,{e}-{f}),({e}-t)/{f},1))"
		.format(s=start, e=end, f=fade))
	filters = []
	for row, line in enumerate(lines):
		# One drawtext per line: textfile newlines render as a box glyph.
		path = os.path.join(tmp, "c%02d_%d.txt" % (n, row))
		with open(path, "w", encoding="utf-8") as f:
			f.write(line)
		filters.append("drawtext=fontfile='{font}':textfile='{path}':fontsize={size}:fontcolor={color}"
			":x=(w-text_w)/2:y={y:.0f}:borderw={bw}:bordercolor=black@0.85"
			":alpha='{alpha}':enable='between(t,{s},{e})'"
			.format(font=FONT, path=path, size=size, color=color, y=top + row * step,
				bw=max(2, size // 16), alpha=alpha, s=start, e=end))
	return ",".join(filters)


def main():
	orient, footage, out = sys.argv[1], sys.argv[2], sys.argv[3]
	vertical = orient == "v"
	w, h = (1080, 1920) if vertical else (1920, 1080)
	logo_w = int(w * (0.86 if vertical else 0.55))
	logo_y = "h*0.30" if vertical else "h*0.14"
	tmp = tempfile.mkdtemp()
	texts = ",".join(caption_filter(tmp, n, c, vertical, w, h) for n, c in enumerate(CAPTIONS))
	boom = "0.9*sin(2*PI*(38+40*exp(-7*t))*t)*exp(-2.2*t)+0.15*(random(0)*2-1)*exp(-14*t)"
	hits = "".join(
		"aevalsrc='{b}':s=48000:d=3,adelay={ms}|{ms},volume=0.8[h{n}];".format(b=boom, ms=int(t * 1000), n=n)
		for n, t in enumerate(HITS))
	card_y = "H*0.42" if not vertical else "H*0.445"
	cards = "".join(
		"[{i}:v]format=rgba,scale={cw}:-1,fade=in:st={a}:d=0.35:alpha=1,"
		"fade=out:st={b}:d=0.35:alpha=1[k{i}];".format(i=i, cw=int(w * share), a=at + 0.1, b=at + CARD - 0.45)
		for i, share, at in ((3, 0.22 if not vertical else 0.55, 0.0), (4, 0.26 if not vertical else 0.62, CARD)))
	graph = (
		"[0:v]trim=start={skip},setpts=PTS-STARTPTS,scale={w}:{h}:flags=neighbor,"
		"eq=contrast=1.06:saturation=0.9,fade=in:st=0:d=0.3[game_v];"
		"color=black:s={w}x{h}:r=30:d={intro}[black];[black][game_v]concat=n=2:v=1:a=0[base];"
		"{cards}"
		"[2:v]format=rgba,scale={lw}:-1:flags=neighbor,fade=in:st={li}:d=1.2:alpha=1[logo];"
		"[base][k3]overlay=(W-w)/2:{cy}:enable='lt(t,{card})'[b1];"
		"[b1][k4]overlay=(W-w)/2:{cy}:enable='between(t,{card},{intro})'[b2];"
		"[b2][logo]overlay=(W-w)/2:{ly}:enable='gte(t,{li})',{texts},"
		"fade=out:st={fo}:d=0.6[v];"
		"[1:a]atrim=start={skip},asetpts=PTS-STARTPTS,volume=1.4,adelay={ms}|{ms}[game];"
		"{hits}[game]{hl}amix=inputs={na}:normalize=0:duration=first,"
		"afade=out:st={fo}:d=0.6,loudnorm=I=-16:TP=-1.5:LRA=11,aresample=48000[a]"
	).format(skip=LEAD + SKIP, w=w, h=h, intro=INTRO, cards=cards, card=CARD, cy=card_y,
		lw=logo_w, li=LOGO_IN, ly=logo_y, texts=texts, ms=int(INTRO * 1000),
		fo=LENGTH - 0.6, hits=hits, hl="".join("[h%d]" % n for n in range(len(HITS))),
		na=len(HITS) + 1)
	cmd = ["ffmpeg", "-v", "error", "-y",
		"-framerate", "30", "-i", os.path.join(footage, "f%08d.png"),
		"-i", os.path.join(footage, "f.wav"),
		"-loop", "1", "-framerate", "30", "-i", LOGO,
		"-loop", "1", "-framerate", "30", "-i", VKS,
		"-loop", "1", "-framerate", "30", "-i", PORTO,
		"-filter_complex", graph, "-map", "[v]", "-map", "[a]", "-t", str(LENGTH),
		"-c:v", "libx264", "-preset", "slow", "-crf", "16", "-pix_fmt", "yuv420p",
		"-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart", out]
	subprocess.run(cmd, check=True)


if __name__ == "__main__":
	main()
