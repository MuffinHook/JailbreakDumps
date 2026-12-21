local GuiService = game:GetService("GuiService")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
game:GetService("TextChatService")
local LocalPlayer = game:GetService("Players").LocalPlayer
local t1 = { Enum.UserInputType.MouseButton1, Enum.UserInputType.MouseButton2, Enum.UserInputType.Touch }
local Window = {
    Valid = true,
    AutoComplete = nil,
    ProcessEntry = nil,
    OnTextChanged = nil,
    Cmdr = nil,
    HistoryState = nil
}
local Value = LocalPlayer:WaitForChild("CmdrFrameValue").Value
local Line = Value:WaitForChild("Line")
local Entry = Value:WaitForChild("Entry")

Line.Parent = nil

function Window.UpdateLabel(self)
    Entry.TextLabel.Text = `{LocalPlayer.Name}{if self.Cmdr.PlaceName and self.Cmdr.PlaceName ~= "" then `@{self.Cmdr.PlaceName}` else ""}$`
end

function Window.GetLabel(_)
    return Entry.TextLabel.Text
end

function Window.UpdateWindowHeight(_)
    local v1 = Value.UIListLayout.AbsoluteContentSize.Y + 20

    Value.CanvasPosition = Vector2.new(0, (math.max(v1 - Value.AbsoluteWindowSize.Y, 0)))
end

function Window.AddLine(self, str, color)
    color = color or {}
    str = tostring(str)

    if typeof(color) == "Color3" then
        color = {
            Color = color
        }
    end

    if #str == 0 then
        Window:UpdateWindowHeight()

        return
    end

    local text = self.Cmdr.Util.EmulateTabstops(str or "nil", 8)
    local clone = Line:Clone()

    clone.Text = text
    clone.TextColor3 = color.Color or clone.TextColor3
    clone.RichText = color.RichText or false
    clone.TextWrapped = #str < 150
    clone.Parent = Value
end

function Window.IsVisible(self)
    return Value.Visible
end

local function SafeGetCore(p6)
    local ok, result = pcall(function()
        return StarterGui:GetCore(p6)
    end)

    if ok then
        return result
    end

    return true
end

local function SafeSetCore(p7, PreviousChatActive)
    pcall(function()
        return StarterGui:SetCore(p7, PreviousChatActive)
    end)
end

function Window.SetVisible(self, visible)
    Value.Visible = visible

    if visible then
        local chatActiveName = "ChatActive"
        local ok, result = pcall(function()
            return StarterGui:GetCore(chatActiveName)
        end)

        self.PreviousChatActive = not ok or result

        local v2 = "ChatActive"
        local PreviousChatActive = false
        pcall(function()
            return StarterGui:SetCore(v2, PreviousChatActive)
        end)

        Entry.TextBox:CaptureFocus()
        task.wait()
        self:SetEntryText("")

        if self.Cmdr.ActivationUnlocksMouse then
            self.PreviousMouseBehavior = UserInputService.MouseBehavior
            UserInputService.MouseBehavior = Enum.MouseBehavior.Default
        end
    else
        local chatActiveName = "ChatActive"
        local ok, result = pcall(function()
            return StarterGui:GetCore(chatActiveName)
        end)

        if ok and not result then
            local PreviousChatActive = self.PreviousChatActive
            local chatActiveName = "ChatActive"
            pcall(function()
                return StarterGui:SetCore(chatActiveName, PreviousChatActive)
            end)
        end

        Entry.TextBox:ReleaseFocus()
        self.AutoComplete:Hide()

        if self.PreviousMouseBehavior then
            UserInputService.MouseBehavior = self.PreviousMouseBehavior
            self.PreviousMouseBehavior = nil
        end
    end
end

function Window.Hide(self)
    return self:SetVisible(false)
end

function Window.Show(self)
    return self:SetVisible(true)
end

function Window.SetEntryText(self, text)
    Entry.TextBox.Text = text

    if self:IsVisible() then
        Entry.TextBox:CaptureFocus()
        Entry.TextBox.CursorPosition = #text + 1
        Window:UpdateWindowHeight()
    end
end

function Window.GetEntryText(self)
    return Entry.TextBox.Text:gsub("\t", "")
end

function Window.SetIsValidInput(self, valid, errorText)
    Entry.TextBox.TextColor3 = valid and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(255, 73, 73)
    self.Valid = valid
    self._errorText = errorText
end

function Window.HideInvalidState(_)
    Entry.TextBox.TextColor3 = Color3.fromRGB(255, 255, 255)
end

function Window.LoseFocus(self, enterPressed)
    local Text = Entry.TextBox.Text

    self:ClearHistoryState()

    if Value.Visible and not GuiService.MenuIsOpen and not UserInputService.TouchEnabled then
        Entry.TextBox:CaptureFocus()
    elseif GuiService.MenuIsOpen and Value.Visible then
        self:Hide()
    end

    if enterPressed and self.Valid then
        wait()
        self:SetEntryText("")
        self.ProcessEntry(Text)
    elseif enterPressed then
        self:AddLine(self._errorText, Color3.fromRGB(255, 153, 153))
    end
