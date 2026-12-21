local ActionButtonDefaults = {}

ActionButtonDefaults.CUSTOM_LAYOUT_ENABLED = true
ActionButtonDefaults.RESERVE_RADIAL_HOLES = true
ActionButtonDefaults.RIGHT_SIDE_MIN_X = 0
ActionButtonDefaults.SIZE_MIN = 0.06
ActionButtonDefaults.SIZE_MAX = 0.22
ActionButtonDefaults.SIZE_STEP = 0.01
ActionButtonDefaults.DEFAULT_SPAWN_X = 0.85
ActionButtonDefaults.DEFAULT_SPAWN_Y = 0.75
ActionButtonDefaults.DEFAULT_SIZE = 0.1
ActionButtonDefaults.buttons = {
    {
        name = "jump"
    },
    {
        name = "sprint"
    },
    {
        name = "crawl"
    },
    {
        name = "punch"
    },
    {
        name = "radio"
    },
    {
        name = "holdE"
    },
    {
        name = "shoot"
    },
    {
        name = "minigun"
    },
    {
        name = "reload"
    },
    {
        name = "scope"
    },
    {
        name = "forward"
    },
    {
        name = "backward"
    },
    {
        name = "handbrake"
    },
    {
        name = "flip"
    },
    {
        name = "nitro"
    },
    {
        name = "headlights"
    },
    {
        name = "horn"
    },
    {
        name = "specialAction"
    },
    {
        name = "heliUp"
    },
    {
        name = "heliDown"
    },
    {
        name = "missile"
    },
    {
        name = "bomb"
    },
    {
        name = "rope"
    },
    {
        name = "sirens"
    },
    {
        name = "insideCam"
    }
}
ActionButtonDefaults.byName = {}

for order, button in ipairs(ActionButtonDefaults.buttons) do
    button.order = order
    ActionButtonDefaults.byName[button.name] = button
end

function ActionButtonDefaults.isKnownName(name)
    return ActionButtonDefaults.byName[name] ~= nil
end

function ActionButtonDefaults.getDefaultLayout(_)
    return {
        x = ActionButtonDefaults.DEFAULT_SPAWN_X,
        y = ActionButtonDefaults.DEFAULT_SPAWN_Y,
        size = ActionButtonDefaults.DEFAULT_SIZE
    }
end

local function round4(p2)
    return math.round(p2 * 10000) / 10000
end

function ActionButtonDefaults.clampLayout(p3)
    return {
        x = math.round(math.clamp(p3.x, ActionButtonDefaults.RIGHT_SIDE_MIN_X, 1) * 10000) / 10000,
        y = math.round(math.clamp(p3.y, 0, 1) * 10000) / 10000,
        size = math.round(math.clamp(p3.size, ActionButtonDefaults.SIZE_MIN, ActionButtonDefaults.SIZE_MAX) * 10000) / 10000
    }
end

return ActionButtonDefaults
