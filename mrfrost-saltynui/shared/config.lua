-- Loaded on both sides as a shared script, but only the client reads it. The
-- whole table is handed to the NUI unchanged, so the key names below are part
-- of the interface: the compiled page in nui/ looks them up by exactly these
-- names and renaming one here means rebuilding the page.

-- Define a configuration table (DO NOT TOUCH)
Config = {}
-- Logo Settings
-- Relative paths resolve against nui/index.html, so a local file has to sit
-- under nui/img to stay covered by the files block in fxmanifest.lua. A full
-- http(s) URL works as well. The bundled logo.svg is a placeholder.
Config.LogoUrl = "./img/logo.svg" -- Path or URL of your logo; the NUI stylesheet sizes it for a square SVG
-- Title Settings
-- Both strings are rendered uppercase by the stylesheet, into a fixed-size
-- box, so noticeably longer text will overlap the buttons below it.
Config.TitleText = "SaltyChat nicht verbunden!" -- Title
Config.SubTitleText = "Bitte verbinde mit unserem TeamSpeak um weiter zu spielen." -- SubTitle

-- Button Settings
-- Both buttons always open their URL, there is no text-only mode. Clicking
-- only works while the page has NUI focus, i.e. while UseCursor is true.
Config.UseCursor = true -- If enabled players won't be able to navigate ingame while disconnected from SaltyChat but they can press buttons
Config.ButtonLeftIcon = "fab fa-teamspeak" -- Icon using FontAwesome v5.10.0 (https://fontawesome.com/) - only classes from that release resolve, it is the stylesheet nui/index.html loads
Config.ButtonLeftText = "TeamSpeak" -- Button Text
Config.ButtonLeftUrl = "ts3server://your.teamspeak.host" -- Link that will open when Config.UseCursor is enabled and the player presses the button
Config.ButtonRightIcon = "fab fa-discord" -- Icon using FontAwesome v5.10.0 (https://fontawesome.com/)
Config.ButtonRightText = "Discord" -- Button Text
Config.ButtonRightUrl = "https://discord.gg/your-invite" -- Link that will open when Config.UseCursor is enabled and the player presses the button
