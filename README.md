# ChromaCube 🧊🎨

![ChromaCube screenshot](screenshot.png)

**Oh no, where did all the colour go?!**

The world has gone grey, and you're a little cube, the only one left with any colour. Slide across every tile to bring it all back!

## How it plays

Every arrow key sends you gliding in a straight line (a bit like being on ice) until you smack into a wall. Every tile you pass over gets coloured. Colour the whole level and you move on to the next one.

The catch: you can't stop whenever you like. Some tiles can only be reached from the right direction, so think before you slide. There are **5 levels**, from a cosy warm-up to a proper head-scratcher.

## Controls

| Key | What it does |
|---|---|
| Arrow keys | Slide |
| R | Restart the level |
| Space / Enter | Start the game (or play again) |
| Esc | Back to the main menu (from the end screen) |

## Play it

👉 [Play ChromaCube in your browser on itch.io](https://mysticbot32.itch.io/chromacube)

## Run it from source

1. Install [Godot](https://godotengine.org/) 4.7 (that's the version I built it with).
2. Clone this repo and import the project in Godot.
3. Press **F5**.

## Behind the scenes

- Built with **Godot 4** and GDScript.
- The levels are just text: `#` is a wall, `.` is floor and `P` is you. The game turns each wall's surroundings into a number (a little bitmask) to pick the right outline tile, so every corner lines up.
- Tile art is hand-drawn pixel art. The cube on the title screen was rendered in Blender.
- Fonts: [Londrina Solid](https://fonts.google.com/specimen/Londrina+Solid) and [Patrick Hand](https://fonts.google.com/specimen/Patrick+Hand), both under the SIL Open Font License.

## A little note

I learned *so* much building this one. Bitmasks, tweens, game states, hunting down bugs that turned out to be a single indented line... and I think it's my most polished project so far. I really enjoyed making it, and I hope you have as much fun playing it as I had building it. 💜

Thanks for playing!
