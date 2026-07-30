fx_version "cerulean"
game "gta5"
lua54 "yes"

name "mrfrost-saltynui"
description "MrFrost SaltyChat NUI"
author "MrFrost"
version "1.0.0"

shared_scripts {
	"shared/*.lua"
}

client_scripts {
	"client/*.lua"
}

server_scripts {
	"server/*.lua"
}

ui_page {
	"nui/index.html"
}

-- Everything the page fetches at runtime has to be listed here as well as in
-- ui_page; an asset added under nui/ that no glob covers will 404 in the
-- in-game browser.
files {
	"nui/index.html",
	"nui/img/*.**",
	"nui/static/css/*.**",
	"nui/static/js/*.**"
}

-- Only has an effect on escrow-protected releases, where it keeps the listed
-- files readable. Harmless in an open source build.
escrow_ignore {
	"shared/*.lua"
}
