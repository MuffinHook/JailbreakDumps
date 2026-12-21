local Tree = {}

Tree.ClassName = "Tree"
Tree.__index = Tree

function Tree.new()
    local self = setmetatable({}, Tree)

    self.Root = true
    self.Depth = 1
    self.Branches = {}
    self.Leaf = nil

    return self
end

function Tree:AddBranch(branch)
    assert(branch.ClassName == Tree.ClassName)
    assert(branch.Root)
    branch.Root = false
    branch.Depth = self.Depth + 1
    table.insert(self.Branches, branch)
end

function Tree:Complete()
    self.State = 4

    for i = 1, #self.Branches do
        self.Branches[i].State = 2
    end
end

local t1 = {
    Welcome = Tree.new()
}

t1.Welcome.Leaf = {
    Title = "Welcome to Jailbreak!",
    Body = "This tutorial will teach you the basics of Jailbreak.",
    Duration = 15
}
t1.Escape = Tree.new()
t1.Escape.Leaf = {
    Title = "Getting Started",
    Body = "Figure out how to escape the prison.",
    Duration = 15,
    Team = 2
}
t1.GetCar = Tree.new()
t1.GetCar.Leaf = {
    Title = "Life of a Criminal",
    Body = "You escaped! Look for a car to drive...",
    Duration = 15,
    Team = 2
}
t1.GetCarDone = Tree.new()
t1.GetCarDone.Leaf = {
    Title = "Driving",
    Body = "This is your starter car. You can upgrade it, and buy other cars!",
    Duration = 15,
    Team = 2,
    OneShot = true
}
t1.BankRobbery = Tree.new()
t1.BankRobbery.Leaf = {
    Title = "Robbery",
    Body = "Go to the bank in the city to rob it!",
    Duration = 15,
    Team = 2
}
t1.BankRobberyDone = Tree.new()
t1.BankRobberyDone.Leaf = {
    Title = "Robbery Complete",
    Body = "Earn money by robbing the bank, jewelry store, train, museum, and more!",
    Duration = 15,
    Team = 2,
    OneShot = true
}
t1.CustomizeCar = Tree.new()
t1.CustomizeCar.Leaf = {
    Title = "Customize Your Car",
    Body = "Go to the garage in the city to customize your car.",
    Duration = 15,
    Team = 2
}
t1.Welcome:AddBranch(t1.Escape)
t1.Escape:AddBranch(t1.GetCar)
t1.GetCar:AddBranch(t1.GetCarDone)
t1.GetCar:AddBranch(t1.BankRobbery)
t1.BankRobbery:AddBranch(t1.BankRobberyDone)
t1.GetCar:AddBranch(t1.CustomizeCar)

local function CompleteTree(p3)
    p3.State = 4

    for i = 1, #p3.Branches do
        p3.Branches[i].State = 2
    end
end

local function GetDeepestUnlocked(p4)
    assert(p4.State == 4 or p4.State == 2)

    if p4.State == 2 then
        return p4
    end

    if p4.State == 4 then
        for i = 1, #p4.Branches do
            local branch = p4.Branches[i]

            if branch.State == 2 and branch.Leaf.OneShot then
                return branch
            end
        end
    end

    local DeepestUnlocked
    local n1 = 0

    for i = 1, #p4.Branches do
        local branch = p4.Branches[i]

        if branch.State == 4 or branch.State == 2 then
            local DeepestUnlocked2 = GetDeepestUnlocked(branch)

            if DeepestUnlocked2 then
                local Depth = DeepestUnlocked2.Depth

                if n1 < Depth then
                    DeepestUnlocked = DeepestUnlocked2
                    n1 = Depth
                end
            end
        end
    end

    return DeepestUnlocked
end

local Tutorial
local t2 = {}
local v1 = false

local function ProcessMessage(message)
    Tutorial.Message.Inner.Title.Text = message.Title
    Tutorial.Message.Inner.Body.Text = message.Body
end

local function ProcessQueue()
    v1 = true

    if Tutorial.Icon.Visible then
        Tutorial.Icon:TweenPosition(UDim2.new(1, 0, 1, -266), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.5, true, function()
            Tutorial.Icon.Visible = false
        end)
        wait(0.5)
    else
        Tutorial.Icon.Position = UDim2.new(1, 0, 1, -266)
    end

    Tutorial.Message.Visible = true
    Tutorial.Message:TweenPosition(
        UDim2.new(1, -200, 1, -300),
        Enum.EasingDirection.Out,
        Enum.EasingStyle.Quad,
        0.5,
        true
    )

    while #t2 > 0 do
        local v2 = table.remove(t2, 1)

        Tutorial.Message.Inner.Title.Text = v2.Title
        Tutorial.Message.Inner.Body.Text = v2.Body
        wait(v2.Duration)
    end

    Tutorial.Message:TweenPosition(UDim2.new(1, 0, 1, -300), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.5, true, function()
        Tutorial.Message.Visible = false
    end)
    wait(0.5)
    Tutorial.Icon.Visible = true
    Tutorial.Icon:TweenPosition(UDim2.new(1, -40, 1, -266), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.5, true)
    v1 = false
end

local function ShowMessage(p5)
    table.insert(t2, p5)

    if not v1 then
        v1 = true
        spawn(ProcessQueue)
    end
end

local function ShowNextMessage()
    local Leaf = GetDeepestUnlocked(t1.Welcome).Leaf

    table.insert(t2, Leaf)

    if not v1 then
        v1 = true
        spawn(ProcessQueue)
    end
end

local function Complete(p6)
    p6:Complete()

    local Leaf = GetDeepestUnlocked(t1.Welcome).Leaf

    table.insert(t2, Leaf)

    if not v1 then
        v1 = true
        spawn(ProcessQueue)
    end
end

return {
    Init = function(p7)
        local em = p7.em

        Tutorial = p7.GetScreenGui("Tutorial")

        local Leaf = t1.Welcome.Leaf

        table.insert(t2, Leaf)

        if not v1 then
            v1 = true
            spawn(ProcessQueue)
        end

        t1.Welcome:Complete()

        local Leaf2 = GetDeepestUnlocked(t1.Welcome).Leaf

        table.insert(t2, Leaf2)

        if not v1 then
            v1 = true
            spawn(ProcessQueue)
        end

        local lastTime = tick()

        local function IconInputBegan(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                local now = tick()

                if now - lastTime < 0.5 then
                    return false
                end

                lastTime = now

                local Leaf = GetDeepestUnlocked(t1.Welcome).Leaf

                table.insert(t2, Leaf)

                if not v1 then
                    v1 = true
                    spawn(ProcessQueue)
                end
            end
        end

        local function IconMouseEnter(_)
            local now = tick()

            if now - lastTime < 0.5 then
                return false
            end

            lastTime = now

            local Leaf = GetDeepestUnlocked(t1.Welcome).Leaf

            table.insert(t2, Leaf)

            if not v1 then
                v1 = true
                spawn(ProcessQueue)
            end
        end

        Tutorial.Icon.InputBegan:Connect(IconInputBegan)
        Tutorial.Icon.MouseEnter:Connect(IconMouseEnter)

        function em.z5vbgm6l(p9, p10)
            for key, _ in next, p9 do
                local v3 = t1[key]

                if v3 and v3.State ~= 4 then
                    if p10 then
                        Tree:Complete()
                    else
                        Tree:Complete()

                        local Leaf = GetDeepestUnlocked(t1.Welcome).Leaf

                        table.insert(t2, Leaf)

                        if not v1 then
                            v1 = true
                            spawn(ProcessQueue)
                        end
                    end
                end
            end
        end
    end
}
