return function()
    local Type = require(script.Parent.Parent.Type)
    local Change = require(script.Parent.Change)

    it("should yield change listener objects when indexed", function()
        expect(Type.of(Change.Text)).to.equal(Type.HostChangeEvent)
        expect(Type.of(Change.Selected)).to.equal(Type.HostChangeEvent)
    end)
    it("should yield the same object when indexed again", function()
        local Text = Change.Text
        local Text2 = Change.Text
        local Selected = Change.Selected

        expect(Text).to.equal(Text2)
        expect(Text).never.to.equal(Selected)
    end)
end
