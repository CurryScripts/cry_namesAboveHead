Config = {}

Config.AllowedAdminGroups = {
    admin = true,
    superadmin = true,
}

Config.AdminTags = {
    admin = {
        label = "Admin",
        color = { r = 255, g = 0, b = 0 } -- Rot
    },
    superadmin = {
        label = "Developer",
        color = { r = 0, g = 100, b = 255 } -- Blau
    }
}