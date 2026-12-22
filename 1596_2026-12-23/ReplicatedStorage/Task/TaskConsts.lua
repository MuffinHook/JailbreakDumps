local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local requireValidIndexAndFreeze = TableUtils.requireValidIndexAndFreeze
local TaskConsts = {}

TaskConsts.PRIORITY = TableUtils.requireValidIndexAndFreeze({
    ROBBERY = 100,
    DEFAULT = 0
})
TaskConsts.TEXT_PREFIX = ""
TaskConsts.NEW_TASK_SOUND_ID = 131184732929614
TaskConsts.NEW_TASK_SOUND_VOLUME = 0.5
TaskConsts.REFERENCE_SCREEN_HEIGHT = 1080
TaskConsts.MIN_SCALE = 0.55
TaskConsts.MAX_SCALE = 1.25
TaskConsts.MAX_SCREEN_WIDTH = 0.9
TaskConsts.TOP_OFFSET = 12
TaskConsts.SMALL_SCREEN_TOP_OFFSET = -4
TaskConsts.RED = Color3.fromRGB(220, 60, 60)
TaskConsts.WHITE = Color3.new(1, 1, 1)
TaskConsts.FONT = Font.fromName("Oswald", Enum.FontWeight.Regular)
TaskConsts.ICON_FONT = Font.fromName("Oswald", Enum.FontWeight.Medium)
TaskConsts.ICON_SIZE = 45
TaskConsts.ICON_BORDER = 4
TaskConsts.ICON_CORNER = 7
TaskConsts.ICON_TEXT_SIZE = 48
TaskConsts.ICON_TEXT_OFFSET = Vector2.new(0, -2)
TaskConsts.GAP = 7
TaskConsts.BAR_HEIGHT = 45
TaskConsts.BAR_CORNER = 7
TaskConsts.TEXT_SIZE = 52
TaskConsts.TEXT_PADDING = 20
TaskConsts.TEXT_OFFSET_Y = -4
TaskConsts.DROP_DISTANCE = 14
TaskConsts.ENTER_TIME = 0.3
TaskConsts.ENTER_HOLD = 0.12
TaskConsts.EXPAND_TIME = 0.6
TaskConsts.EXPAND_EASING = Enum.EasingStyle.Cubic
TaskConsts.COLLAPSE_TIME = 0.3
TaskConsts.LEAVE_TIME = 0.22
TaskConsts.FLASH_PERIOD = 1
TaskConsts.GAP_OPEN_AT = 0.75

return requireValidIndexAndFreeze(TaskConsts)
