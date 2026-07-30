# The interface page

The overlay itself is a small React application. What ships in this repository
is the compiled output of that application, not its source.

## Layout of `nui/`

| Path | What it is |
| --- | --- |
| `nui/index.html` | Build output. Loads the bundle, the stylesheet and Font Awesome 5.10.0 from a CDN |
| `nui/static/js/main.<hash>.js` | Build output. React, the scheduler and the application, minified into one file |
| `nui/static/css/main.<hash>.css` | Build output. All styling, including an `@import` of the Montserrat font from Google Fonts |
| `nui/static/js/main.<hash>.js.LICENSE.txt` | Licence banners the bundler extracted from the React packages |
| `nui/REACT-LICENSE` | MIT licence text for the bundled React code |
| `nui/img/logo.svg` | Placeholder logo, the only asset here that is not generated |

Everything under `nui/static/` and `nui/index.html` is generated. Editing it by
hand works, because it is plain text that the game's browser loads directly,
but any edit is lost the next time the application is built, and the file names
carry content hashes that `index.html` refers to, so they cannot be renamed.

## Where the source came from

The page was written as a standalone Create React App project (react-scripts 5,
React 18) that lived in a `web/` folder next to the resource and was never part
of the shipped resource. Its `build/` output was copied into `nui/`. That
project is not included in this repository, so the page can only be changed by
recreating an equivalent project.

For reference, the compiled application is four components:

- an `App` that holds the config and a visibility flag, and listens for
  `message` events on `window`,
- a `Background` that renders the dimmed full-screen layer,
- a `Container` that renders the logo, title, subtitle and the two buttons,
- a `Button` that renders an icon and a label and opens a URL on click.

To rebuild: create a Create React App project, reproduce those components,
run the production build, and copy the contents of `build/` over `nui/`. Keep
`public/img/logo.svg` in place so the built page keeps a default logo, and keep
the `files` block in `fxmanifest.lua` in sync with whatever the build emits.

## Messages from Lua to the page

The client only ever sends messages; the page registers no NUI callbacks and
never posts back.

| `action` | Payload | Effect |
| --- | --- | --- |
| `config` | `data` = the whole `Config` table | Replaces the page's configuration. Sent on resource start and again on every plugin state change |
| `toggleWindow` | `value` = `"true"` or `"false"` | Shows or hides the overlay. The page accepts the strings as well as real booleans; anything other than `"true"`/`true` hides it |

Until the first `config` message arrives the page uses the defaults it was
built with: English title and subtitle, `./img/logo.svg`, and a Discord invite
for both button URLs. Those defaults cannot be changed from `config.lua`.

## Messages from the page to the game

The only outbound call is `window.invokeNative("openUrl", url)` in the button
click handler, which asks the game client to open the URL outside the game.

## Styling

The compiled stylesheet defines its palette as custom properties on `:root`:

| Property | Value | Used for |
| --- | --- | --- |
| `--clr-highlight` | `#904bde` | Subtitle text and button hover background |
| `--clr-grey` | `#1e1e1e` | Panel background |
| `--clr-lightgrey` | `#333` | Button background |
| `--clr-background-color` | `#000000ee` | Full-screen dimming layer |
| `--clr-white` | `#fff` | Body text |
| `--clr-black` | `#000` | Declared but unused |
| `--ff-basic` | `"Montserrat", sans-serif` | Body font |

Changing those five colour values is the least invasive way to reskin the
overlay, keeping in mind that the file is build output. Each property is also
written out as a literal fallback immediately before its `var()` use, so a
colour has to be changed in both places to take effect everywhere.

The elements are `.background`, `.container`, `.image`, `.header__title`,
`.header__subtitle` and `.header__button`, plus the ids `#leftbtn` and
`#rightbtn` for the two button positions. All sizes are in `vh`, so the panel
scales with the window height; the title is `1.3vh` and the subtitle `0.8vh`,
which is small on a 1080p display.

## Replacing the logo

Put the file in `nui/img/` and point `Config.LogoUrl` at it, for example
`"./img/mylogo.png"`. The `files` glob in `fxmanifest.lua` is `nui/img/*.**`,
so the file needs an extension to be served. An absolute `http(s)` URL can be
used instead, in which case the game client fetches it directly.

The `.image` rule gives the logo a square slot at 50% of the panel width and
positions it above the panel edge, so a wide or tall image will be cropped
unless the CSS is adjusted.

## External requests

Two assets are loaded from the internet by the player's game client:

- Font Awesome 5.10.0, from `pro.fontawesome.com`, referenced in
  `nui/index.html`. This is the paid CDN; the two default icons themselves are
  from the free brand set.
- The Montserrat font, from `fonts.googleapis.com`, via an `@import` at the top
  of the compiled stylesheet.

If either request fails the page still renders, with a fallback font and empty
icon slots.
