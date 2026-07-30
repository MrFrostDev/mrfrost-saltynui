# Known issues

Found by reading the code. Nothing here has been reproduced against a live
server, and nothing has been fixed: the list is here so anyone forking the
resource knows what they are taking on. Line numbers refer to the files as they
are in this repository.

## The overlay can lock a player out if SaltyChat is not running

`client/client.lua:41-47`, `fxmanifest.lua`

On resource start the client calls `updatePluginState(1)`, which shows the
overlay and, with `Config.UseCursor` left at its default, calls
`SetNuiFocus(true, true)`. Focus is only released when SaltyChat reports plugin
state `2` or `3`. There is no command, keybind or timeout that can dismiss the
overlay, and `fxmanifest.lua` declares no `dependency` on SaltyChat, so the
resource starts happily without it. If SaltyChat is missing, stopped or never
fires the event, affected players keep a mouse cursor and no game input until
they reconnect to the server.

A fix would add `dependency "saltychat"` to the manifest, and either an admin
command or a timeout that releases focus and hides the overlay if no plugin
state has been received.

## The first pair of NUI messages can be lost

`client/client.lua:42` and `client/client.lua:15`

`onResourceStart` fires as soon as the client script runs, which can be before
the interface page has finished loading and registered its `message` listener.
The `config` message is resent on every later plugin state change so it
recovers, but the `toggleWindow` message is not resent until the next state
change either. In the window between the two, `SetNuiFocus(true, true)` has
already been applied while the overlay is still hidden, which looks like a
frozen game with a cursor.

A fix would be for the page to request its state once it has mounted, or for
the client to repeat the initial messages a few times over the first second.

## `ismuted` is written but never read

`client/client.lua:6`, assigned at `23`, `32` and `62`

The flag tracks SaltyChat's mute state and the plugin state, and nothing ever
reads it. Either drop it, or use it for the feature it was presumably added
for.

## The sound state handler contains a no-op branch

`client/client.lua:57-61`

```lua
if isSoundMuted then
    isSoundMuted = true
else
    isSoundMuted = false
end
```

The branch reassigns the parameter to itself, so the handler is equivalent to
`ismuted = isSoundMuted`. It is harmless, but it hides how little the handler
does. Note that the parameter is truthiness-tested, so a non-boolean would be
coerced here but not in the assignment that follows.

## Config is sent twice on resource start

`client/client.lua:42` then `client/client.lua:15` via the call at `46`

`onResourceStart` sends the `config` message, then immediately calls
`updatePluginState`, which sends the same message again. Harmless, one
redundant message per start. Dropping line 42 would be enough.

## The plugin states are magic numbers

`client/client.lua:16`

`if pluginState == 2 or pluginState == 3` is the only definition of "connected"
in the resource. Named constants, or a config table of accepted states, would
make it clear which SaltyChat states are meant and would survive a change on
SaltyChat's side.

## A Discord invite is compiled into the interface bundle

`nui/static/js/main.74bb91a1.js`

The page was built with a default config, used until the first `config` message
arrives, that includes a real Discord invite for both button URLs along with
English placeholder text. Server owners cannot change it from `config.lua`,
only by rebuilding the page. In practice it is only visible during the gap
described above, but it is still a third-party link shipped in the resource.

## The buttons cannot be label-only

`shared/config.lua:20-28`, `nui/static/js/main.74bb91a1.js`

Both buttons always attach a click handler that calls `openUrl` with whatever
`Config.ButtonLeftUrl` / `Config.ButtonRightUrl` contains, and neither button
can be hidden. Clearing a URL does not make the button inert, it makes it open
nothing useful. Supporting a label-only or hidden button needs a change in the
page, not in the config.

## Buttons are dead when `Config.UseCursor` is false

`shared/config.lua:22`, `client/client.lua:17` and `25`

`SetNuiFocus` is only called when `UseCursor` is true, so with it disabled the
page never receives mouse input and the two buttons are decorative. This is a
reasonable trade-off rather than a defect, but it is not obvious from the
config file alone.

## Shipped defaults are placeholders, in mixed languages

`shared/config.lua:12`, `16-17`, `25`, `28`

`ButtonLeftUrl` and `ButtonRightUrl` are `your.teamspeak.host` and
`discord.gg/your-invite`, the bundled `nui/img/logo.svg` is a 500 x 500
placeholder graphic, and the title and subtitle are German while the fallbacks
compiled into the page are English. A first-time install therefore shows two
buttons that lead nowhere.

## Long text overflows the panel

`nui/static/css/main.60aded01.css`

`.container` has a fixed `40vh` by `45vh` size and `.header__title` /
`.header__subtitle` are absolutely positioned at `top: 16vh` and `top: 20vh`,
above buttons that start at a fixed offset from the bottom. Longer replacement
strings grow downwards into the buttons instead of resizing the panel. The
subtitle is also set at `0.8vh`, which is under 9px on a 1080p display.

A fix would replace the absolute positioning with the flex column the container
already declares.

## The icon stylesheet comes from the paid Font Awesome CDN

`nui/index.html`

The page loads `https://pro.fontawesome.com/releases/v5.10.0/css/all.css`. That
is Font Awesome's Pro CDN, while the two default icons, `fab fa-teamspeak` and
`fab fa-discord`, exist in the free set. Serving the free stylesheet, or better
a copy vendored into `nui/`, would remove both the licensing question and the
dependency on the player's client reaching a third-party host. The same applies
to the Google Fonts `@import` in the compiled stylesheet.

Note that `nui/index.html` is build output, so a durable change belongs in the
source project's `public/index.html`.

## `GetResourceMetadata` is called without an index

`server/server.lua:5`

The native's third argument, the index into repeated metadata entries, is
omitted. It reads the first `version` entry in practice, but passing `0`
explicitly matches the documented signature. The `nil` fallback on lines 6-8 is
unreachable while `fxmanifest.lua:8` declares a version.

## Leftover escrow directive

`fxmanifest.lua:38-40`

`escrow_ignore` only matters for escrow-protected releases and does nothing in
an open source build. It is harmless, just noise.
