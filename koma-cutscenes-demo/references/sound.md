# Sound

Sound effects only. `python3 scripts/sound.py find metal hit` lists what is there, then write `cues.json` and run `python3 scripts/sound.py mix cues.json --to PROJECT`. It puts every hit exactly on its moment, makes one file and prints the line for `T.Sounds`.

```json
[
  {"at": 0,    "sound": "ambience_soft_breeze", "level": 0.2, "start": true, "length": 4, "fade": 1},
  {"at": 3.9,  "sound": "energy_vortex", "level": 0.5, "reverse": true, "cut": 1.4},
  {"at": 4.0,  "sound": "explosion_booming_punchy", "level": 1},
  {"at": 4.0,  "sound": "impact_deep_boom", "level": 0.8, "speed": 0.8},
  {"at": 4.35, "sound": "ground_debris_falling", "level": 0.4, "pan": -0.4}
]
```

- **Every big hit has three parts:** something sharp for the first instant, something with body, something deep. Then what falls down afterwards.
- **The moment before a hit is quiet.** Let the bed stop a tenth of a second before it.
- **Every thing sounds like what it is:** stone, glass, metal, cloth, steps on this ground. Not a whoosh for everything.
- **Never the same sound twice in the same way:** take `_a _b _c _d` in turns, or change `speed` between 0.85 and 1.15.
- Steps and cloth, very quiet (0.1 to 0.25), make a person real. `Acts.walk` puts a foot down every half `stride`.
- Names: `impact explosion thunder ground whoosh sword glass electric energy body cloth fire water smoke ambience step hit pro`. The `pro_` ones are already finished and loud.
- You can't hear it. Say what you measured (times, loudness), not how it sounds, and ask the person to listen.
