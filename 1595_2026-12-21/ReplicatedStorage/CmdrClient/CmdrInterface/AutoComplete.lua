local LocalPlayer = game:GetService("Players").LocalPlayer

return function(p1)
    local t1 = {
        SelectedItem = 0,
        Items = {},
        ItemOptions = {}
    }
    local Util = p1.Util
    local Value = LocalPlayer:WaitForChild("CmdrFrameValue").Value
    local Autocomplete = LocalPlayer:WaitForChild("CmdrAutocompleteGuiValue").Value:WaitForChild("Autocomplete")
    local TextButton = Autocomplete:WaitForChild("TextButton")
    local Title = Autocomplete:WaitForChild("Title")
    local Description = Autocomplete:WaitForChild("Description")
    local Entry = Value:WaitForChild("Entry")

    TextButton.Parent = nil

    local function SetText(title, field, name, p2)
        title.Visible = name ~= nil
        field.Text = name or ""

        if p2 then
            field.Size = UDim2.new(
                0,
                Util.GetTextSize(name or "", field, Vector2.new(1000, 1000), 1, 0).X,
                title.Size.Y.Scale,
                title.Size.Y.Offset
            )
        end
    end

    local function UpdateContainerSize()
        Autocomplete.Size = UDim2.new(
            0,
            math.max(Title.Field.TextBounds.X + Title.Field.Type.TextBounds.X, Autocomplete.Size.X.Offset),
            0,
            (math.min(
                Autocomplete.UIListLayout.AbsoluteContentSize.Y,
                Autocomplete.Parent.AbsoluteSize.Y - Autocomplete.AbsolutePosition.Y - 10
            ))
        )
    end

    local function UpdateInfoDisplay(p3)
        SetText(Title, Title.Field, p3.name, true)

        local Type = Title.Field.Type
        local Type2 = Title.Field.Type
        local v1 = p3.type and ": " .. p3.type:sub(1, 1):upper() .. p3.type:sub(2)

        Type.Visible = v1 ~= nil
        Type2.Text = v1 or ""

        local Label = Description.Label
        local description = p3.description

        Description.Visible = description ~= nil
        Label.Text = description or ""
        Description.Label.TextColor3 = p3.invalid and Color3.fromRGB(255, 73, 73) or Color3.fromRGB(255, 255, 255)
        Description.Size = UDim2.new(1, 0, 0, 40)

        while not Description.Label.TextFits do
            Description.Size += UDim2.new(0, 0, 0, 2)

            if Description.Size.Y.Offset > 500 then
                break
            end
        end

        task.wait()
        Autocomplete.UIListLayout:ApplyLayout()
        UpdateContainerSize()
    end

    function t1.Show(self, items, p5)
        p5 = p5 or {}

        for _, item in pairs(self.Items) do
            if item.gui then
                item.gui:Destroy()
            end
        end

        self.SelectedItem = 1
        self.Items = items
        self.Prefix = p5.prefix or ""
        self.LastItem = p5.isLast or false
        self.Command = p5.command
        self.Arg = p5.arg
        self.NumArgs = p5.numArgs
        self.IsPartial = p5.isPartial

        local n1 = 200

        for key, item in pairs(self.Items) do
            local str = item[1]
            local text = item[2]
            local clone = TextButton:Clone()

            clone.Name = str .. text
            clone.BackgroundTransparency = if key == self.SelectedItem then 0.5 else 1

            local v4, v6 = string.find(text:lower(), str:lower(), 1, true)

            if v4 == nil or v6 == nil then
                clone.Typed.Text = ""
                clone.Suggest.Text = text
            else
                clone.Typed.Text = string.rep(" ", v4 - 1) .. str
                clone.Suggest.Text = string.sub(text, 0, v4 - 1) .. string.rep(" ", #str) .. string.sub(text, v6 + 1)
            end

            clone.Parent = Autocomplete
            clone.LayoutOrder = key

            local v5 = math.max(clone.Typed.TextBounds.X, clone.Suggest.TextBounds.X) + 20

            if n1 < v5 then
                n1 = v5
            end

            item.gui = clone
        end

        Autocomplete.UIListLayout:ApplyLayout()

        local Text = Entry.TextBox.Text
        local v2 = Util.SplitString(Text)

        if Text:sub(#Text, #Text) == " " and not p5.at then
            v2[#v2 + 1] = "e"
        end

        table.remove(v2, #v2)

        local v3 = (p5.at and p5.at or #table.concat(v2, " ") + 1) * 7

        Autocomplete.Position = UDim2.new(
            0,
            Entry.TextBox.AbsolutePosition.X - 10 + v3,
            0,
            Entry.TextBox.AbsolutePosition.Y + 30
        ) - UDim2.new(0, Autocomplete.Parent.AbsolutePosition.X, 0, Autocomplete.Parent.AbsolutePosition.Y)
        Autocomplete.Size = UDim2.new(0, n1, 0, Autocomplete.UIListLayout.AbsoluteContentSize.Y)
        Autocomplete.Visible = true
        UpdateInfoDisplay(self.Items[1] and self.Items[1].options or p5)
    end

    function t1.GetSelectedItem(_)
        return if Autocomplete.Visible ~= false then t1.Items[t1.SelectedItem] else nil
    end

    function t1.Hide(_)
        Autocomplete.Visible = false
    end

    function t1.IsVisible(_)
        return Autocomplete.Visible
    end

    function t1.Select(self, p10)
        if not Autocomplete.Visible then
            return
        end

        self.SelectedItem += p10

        if self.SelectedItem > #self.Items then
            self.SelectedItem = 1
        elseif self.SelectedItem < 1 then
            self.SelectedItem = #self.Items
        end

        for selectedItem, item in pairs(self.Items) do
            item.gui.BackgroundTransparency = if selectedItem == self.SelectedItem then 0.5 else 1
        end

        Autocomplete.CanvasPosition = Vector2.new(
            0,
            (math.max(
                0,
                Title.Size.Y.Offset + Description.Size.Y.Offset + self.SelectedItem * TextButton.Size.Y.Offset - Autocomplete.Size.Y.Offset
            ))
        )

        if self.Items[self.SelectedItem] and self.Items[self.SelectedItem].options then
            UpdateInfoDisplay(self.Items[self.SelectedItem].options or {})
        end
    end

    Autocomplete.Parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(UpdateContainerSize)

    return t1
end
