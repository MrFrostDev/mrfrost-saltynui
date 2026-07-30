# Configuration

All settings live in `mrfrost-saltynui/shared/config.lua`. It is loaded as a
shared script, so the `Config` table exists on both the client and the server,
but only the client reads it.

The client sends the entire table to the interface page unchanged, on resource
start and again on every SaltyChat plugin state change. The page looks the keys
up by name, so a renamed key silently falls back to the value the page was
built with. Adding a key does nothing unless the page is rebuilt to read it.

## Logo

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `Config.LogoUrl` | string | `"./img/logo.svg"` | Image shown above the title. A relative path resolves against `nui/index.html`, so a local file has to live under `nui/img/` to stay covered by the `files` block in `fxmanifest.lua`. An absolute `http(s)` URL also works and is fetched by the game client at display time. |

The bundled `nui/img/logo.svg` is a plain 500 x 500 placeholder, not a real
logo. The stylesheet sizes the image to 50% of the container width with
`background-size: cover`, which suits a square SVG; other aspect ratios or
raster formats may need the CSS adjusted. See [nui.md](nui.md).

## Text

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `Config.TitleText` | string | `"SaltyChat nicht verbunden!"` | Headline, rendered as `<h1>` |
| `Config.SubTitleText` | string | `"Bitte verbinde mit unserem TeamSpeak um weiter zu spielen."` | Second line, rendered as `<h2>` in the highlight colour |

Both are forced to uppercase by the stylesheet and are placed at fixed offsets
inside a fixed-size box, so noticeably longer strings can run into the buttons
below rather than reflowing the panel.

The shipped defaults are German. The page has its own English fallbacks
compiled in, which are only used if the page never receives a `config` message.

## Cursor and input

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `Config.UseCursor` | boolean | `true` | Whether the client calls `SetNuiFocus(true, true)` while the overlay is up, and `SetNuiFocus(false, false)` when it comes down |

With `true`, the player gets a mouse cursor, can click the two buttons, and
cannot move, drive or otherwise control the game until SaltyChat reports a
connected state. That lock-out is the point of the resource.

With `false`, the overlay is still drawn but input is never taken, which also
means the buttons cannot be clicked: they become decoration. The key is read
only in `client/client.lua`; the page ignores it.

## Buttons

Two buttons, left and right, each with an icon, a label and a URL.

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `Config.ButtonLeftIcon` | string | `"fab fa-teamspeak"` | CSS classes put on the `<i>` element of the left button |
| `Config.ButtonLeftText` | string | `"TeamSpeak"` | Label under the icon |
| `Config.ButtonLeftUrl` | string | `"ts3server://your.teamspeak.host"` | Opened when the button is clicked |
| `Config.ButtonRightIcon` | string | `"fab fa-discord"` | CSS classes put on the `<i>` element of the right button |
| `Config.ButtonRightText` | string | `"Discord"` | Label under the icon |
| `Config.ButtonRightUrl` | string | `"https://discord.gg/your-invite"` | Opened when the button is clicked |

Notes:

- Both defaults for the URLs are placeholders and have to be replaced.
- The icon strings are ordinary CSS classes, resolved against the Font Awesome
  5.10.0 stylesheet that `nui/index.html` loads from a CDN. Only classes that
  exist in that release render; anything else leaves an empty icon slot. The
  two defaults, `fab fa-teamspeak` and `fab fa-discord`, are brand icons from
  the free set.
- A click calls the in-game browser's `openUrl` handler, which hands the URL to
  the operating system, so the link opens outside the game.
- There is no way to configure a button as label-only, to give the two buttons
  different behaviour, or to hide one of them, without rebuilding the page.
  Leaving a URL empty still wires up the click.

## Things that are not configurable

- Colours, sizes and fonts. They are in the compiled stylesheet, see
  [nui.md](nui.md).
- Which SaltyChat plugin states count as connected. `2` and `3` are hardcoded
  in `client/client.lua`.
- The console banner printed by `server/server.lua`.
