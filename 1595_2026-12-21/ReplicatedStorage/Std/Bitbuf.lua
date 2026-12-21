local Bitbuf = {}

local function int_from_uint(p1, p2)
    local v1 = 2 ^ p1

    p2 %= v1

    if v1 / 2 <= p2 then
        return p2 - v1
    end

    return p2
end

local function int_to_uint(p3, p4)
    return p4 % 2 ^ p3
end

local function float32_to_uint(p5)
    return string.unpack("<I4", string.pack("<f", p5))
end

local function float32_from_uint(p6)
    return string.unpack("<f", string.pack("<I4", p6))
end

local function float64_to_uint(p7)
    return string.unpack("<I8", string.pack("<d", p7))
end

local function float64_from_uint(p8)
    return string.unpack("<d", string.pack("<I8", p8))
end

local function float_to_fixed(p9, p10, p11)
    local v2 = p9 + p10
    local v3 = math.floor(p11 * 2 ^ p10)
    local v4 = 2 ^ v2
    local v5 = v3 % v4

    if v4 / 2 <= v5 then
        return v5 - v4
    end

    return v5
end

local function float_from_fixed(p12, p13, p14)
    local v6 = 2 ^ (p12 + p13)
    local v7 = p14 % v6

    return math.floor(if v6 / 2 <= v7 then v7 - v6 else v7) * 2 ^ (-p13)
end

local function float_to_ufixed(p15, p16, p17)
    local v8 = p15 + p16

    return math.floor(p17 * 2 ^ p16) % 2 ^ v8
end

local function float_from_ufixed(p18, p19, p20)
    return math.floor(p20 % 2 ^ (p18 + p19)) * 2 ^ (-p19)
end

local t1 = {
    __index = {}
}

function Bitbuf.new(number)
    assert(number == nil or type(number) == "number", "number expected")
    number = number or 0

    local t2 = {
        i = 0
    }
    local v9 = math.ceil(number / 32)

    t2.buf = table.create(v9, 0)
    t2.len = number

    return (setmetatable(t2, t1))
end

