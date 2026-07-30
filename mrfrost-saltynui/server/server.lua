-- Server side does nothing but print a startup banner. The overlay itself is
-- entirely client + NUI, so there is no state to keep here.

-- Read from fxmanifest.lua so the banner cannot drift from the declared version.
local version = GetResourceMetadata(GetCurrentResourceName(), "version")
if version == nil then
    -- Only reachable if the manifest ever loses its version field.
    version = "UNKNOWN"
end

-- ^3 / ^2 / ^7 are FiveM console colour codes: yellow, green, reset.
print("^3[MrFrost SaltyNUI]^7 " .. "^2Successfully loaded version " .. version .. " by MrFrost^7")
