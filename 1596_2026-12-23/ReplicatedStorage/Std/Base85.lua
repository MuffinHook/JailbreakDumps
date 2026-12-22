local Base85 = {}
local t1 = {
    "0",
    "1",
    "2",
    "3",
    "4",
    "5",
    "6",
    "7",
    "8",
    "9",
    "A",
    "B",
    "C",
    "D",
    "E",
    "F",
    "G",
    "H",
    "I",
    "J",
    "K",
    "L",
    "M",
    "N",
    "O",
    "P",
    "Q",
    "R",
    "S",
    "T",
    "U",
    "V",
    "W",
    "X",
    "Y",
    "Z",
    "a",
    "b",
    "c",
    "d",
    "e",
    "f",
    "g",
    "h",
    "i",
    "j",
    "k",
    "l",
    "m",
    "n",
    "o",
    "p",
    "q",
    "r",
    "s",
    "t",
    "u",
    "v",
    "w",
    "x",
    "y",
    "z",
    "!",
    "#",
    "$",
    "%",
    "&",
    "(",
    ")",
    "*",
    "+",
    "-",
    ";",
    "<",
    "=",
    ">",
    "?",
    "@",
    "^",
    "_",
    "`",
    "{",
    "|",
    "}",
    "~"
}

function Base85.encode(p1)
    local n1 = 1
    local n2 = 1
    local v1 = math.floor((#p1 + 3) / 4) * 5
    local v2 = table.create(v1)

    while n1 <= #p1 do
        local v3, v5, v6, v7 = string.byte(p1, n1, n1 + 3)
        local v4 = (v3 or 0) * 16777216 + (v5 or 0) * 65536 + (v6 or 0) * 256 + (v7 or 0)

        for i = 4, 0, -1 do
            v2[n2 + i] = t1[math.floor(v4 % 85) + 1]
            v4 = math.floor(v4 / 85)
        end

        n1 += 4
        n2 += 5
    end

    for i = 1, n1 - #p1 - 1 do
        v2[n2 - i] = nil
    end

    return table.concat(v2)
end

local t2 = {
    [48] = 0,
    [49] = 1,
    [50] = 2,
    [51] = 3,
    [52] = 4,
    [53] = 5,
    [54] = 6,
    [55] = 7,
    [56] = 8,
    [57] = 9,
    [65] = 10,
    [66] = 11,
    [67] = 12,
    [68] = 13,
    [69] = 14,
    [70] = 15,
    [71] = 16,
    [72] = 17,
    [73] = 18,
    [74] = 19,
    [75] = 20,
    [76] = 21,
    [77] = 22,
    [78] = 23,
    [79] = 24,
    [80] = 25,
    [81] = 26,
    [82] = 27,
    [83] = 28,
    [84] = 29,
    [85] = 30,
    [86] = 31,
    [87] = 32,
    [88] = 33,
    [89] = 34,
    [90] = 35,
    [97] = 36,
    [98] = 37,
    [99] = 38,
    [100] = 39,
    [101] = 40,
    [102] = 41,
    [103] = 42,
    [104] = 43,
    [105] = 44,
    [106] = 45,
    [107] = 46,
    [108] = 47,
    [109] = 48,
    [110] = 49,
    [111] = 50,
    [112] = 51,
    [113] = 52,
    [114] = 53,
    [115] = 54,
    [116] = 55,
    [117] = 56,
    [118] = 57,
    [119] = 58,
    [120] = 59,
    [121] = 60,
    [122] = 61,
    [33] = 62,
    [35] = 63,
    [36] = 64,
    [37] = 65,
    [38] = 66,
    [40] = 67,
    [41] = 68,
    [42] = 69,
    [43] = 70,
    [45] = 71,
    [59] = 72,
    [60] = 73,
    [61] = 74,
    [62] = 75,
    [63] = 76,
    [64] = 77,
    [94] = 78,
    [95] = 79,
    [96] = 80,
    [123] = 81,
    [124] = 82,
    [125] = 83,
    [126] = 84,
    [9] = -1,
    [10] = -1,
    [11] = -1,
    [12] = -1,
    [13] = -1,
    [32] = -1,
    [133] = -1,
    [160] = -1
}

function Base85.decode(list)
    local v8 = math.floor(#list * 4 / 5)
    local v9 = table.create(v8)
    local n3 = 0
    local n4 = 0

    for i = 1, #list do
        local v10 = t2[string.byte(list, i)]

        if not v10 then
            return "invalid byte at " .. i, ""
        end

        if v10 >= 0 then
            n4 = n4 * 85 + v10
            n3 += 1

            if n3 == 5 then
                table.insert(
                    v9,
                    (string.char(
                        math.floor(n4 / 16777216 % 256),
                        math.floor(n4 / 65536 % 256),
                        math.floor(n4 / 256 % 256),
                        (math.floor(n4 % 256))
                    ))
                )
                n3 = 0
                n4 = 0
            end
        end
    end

    if n3 > 0 then
        if n3 == 1 then
            return "corrupted base85 data at byte " .. #v9 - 1, ""
        end

        for _ = n3, 4 do
            n4 = n4 * 85 + 84
        end

        for _ = 0, n3 - 2 do
            table.insert(v9, (string.char((math.floor(n4 / 16777216 % 256)))))
            n4 *= 256
        end
    end

    return nil, table.concat(v9)
end

return Base85
