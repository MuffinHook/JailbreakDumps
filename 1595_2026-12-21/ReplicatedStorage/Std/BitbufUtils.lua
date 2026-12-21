local BitbufUtils = {}

function BitbufUtils.writeString(p1, p2, p3)
    assert(2 ^ p2 >= #p3, "String too long for length to be written in uint size")
    p1:WriteUint(p2, #p3)
    p1:WriteBytes(p3)
end

function BitbufUtils.readString(p4, p5)
    return p4:ReadBytes((p4:ReadUint(p5)))
end

return BitbufUtils