end

function Window.TraverseHistory(self, vertical)
    local History = self.Cmdr.Dispatcher:GetHistory()

    if self.HistoryState == nil then
        self.HistoryState = {
            Position = #History + 1,
            InitialText = self:GetEntryText()
        }
    end

    self.HistoryState.Position = math.clamp(self.HistoryState.Position + vertical, 1, #History + 1)
    self:SetEntryText(self.HistoryState.Position == #History + 1 and self.HistoryState.InitialText
        or History[self.HistoryState.Position])
end

function Window.ClearHistoryState(self)
    self.HistoryState = nil
end

function Window.SelectVertical(self, vertical)
    if self.AutoComplete:IsVisible() and not self.HistoryState then
        self.AutoComplete:Select(vertical)
    else
        self:TraverseHistory(vertical)
    end
end

local lastTime = 0
local n1 = 0

function Window.BeginInput(self, input, gameProcessed)
    if GuiService.MenuIsOpen then
        self:Hide()
    end

    if gameProcessed and self:IsVisible() == false then
        return
    end

    if self.Cmdr.ActivationKeys[input.KeyCode] then
        if self.Cmdr.MashToEnable and not self.Cmdr.Enabled then
            if tick() - lastTime < 1 then
                if n1 >= 5 then
                    return self.Cmdr:SetEnabled(true)
                end

                n1 += 1
            else
                n1 = 1
            end

            lastTime = tick()
        elseif self.Cmdr.Enabled then
            self:SetVisible(not self:IsVisible())
            wait()
            self:SetEntryText("")

            if GuiService.MenuIsOpen then
                self:Hide()
            end
        end
    elseif self.Cmdr.Enabled ~= false and self:IsVisible() then
        if self.Cmdr.HideOnLostFocus and table.find(t1, input.UserInputType) then
            local Position = input.Position
            local AbsolutePosition = Value.AbsolutePosition
            local AbsoluteSize = Value.AbsoluteSize

            if Position.X < AbsolutePosition.X
                or Position.X > AbsolutePosition.X + AbsoluteSize.X
                or Position.Y < AbsolutePosition.Y
                or Position.Y > AbsolutePosition.Y + AbsoluteSize.Y then
                self:Hide()
            end
        elseif input.KeyCode == Enum.KeyCode.Down then
            self:SelectVertical(1)
        elseif input.KeyCode == Enum.KeyCode.Up then
            self:SelectVertical(-1)
        elseif input.KeyCode == Enum.KeyCode.Return then
            wait()
            self:SetEntryText(self:GetEntryText():gsub("\n", ""):gsub("\r", ""))
        elseif input.KeyCode == Enum.KeyCode.Tab then
            local SelectedItem = self.AutoComplete:GetSelectedItem()
            local EntryText = self:GetEntryText()

            if not SelectedItem or EntryText:sub(#EntryText, #EntryText):match("%s") and self.AutoComplete.LastItem then
                wait()
                self:SetEntryText(self:GetEntryText())

                return
            end

            local rawSegment = SelectedItem[2]
            local v3 = true
            local Command = self.AutoComplete.Command
            local Alias

            if Command then
                local Arg = self.AutoComplete.Arg

                Alias = Command.Alias
                v3 = self.AutoComplete.NumArgs ~= #Command.ArgumentDefinitions and self.AutoComplete.IsPartial == false

                local Arguments = Command.Arguments

                for i = 1, #Arguments do
                    local argument = Arguments[i]
                    local RawSegments = argument.RawSegments

                    if argument == Arg then
                        RawSegments[#RawSegments] = rawSegment
                    end

                    local v4 = argument.Prefix .. table.concat(RawSegments, ",")

                    if v4:find(" ") or v4 == "" then
                        v4 = ("%q"):format(v4)
                    end

                    Alias = ("%s %s"):format(Alias, v4)

                    if argument == Arg then
                        wait()
                        self:SetEntryText(Alias .. (if v3 then " " else ""))

                        return
                    end
                end
            else
                Alias = rawSegment
            end

            wait()
            self:SetEntryText(Alias .. (if v3 then " " else ""))
        else
            self:ClearHistoryState()
        end
    elseif self:IsVisible() then
        self:Hide()
    end
end

Entry.TextBox.FocusLost:Connect(function(enterPressed)
    return Window:LoseFocus(enterPressed)
end)
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    return Window:BeginInput(input, gameProcessed)
end)
Entry.TextBox:GetPropertyChangedSignal("Text"):Connect(function()
    Value.CanvasPosition = Vector2.new(0, Value.AbsoluteCanvasSize.Y)

    if Entry.TextBox.Text:match("\t") then
        Entry.TextBox.Text = Entry.TextBox.Text:gsub("\t", "")
    elseif Window.OnTextChanged then
        return Window.OnTextChanged(Entry.TextBox.Text)
    end
end)
Value.ChildAdded:Connect(function()
    task.defer(Window.UpdateWindowHeight)
end)

return Window
