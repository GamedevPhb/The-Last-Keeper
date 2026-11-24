# Teaser trailer (45 s, EN)

Story teaser for the playable demo: arrival at Lighthouse Seven with the boatman, the lamp lit at
night, and only glimpses of the drowned (silhouettes on the beach, the Captain on the wreck).
Footage is recorded in-engine with Godot's Movie Maker; the English captions, logo and booms are
added in the edit.

| File | Role |
|---|---|
| `trailer_cut.gd` | The shots (`TRAILER`), on the opening cutscene's cast. Extra keys: `minutes`, `lamp`, `talk`. |
| `trailer.tscn` / `trailer.gd` | Loads `main.tscn` and plays the cut; `-- shot=N` previews one shot. |
| `record.sh` | Temporary `override.cfg` with the frame (480×270 or 270×480) and Movie Maker at 30 fps. |
| `edit.py` | ffmpeg edit: studio cards (VKS Games, Porto Indie, as in `ui/intro.gd`), 4× nearest upscale, captions (`CAPTIONS`), logo, booms, loudness. |

```bash
tools/trailer/record.sh h ../trailer_out/h
```

```bash
tools/trailer/record.sh v ../trailer_out/v
```

```bash
python3 tools/trailer/edit.py h ../trailer_out/h build/trailer/TheLastKeeper-teaser-16x9.mp4
```

```bash
python3 tools/trailer/edit.py v ../trailer_out/v build/trailer/TheLastKeeper-teaser-9x16.mp4
```

Changing a shot's timing means moving its captions in `edit.py` too.
