
Config = {}

-- Loesch-Zone
Config.DeleteZone = {
    coords = vector3(-557.0488, -1799.7377, 22.0461), -- Position
    radius = 5.0                            -- Reichweite der Zone
}

-- Marker Einstellungen
Config.Marker = {
    type = 1,    -- GTA Marker-Typ (1 = Zylinder)
    r = 0,     -- Rot
    g = 255,       -- Gruen
    b = 255,       -- Blau
    a = 150,     -- Transparenz
    zScale = 2.0 -- Hoehe des Markers
}

-- Blip Einstellungen
Config.Blip = {
    enabled = true,                  -- Blip an/aus
    sprite = 380,                    -- Blip-Sprite (Icon)
    color = 1,                       -- Blip-Farbe
    scale = 0.8,                     -- Groesse
    name = "Fahrzeug Loeschzone"     -- Anzeigename auf der Karte
}

-- DB Settings
Config.OwnedVehiclesTable = "owned_vehicles"
Config.OwnerColumn = "owner"
Config.PlateColumn = "plate"

Config.UseESX = true

-- Discord Log
Config.DiscordWebhook = ""
Config.DiscordName = ""
Config.DiscordAvatar = ""
Config.DiscordColor = 
