return function()
    local StoreProvider = require(script.Parent.StoreProvider)
    local Roact = require(script.Parent.Parent.Roact)
    local Rodux = require(script.Parent.Parent.Rodux)

    it("should be instantiable as a component", function()
        local store = Rodux.Store.new(function()
            return 0
        end)
        local element = Roact.createElement(StoreProvider, {
            store = store
        })

        expect(element).to.be.ok()

        local handle = Roact.mount(element, nil, "StoreProvider-test")

        Roact.unmount(handle)
        store:destruct()
    end)
    it("should expect a 'store' prop", function()
        local element = Roact.createElement(StoreProvider)

        expect(function()
            Roact.mount(element)
        end).to.throw()
    end)
    it("should accept a single child", function()
        local store = Rodux.Store.new(function()
            return 0
        end)
        local Folder = Instance.new("Folder")
        local element = Roact.createElement(StoreProvider, {
            store = store
        }, {
            test1 = Roact.createElement("Frame")
        })

        expect(element).to.be.ok()

        local handle = Roact.mount(element, Folder, "StoreProvider-test")
        local StoreProviderTest = Folder:FindFirstChild("StoreProvider-test", true)

        expect(StoreProviderTest).to.be.ok()
        expect(StoreProviderTest:IsA("Frame")).to.equal(true)
        Roact.unmount(handle)
        store:destruct()
    end)
end
