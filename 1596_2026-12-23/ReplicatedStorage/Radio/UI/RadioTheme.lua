local RadioTheme = {}

RadioTheme.CANVAS_SIZE = Vector2.new(764, 340)
RadioTheme.FONT = Font.fromName("Oswald", Enum.FontWeight.Bold)
RadioTheme.FONT_REGULAR = Font.fromName("Oswald", Enum.FontWeight.Regular)
RadioTheme.FONT_MEDIUM = Font.fromName("Oswald", Enum.FontWeight.Medium)
RadioTheme.CLOSE_FONT = Font.fromEnum(Enum.Font.FredokaOne)
RadioTheme.WHITE = Color3.new(1, 1, 1)
RadioTheme.BLACK = Color3.new(0, 0, 0)
RadioTheme.BLUE = Color3.fromRGB(2, 122, 255)
RadioTheme.BLUE_EDGE = Color3.fromRGB(1, 67, 142)
RadioTheme.BLUE_FILL = Color3.fromRGB(2, 92, 193)
RadioTheme.BLUE_ROW = Color3.fromRGB(4, 98, 202)
RadioTheme.BLUE_HINT_BG = Color3.fromRGB(10, 44, 82)
RadioTheme.RED = Color3.fromRGB(220, 60, 60)
RadioTheme.SUBTITLE = Color3.fromRGB(127, 127, 127)
RadioTheme.TICK = Color3.fromRGB(147, 147, 147)
RadioTheme.TEXTBOX_BG = Color3.fromRGB(233, 246, 255)
RadioTheme.TEXTBOX_TEXT = Color3.fromRGB(83, 88, 91)
RadioTheme.ADD_SONG = Color3.fromRGB(80, 80, 80)
RadioTheme.TILE_DIM = Color3.fromRGB(10, 10, 10)
RadioTheme.LOCK = Color3.fromRGB(3, 25, 52)
RadioTheme.LOCKED_TEXT = Color3.fromRGB(54, 54, 54)
RadioTheme.LOCKED_ROW = Color3.fromRGB(1, 21, 44)
RadioTheme.LOCKED_HINT_BG = Color3.fromRGB(0, 26, 54)
RadioTheme.LOCKED_HINT_TEXT = Color3.fromRGB(2, 54, 112)
RadioTheme.WINDOW = Color3.fromRGB(48, 48, 48)
RadioTheme.WINDOW_TRANSPARENCY = 0.15
RadioTheme.PANEL_TRANSPARENCY = 0.2
RadioTheme.WINDOW_CORNER = UDim.new(0, 8)
RadioTheme.PANEL_CORNER = UDim.new(0, 6)
RadioTheme.SMALL_CORNER = UDim.new(0, 4)
RadioTheme.PADDING = 5
RadioTheme.ICONS = {
    play = 122446740664427,
    pause = 128744389084005,
    lock = 136217855760939,
    speaker = 134771067442470,
    bass = 117221342558002,
    robux = 5955522630
}

return RadioTheme