function Bitbuf.fromString(p21)
    assert(type(p21) == "string", "string expected")

    local v10 = math.ceil(#p21 / 4)
    local t3 = {
        i = 0,
        buf = table.create(v10, 0),
        len = #p21 * 8
    }

    for i = 0, math.floor(#p21 / 4) - 1 do
        local v11, v12, v13, v14 = string.byte(p21, i * 4 + 1, i * 4 + 4)

        t3.buf[i + 1] = bit32.bor(v11, v12 * 256, v13 * 65536, v14 * 16777216)
    end

    for i = 0, #p21 % 4 - 1 do
        t3.buf[v10] = bit32.bor(t3.buf[v10], string.byte(p21, (v10 - 1) * 4 + i + 1) * 256 ^ i)
    end

    return (setmetatable(t3, t1))
end

function t1.__index.String(self)
    local v15 = math.ceil(self.len / 32)
    local v16 = table.create(v15, "")

    for i in ipairs(v16) do
        local v18 = self.buf[i]

        if v18 then
            v16[i] = string.pack("<I4", v18)
        else
            v16[i] = "\0\0\0\0"
        end
    end

    local v17 = self.len % 32

    if v17 > 0 then
        local v19 = bit32.band(self.buf[v15] or 0, bit32.lshift(1, v17) - 1)
        local v20 = math.floor((self.len - 1) / 8) % 4 + 1

        v16[v15] = string.pack("<I" .. v20, v19)
    end

    return table.concat(v16)
end

function t1.__index.writeUnit(self, size, p24)
    assert(size >= 0 and size <= 32, "size must be in range [0,32]")

    if size == 0 then
        return
    end

    local v21 = bit32.rshift(self.i, 5) + 1
    local v22 = self.i % 32

    if v22 == 0 and size == 32 then
        self.buf[v21] = bit32.band(p24, 4294967295)
    else
        local v23 = 32 - v22
        local v24 = size - v23

        if v24 <= 0 then
            self.buf[v21] = bit32.replace(self.buf[v21] or 0, p24, v22, size)
        else
            self.buf[v21] = bit32.replace(self.buf[v21] or 0, bit32.extract(p24, 0, v23), v22, v23)
            self.buf[v21 + 1] = bit32.replace(self.buf[v21 + 1] or 0, bit32.extract(p24, v23, v24), 0, v24)
        end
    end

    self.i += size

    if self.i > self.len then
        self.len = self.i
    end
end

function t1.__index.readUnit(self, size)
    assert(size >= 0 and size <= 32, "size must be in range [0,32]")

    if size == 0 then
        return 0
    end

    local v25 = bit32.rshift(self.i, 5) + 1
    local v26 = self.i % 32

    self.i += size

    if self.i > self.len then
        self.len = self.i
    end

    if v26 == 0 and size == 32 then
        return self.buf[v25] or 0
    end

    local v27 = 32 - v26
    local v28 = v27 - size

    if v28 >= 0 then
        return (bit32.extract(self.buf[v25] or 0, v26, size))
    end

    return bit32.bor(
        bit32.extract(self.buf[v25] or 0, v26, v27),
        (bit32.lshift(bit32.extract(self.buf[v25 + 1] or 0, 0, -v28), v27))
    )
end

function t1.__index.Len(self)
    return self.len
end

function t1.__index.SetLen(self, len)
    if len < 0 then
        len = 0
    end

    if len < self.len then
        local v29 = math.floor(len / 32) + 1

        if len % 32 == 0 then
            self.buf[v29] = nil
        else
            self.buf[v29] = bit32.band(self.buf[v29], 2 ^ (len % 32) - 1)
        end

        local v30 = math.floor((self.len - 1) / 32) + 1

        for i = v29 + 1, v30 do
            self.buf[i] = nil
        end
    end

    self.len = len

    if len < self.i then
        self.i = len
    end
end

function t1.__index.Index(self)
    return self.i
end

function t1.__index.SetIndex(self, index)
    if index < 0 then
        index = 0
    end

    self.i = index

    if self.len < index then
        self.len = index
    end
end

function t1.__index.Fits(self, number)
    assert(type(number) == "number", "number expected")

    return number <= self.len - self.i
end

local function readPad(p31, p32)
    p31.i += p32

    if p31.i > p31.len then
        p31.len = p31.i
    end
end

local function writePad(self, number)
    for _ = 1, math.floor(number / 32) do
        self:writeUnit(32, 0)
    end

    self:writeUnit(number % 32, 0)
end

function t1.__index.WritePad(self, number)
    assert(type(number) == "number", "number expected")

    if not (number <= 0) then
        writePad(self, number)
    end
end

function t1.__index.ReadPad(self, number)
    assert(type(number) == "number", "number expected")

    if number <= 0 then
        return
    end

    self.i += number

    if self.i > self.len then
        self.len = self.i
    end
end

function t1.__index.WriteAlign(self, number)
    assert(type(number) == "number", "number expected")

    if number <= 1 or self.i % number == 0 then
        return
    end

    number = math.floor(math.ceil(self.i / number) * number - self.i)
    writePad(self, number)
end

function t1.__index.ReadAlign(self, number)
    assert(type(number) == "number", "number expected")

    if number <= 1 or self.i % number == 0 then
        return
    end

    number = math.floor(math.ceil(self.i / number) * number - self.i)
    self.i += number

    if self.i > self.len then
        self.len = self.i
    end
end

function t1.__index.Reset(self)
    self.i = 0
    self.len = 0

    local buf = self.buf

    table.clear(buf)
end

local function fastWriteBytes(self, list)
    if #list <= 4 then
        self:writeUnit(#list * 8, (string.unpack("<I" .. #list, list)))

        return
    end

    local v31 = math.floor(3 - (self.i / 8 - 1) % 4)

    if v31 > 0 then
        self:writeUnit(v31 * 8, (string.unpack("<I" .. v31, list)))
    end

    local v32 = math.floor((#list - v31) / 4)
    local v33 = bit32.rshift(self.i, 5) + 1

    for i = 0, v32 - 1 do
        self.buf[v33 + i] = string.unpack("<I4", list, v31 + i * 4 + 1)
    end

    self.i += v32 * 32

    if self.i > self.len then
        self.len = self.i
    end

    local v34 = (#list - v31) % 4

    if v34 > 0 then
        self:writeUnit(v34 * 8, string.unpack("<I" .. v34, list, #list - v34 + 1))
    end
end

function t1.__index.WriteBytes(self, list)
    assert(type(list) == "string", "string expected")

    if list == "" then
        return
    end

    if self.i % 8 == 0 then
        fastWriteBytes(self, list)
    else
        for i = 1, #list do
            self:writeUnit(8, string.byte(list, i))
        end
    end
end

local function fastReadBytes(self, number)
    if number <= 4 then
        return string.pack("<I" .. number, self:readUnit(number * 8))
    end

    local v35 = math.floor(3 - (self.i / 8 - 1) % 4)
    local v36 = (number - v35) % 4
    local v37 = (number - v35) / 4 + v36
    local v38 = table.create(v37, nil)
    local n1 = 1

    if v35 > 0 then
        v38[n1] = string.pack("<I" .. v35, self:readUnit(v35 * 8))
        n1 += 1
    end

    local v39 = math.floor((number - v35) / 4)
    local v40 = bit32.rshift(self.i, 5) + 1

    for i = 0, v39 - 1 do
        local v41 = self.buf[v40 + i]

        if v41 then
            v38[n1] = string.pack("<I4", v41)
        else
            v38[n1] = "\0\0\0\0"
        end

        n1 += 1
    end

    self.i += v39 * 32

    if self.len < n1 then
        self.len = n1
    end

    if v36 > 0 then
        v38[n1] = string.pack("<I" .. v36, self:readUnit(v36 * 8))
    end

    return table.concat(v38)
end

function t1.__index.ReadBytes(self, number)
    assert(type(number) == "number", "number expected")

    if number == 0 then
        return ""
    end

    if self.i % 8 == 0 then
        return fastReadBytes(self, number)
    end

    local v42 = table.create(number, "")

    for i = 1, number do
        v42[i] = string.char(self:readUnit(8))
    end

    return table.concat(v42)
end

function t1.__index.WriteUint(self, size, number)
    assert(type(size) == "number", "number expected")
    assert(type(number) == "number", "number expected")
    assert(size >= 0 and size <= 53, "size must be in range [0,53]")

    if size == 0 then
        return
    end

    if size <= 32 then
        self:writeUnit(size, number)
    else
        number %= 2 ^ size
        self:writeUnit(32, number)
        self:writeUnit(size - 32, (math.floor(number / 4294967296)))
    end
end

function t1.__index.ReadUint(self, size)
    assert(type(size) == "number", "number expected")
    assert(size >= 0 and size <= 53, "size must be in range [0,53]")

    if size == 0 then
        return 0
    end

    if size <= 32 then
        return self:readUnit(size)
    end

    return self:readUnit(32) + self:readUnit(size - 32) * 4294967296
end

function t1.__index.WriteBool(self, p46)
    if p46 then
        self:writeUnit(1, 1)
    else
        self:writeUnit(1, 0)
    end
end

function t1.__index.ReadBool(self)
    return self:readUnit(1) == 1
end

function t1.__index.WriteByte(self, number)
    assert(type(number) == "number", "number expected")
    self:writeUnit(8, number)
end

function t1.__index.ReadByte(self)
    return self:readUnit(8)
end

function t1.__index.WriteInt(self, size, number)
    assert(type(size) == "number", "number expected")
    assert(type(number) == "number", "number expected")
    assert(size >= 0 and size <= 53, "size must be in range [0,53]")

    if size == 0 then
        return
    end

    number %= 2 ^ size

    if size <= 32 then
        self:writeUnit(size, number)
    else
        self:writeUnit(32, number)
        self:writeUnit(size - 32, (math.floor(number / 4294967296)))
    end
end

function t1.__index.ReadInt(self, size)
    assert(type(size) == "number", "number expected")
    assert(size >= 0 and size <= 53, "size must be in range [0,53]")

    if size == 0 then
        return 0
    end

    local v43 = if size <= 32 then self:readUnit(size) else self:readUnit(32) + self:readUnit(size - 32) * 4294967296
    local v44 = 2 ^ size
    local v45 = v43 % v44

    if v44 / 2 <= v45 then
        return v45 - v44
    end

    return v45
end

function t1.__index.WriteFloat(self, p53, number)
    assert(type(p53) == "number", "number expected")
    assert(type(number) == "number", "number expected")
    assert(p53 == 32 or p53 == 64, "size must be 32 or 64")

    if p53 == 32 then
        self:WriteBytes(string.pack("<f", number))
    else
        self:WriteBytes(string.pack("<d", number))
    end
end

function t1.__index.ReadFloat(self, p55)
    assert(type(p55) == "number", "number expected")
    assert(p55 == 32 or p55 == 64, "size must be 32 or 64")

    local v46 = self:ReadBytes(p55 / 8)

    if p55 == 32 then
        return string.unpack("<f", v46)
    end

    return string.unpack("<d", v46)
end

function t1.__index.WriteUfixed(self, p57, number, p58)
    assert(type(p57) == "number", "number expected")
    assert(type(number) == "number", "number expected")
    assert(p57 >= 0, "integer size must be >= 0")
    assert(number >= 0, "fractional size must be >= 0")
    assert(p57 + number <= 53, "combined size must be <= 53")
    assert(type(p58) == "number", "number expected")

    local size = p57 + number
    local v47 = p57 + number

    self:WriteUint(size, math.floor(p58 * 2 ^ number) % 2 ^ v47)
end

function t1.__index.ReadUfixed(self, p60, number)
    assert(type(p60) == "number", "number expected")
    assert(type(number) == "number", "number expected")
    assert(p60 >= 0, "integer size must be >= 0")
    assert(number >= 0, "fractional size must be >= 0")
    assert(p60 + number <= 53, "combined size must be <= 53")

    return math.floor(self:ReadUint(p60 + number) % 2 ^ (p60 + number)) * 2 ^ (-number)
end

function t1.__index.WriteFixed(self, p62, number, p63)
    assert(type(p62) == "number", "number expected")
    assert(type(number) == "number", "number expected")
    assert(p62 >= 0, "integer size must be >= 0")
    assert(number >= 0, "fractional size must be >= 0")
    assert(p62 + number <= 53, "combined size must be <= 53")
    assert(type(p63) == "number", "number expected")

    local size = p62 + number
    local v48 = p62 + number
    local v49 = math.floor(p63 * 2 ^ number)
    local v50 = 2 ^ v48
    local v51 = v49 % v50

    self:WriteInt(size, if v50 / 2 <= v51 then v51 - v50 else v51)
end

function t1.__index.ReadFixed(self, p65, number)
    assert(type(p65) == "number", "number expected")
    assert(type(number) == "number", "number expected")
    assert(p65 >= 0, "integer size must be >= 0")
    assert(number >= 0, "fractional size must be >= 0")
    assert(p65 + number <= 53, "combined size must be <= 53")

    local v52 = self:ReadInt(p65 + number)
    local v53 = 2 ^ (p65 + number)
    local v54 = v52 % v53

    return math.floor(if v53 / 2 <= v54 then v54 - v53 else v54) * 2 ^ (-number)
end

function Bitbuf.isBuffer(p66)
    return getmetatable(p66) == t1
end

return Bitbuf
