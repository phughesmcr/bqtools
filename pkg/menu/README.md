# menu

The pages of Quake's and Hexen II's menu: what each line says, what a key or the mouse does there, and where everything goes on the screen. What comes of that are console commands, so nothing here needs a game. [play](../play/README.md) opens the pages and runs the commands.

```text
let m = menu.Menu.new()
m.start(.Single)                                     // straight from the game
let page = menu.single_page(has_level)               // made anew whenever it's needed
m.press(page, enter)                                 // ["menu_newgame", "play misc/menu2.wav"]
m.point(page, x, y)                                  // the same for the mouse, in texels of the page
page.marks(m, art, now)                              // what to draw, for `sheets`
```

- **A `Page`** is plain data: its lines, and what each is for. There's a function for every page, and it takes only what the page shows. `menu.load_page(saves)` takes the saved games, and `knobs.settings_page(.Picture, own)` the settings as they are.
- **A `Menu`** is where the player is: the page, the way there, the line on each, and what's being typed. It also keeps what the pages list until they're opened again, and what a new game with others will be like.
- **`Knobs`** are the settings that an app has. A line whose setting isn't among them isn't on the page, so an app without a gamepad has no line for it.
- **What a stranger wrote**, such as the name of a server, has to be fit to read before it comes here. `lettering.one_line` sees to that.

It reads no files and knows no network.

## Differences

These are from Quake.

- **Mods** and **Levels** are new. Typing finds one of them, as in Ironwail.
- **New game** asks for the episode and how hard it should be. In Quake a player walks through `start` for both, which **Start** still does.
- A command can have three keys. In Quake it's two.
- The list of saves has all that there are, the newest first.
