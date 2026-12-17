P = game:GetService("Players")
ReplicatedStorage = game:GetService("ReplicatedStorage")
RunService = game:GetService("RunService")
UserInputService = game:GetService("UserInputService")
TweenService = game:GetService("TweenService")
TextChatService = game:GetService("TextChatService")
CharacterEvents = ReplicatedStorage:WaitForChild("CharacterEvents")
Struggle = CharacterEvents:WaitForChild("Struggle")
GrabEvents = ReplicatedStorage:WaitForChild("GrabEvents")
PlayerEvents = ReplicatedStorage:WaitForChild("PlayerEvents")
StickyPartEvent = PlayerEvents:WaitForChild("StickyPartEvent")
SetNetworkOwner = GrabEvents:WaitForChild("SetNetworkOwner")
GameCorrectionEvents = ReplicatedStorage:WaitForChild("GameCorrectionEvents")
AC = GameCorrectionEvents:WaitForChild("GameCorrectionsNotify")
AutoBreakPCL = false
AntiPaintEnabled = false
Deaths = 0
LocalPlayer = P.LocalPlayer
char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
toysFolder = workspace:FindFirstChild(LocalPlayer.Name .. "SpawnedInToys")
AntiBlobman = false

LocalPlayer.CharacterAdded:Connect(function(character)
	char = character
	Deaths = Deaths + 1

	if Deaths < 2 and AutoBreakPCL then
		task.wait(0.25)
		character:WaitForChild("Humanoid").Health = 0
	else
		Deaths = 0
	end

	if AntiPaintEnabled then
		if character:WaitForChild("HumanoidRootPart", 5) then
			for _, v26 in character:GetChildren() do
				if v26:IsA("Part") then
					v26.CanTouch = false
				end
			end
		end
	end

	if AntiBlobman then
		local humanoidRootPart = character:WaitForChild("HumanoidRootPart", 5)

		if humanoidRootPart then
			if humanoidRootPart:FindFirstChild("RootAttachment") then
				task.wait(0.1)
				humanoidRootPart.RootAttachment:Destroy()
				Instance.new("Folder", humanoidRootPart).Name = "RootAttachment"
			end
		end
	end
end)

SpawnToy = function(arg, arg2)
	task.spawn(function()
		ReplicatedStorage.MenuToys.SpawnToyRemoteFunction:InvokeServer(arg, arg2, Vector3.zero)
	end)
end

GetPlot = function()
	if not workspace.PlotItems.PlayersInPlots:FindFirstChild(LocalPlayer.Name) then
		return false
	end

	for _, v26 in workspace.Plots:GetChildren() do
		local thisPlotsOwners = v26:FindFirstChild("PlotSign"):FindFirstChild("ThisPlotsOwners")

		if thisPlotsOwners then
			for _, v27 in thisPlotsOwners:GetChildren() do
				if v27.Value ~= LocalPlayer.Name then
					continue
				end
				local v28 = workspace.PlotItems:FindFirstChild(v26.Name)
				if v28 then
					return true, v28
				end
			end
		end
	end

	return false
end

NewToy = function(arg, arg2)
	if not arg or not arg2 then
		return nil
	end

	repeat
		task.wait()
	until LocalPlayer.CanSpawnToy.Value

	local now2 = tick()
	local v26 = nil

	task.spawn(function()
		while true do
			task.spawn(function()
				ReplicatedStorage.MenuToys.SpawnToyRemoteFunction:InvokeServer(arg, arg2, Vector3.zero)
			end)

			task.wait(0.1)
			if not (v26 or tick() - now2 > 1.5) then
				continue
			end
			break
		end
	end)

	local v27, v28 = GetPlot()
	if v27 and v28 then
		v26 = v28:WaitForChild(arg, 1.5)
		return v26
	end
	v26 = toysFolder:WaitForChild(arg, 1.5)
	return v26
end

DestroyT = function(arg)
	ReplicatedStorage.MenuToys.DestroyToy:FireServer(arg or toysFolder:FindFirstChildWhichIsA("Model"))
end

GetCharPart = function(arg, arg2)
	if arg and arg2 then
		local v26 = arg:WaitForChild(arg2, 1)
		if v26 then
			return v26
		end
		return nil
	end

	return nil
end

GetHRH = function(arg)
	if arg then
		return arg:FindFirstChild("Head"), arg:FindFirstChild("HumanoidRootPart"), (arg:FindFirstChild("Humanoid"))
	end
end

Teleport = function(arg, arg2, arg3)
	if arg and arg2 and arg3 then
		arg.CFrame = arg2 * arg3
		arg.Velocity = Vector3.zero
		arg.RotVelocity = Vector3.zero
	end
end

Ownerboat = function(arg)
	if not arg then
		return nil
	end
	SetNetworkOwner:FireServer(arg, arg.CFrame)
	if arg:FindFirstChild("PartOwner") and arg.PartOwner.Value == LocalPlayer.Name then
		return arg.PartOwner
	end
	return nil
end

UnGrab = function(arg)
	GrabEvents.DestroyGrabLine:FireServer(arg)
end

WhoGrabbinMeConn = nil
WhitelistedPlayer = nil
PC = nil
KC = nil
Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/deividcomsono/Obsidian/main/Library.lua"))()
ThemeManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/deividcomsono/Obsidian/main/addons/ThemeManager.lua"))()
SaveManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/deividcomsono/Obsidian/main/addons/SaveManager.lua"))()
Options = Library.Options
Toggles = Library.Toggles
Library.ForceCheckbox = false
Library.ShowToggleFrameInKeybinds = true

Window = Library:CreateWindow({
	Title = "Nil'e / v2.1.1",
	CornerRadius = 8,
	Footer = "print(" .. "\"Hello " .. LocalPlayer.DisplayName .. "!\")",
	NotifySide = "Right",
	ShowCustomCursor = false,
	Size = UDim2.fromOffset(600, 510),
	Center = true,
	AutoShow = true,
})
Tabs = {
	Target = Window:AddTab("Targets", "locate-fixed"),
	["UI Settings"] = Window:AddTab("Settings", "cog"),
}

TR = Tabs.Target:AddLeftGroupbox("Target List", "users")
WLS = Tabs.Target:AddLeftGroupbox("Whitelist", "user-star")
LTR = Tabs.Target:AddRightTabbox("Loop Targets")
LTRNB = LTR:AddTab("Non Blobman", "bot-off")
LTRB = LTR:AddTab("Blobman", "bot")
TRTB = Tabs.Target:AddRightTabbox("TargetInteraction")
CTR = TRTB:AddTab("Interaction", "gamepad")
TRT = TRTB:AddTab("Target Toys", "tool-case")
BG = Tabs["UI Settings"]:AddRightGroupbox("Background", "image-up")
CONFIG = Tabs["UI Settings"]:AddRightTabbox("ConfigTabbox")
IMPORT = CONFIG:AddTab("Import", "file-down")
EXPORT = CONFIG:AddTab("Export", "file-up")

AntiKickOffsetX = 0
AntiKickOffsetY = 0
AntiKickOffsetZ = 0.1
AntiKickRotationX = 90
AntiKickRotationY = 111
AntiKickRotationZ = 0
AntiKickEnabled = false
AntiKickItem = "NinjaShuriken"
AntiKickSticked = false
AutoGucciEnabled = false

KickCount = 0
PacketMultipler = 50000
UpdateTable = function()
	local tbl6 = {}

	for _, v27 in P:GetPlayers() do
		if v27 ~= LocalPlayer then
			table.insert(tbl6, v27.DisplayName .. " [" .. v27.Name .. "]")
		end
	end

	return tbl6
end

GetFirstTarget = function()
	local v27 = table.pack(O_1())
	if v27[1] then
		return v27[3]
	end
end

AllTargets = {}
AllWhitelisted = {}
WhitelistedPlayer = nil
AutoLineLagEnabled = false
AutoWhitelistFriendsEnabled = false

P.PlayerAdded:Connect(function(player)
	PC:SetText("Players: " .. #P:GetPlayers() .. "/25")
	Options.SelectPosePlayer:SetValues(UpdateTable())
	Options.TargetsDropdown:SetValues(UpdateTable())
	Options.TargetsDropdown:SetValue(Options.TargetsDropdown:GetActiveValues())

	for _, v27 in AllTargets, nil, nil do
		if v27 == player then
			Library:Notify({
				Title = "Nil'e",
				Description = "Target " .. v27.DisplayName .. " [" .. v27.Name .. "] Joined",
				Time = 3,
				BigIcon = "locate",
			})

			if AutoLineLagEnabled then
				Toggles.LagServer:SetValue(true)
			end
		end
	end

	Options.WhitelistedPlayersDropdown:SetValues(UpdateTable())
	Options.WhitelistedPlayersDropdown:SetValue(Options.WhitelistedPlayersDropdown:GetActiveValues())

	for _, v27 in AllWhitelisted, nil, nil do
		if v27 == player then
			Library:Notify({
				Title = "Nil'e",
				Description = "Whitelisted " .. v27.DisplayName .. " [" .. v27.Name .. "] Joined",
				Time = 3,
				BigIcon = "user-star",
			})
		end
	end

	if AutoWhitelistFriendsEnabled and LocalPlayer:IsFriendsWithAsync(player.UserId) then
		local tbl6 = {}
		table.insert(tbl6, player.DisplayName .. " [" .. player.Name .. "]")

		for _, v27 in AllWhitelisted, nil, nil do
			table.insert(tbl6, v27.DisplayName .. " [" .. v27.Name .. "]")
		end

		Library:Notify({
			Title = "Nil'e",
			Description = "Friend: " .. player.DisplayName .. " [" .. player.Name .. "] Joined",
			Time = 3,
			BigIcon = "user-star",
		})

		Options.WhitelistedPlayersDropdown:SetValue(tbl6)
	end
end)

P.PlayerRemoving:Connect(function(player)
	PC:SetText("Players: " .. #P:GetPlayers() .. "/25")
	Options.SelectPosePlayer:SetValues(UpdateTable())
	Options.TargetsDropdown:SetValues(UpdateTable())

	for _, v27 in AllTargets, nil, nil do
		if v27 == player then
			Library:Notify({
				Title = "Nil'e",
				Description = "Target " .. v27.DisplayName .. " [" .. v27.Name .. "] Left",
				Time = 3,
				BigIcon = "locate-off",
			})
		end
	end

	Options.WhitelistedPlayersDropdown:SetValues(UpdateTable())

	for _, v27 in AllWhitelisted, nil, nil do
		if v27 == player then
			Library:Notify({
				Title = "Nil'e",
				Description = "Whitelisted " .. v27.DisplayName .. " [" .. v27.Name .. "] Left",
				Time = 3,
				BigIcon = "user-x",
			})
		end
	end
end)

TR:AddDropdown("TargetsDropdown", {
	Text = "Select Targets",
	Values = UpdateTable(),
	Default = nil,
	Multi = true,
	AllowNull = true,
	MaxVisibleDropdownItems = 15,
	Callback = function(arg)
		table.clear(AllTargets)

		for k in arg, nil, nil do
			local match = k:match("%[(.-)%]")
			local v27 = nil

			if match then
				v27 = P:FindFirstChild(match)
			end

			table.insert(AllTargets, v27)
		end
	end,
})

TR:AddCheckbox("AutoLineLagToggle", {
	Text = "Auto Line Lag",
	Default = false,
	Callback = function(arg)
		AutoLineLagEnabled = arg
	end,
})

TR:AddLabel("Add To Target List"):AddKeyPicker("STOM", {
	Default = "None",
	Callback = function()
		local mouse = LocalPlayer:GetMouse()
		local parent = mouse.Target and mouse.Target.Parent and P:FindFirstChild(mouse.Target.Parent.Name)

		if parent then
			local v27 = LocalPlayer
			parent = P:FindFirstChild(mouse.Target.Parent.Name) ~= v27
		end

		if parent then
			local v27 = P:FindFirstChild(mouse.Target.Parent.Name)
			local tbl6 = {}
			table.insert(tbl6, v27.DisplayName .. " [" .. v27.Name .. "]")

			for _, v28 in AllTargets, nil, nil do
				table.insert(tbl6, v28.DisplayName .. " [" .. v28.Name .. "]")
			end

			Library:Notify({
				Title = "Nil'e",
				Description = "New Target: " .. v27.DisplayName .. " [" .. v27.Name .. "]",
				Time = 3,
				BigIcon = "locate-fixed",
			})

			Options.TargetsDropdown:SetValue(tbl6)
		end
	end,
})

ViewTarget = false

TR:AddToggle("ViewTargetToggle", {
	Text = "View Target",
	Default = false,
	Callback = function(arg)
		ViewTarget = arg

		if ViewTarget then
			while ViewTarget and task.wait() do
				local v27 = GetFirstTarget()

				if v27 and v27.Character then
					local v28 = GetCharPart(v27.Character, "Humanoid")

					if v28 then
						workspace.CurrentCamera.CameraSubject = v28
					end
				end
			end
		else
			task.wait(0.01)

			if char then
				local v27 = GetCharPart(char, "Humanoid")

				if v27 then
					workspace.CurrentCamera.CameraSubject = v27
				end
			end
		end
	end,
}):AddKeyPicker("ViewTargetBind", {
	Default = "None",
	Callback = function()
		if ViewTarget then
			Library:Notify({ Title = "Nil'e", Description = "View Target Off", Time = 1.5, BigIcon = "info" })
			Toggles.ViewTargetToggle:SetValue(false)
		else
			Library:Notify({ Title = "Nil'e", Description = "View Target On", Time = 1.5, BigIcon = "info" })
			Toggles.ViewTargetToggle:SetValue(true)
		end
	end,
})

TPToTargetButton = TR:AddButton({
	Text = "TP To Target",
	Func = function()
		local v27 = GetFirstTarget()

		if char and v27 and v27.Character then
			local v28 = GetCharPart(char, "HumanoidRootPart")
			local v29 = GetCharPart(v27.Character, "HumanoidRootPart")

			if v28 and v29 then
				v28.CFrame = v29.CFrame * CFrame.new(0, 0, 3)
			end
		end
	end,
})

TPToTargetButton:AddKeyPicker("TPToTargetBind", { Default = "None", Mode = "Press" })

TR:AddButton({
	Text = "Clear Target List",
	Func = function()
		Options.TargetsDropdown:SetValue({})
	end,
})

WLS:AddDropdown("WhitelistedPlayersDropdown", {
	Text = "Select Players",
	Values = UpdateTable(),
	Default = nil,
	Multi = true,
	AllowNull = true,
	MaxVisibleDropdownItems = 15,
	Callback = function(arg)
		table.clear(AllWhitelisted)

		for k in arg, nil, nil do
			local match = k:match("%[(.-)%]")
			local v27 = nil

			if match then
				v27 = P:FindFirstChild(match)
			end

			table.insert(AllWhitelisted, v27)
		end
	end,
})

WLS:AddCheckbox("AutoWhitelistFriendsToggle", {
	Text = "Auto Whitelist Friends",
	Default = false,
	Callback = function(arg)
		AutoWhitelistFriendsEnabled = arg
	end,
})

WLS:AddLabel("Add Whitelisted Player"):AddKeyPicker("SWOM", {
	Default = "None",
	Callback = function()
		local mouse = LocalPlayer:GetMouse()
		local parent = mouse.Target and mouse.Target.Parent and P:FindFirstChild(mouse.Target.Parent.Name)

		if parent then
			local v27 = LocalPlayer
			parent = P:FindFirstChild(mouse.Target.Parent.Name) ~= v27
		end

		if parent then
			local v27 = P:FindFirstChild(mouse.Target.Parent.Name)
			local tbl6 = {}
			table.insert(tbl6, v27.DisplayName .. " [" .. v27.Name .. "]")

			for _, v28 in AllWhitelisted, nil, nil do
				table.insert(tbl6, v28.DisplayName .. " [" .. v28.Name .. "]")
			end

			Library:Notify({
				Title = "Nil'e",
				Description = "New Whitelisted: " .. v27.DisplayName .. " [" .. v27.Name .. "]",
				Time = 3,
				BigIcon = "user-star",
			})

			Options.WhitelistedPlayersDropdown:SetValue(tbl6)
		end
	end,
})

WLS:AddButton({
	Text = "Clear Whitelist",
	Func = function()
		Options.WhitelistedPlayersDropdown:SetValue({})
	end,
})

WLS:AddDivider()
WhitelistAntiGrabMode = "Default"
WhitelistAntiGrabEnabled = false
WhitelistAntiBurnEnabled = false
WhitelistAntiKickEnabled = false
WhitelistAntiKickTable = {}

WLS:AddDropdown("WhitelistAntiGrabModeDropdown", {
	Text = "Anti Grab Mode",
	Values = { "Default", "Bring" },
	Default = "Default",
	Multi = false,
	Callback = function(arg)
		WhitelistAntiGrabMode = arg
	end,
})

WLS:AddToggle("WhitelistAntiGrabToggle", {
	Text = "Anti Grab",
	Default = false,
	Callback = function(arg)
		WhitelistAntiGrabEnabled = arg
		local v27

		while WhitelistAntiGrabEnabled and task.wait() do
			for _, v28 in AllWhitelisted, nil, nil do
				if char and v28.Character then
					local v29, v30, v31 = GetHRH(char)
					local v32, v33, v34 = GetHRH(v28.Character)

					if v30 and v31 and v31.Health > 0 and v32 and v34 and v34.Health > 0 then
						if v32:FindFirstChild("PartOwner") and v32.PartOwner.Value ~= LocalPlayer.Name then
							while WhitelistAntiGrabEnabled and task.wait() and v28 and v28:FindFirstChild("IsHeld") and v28.IsHeld.Value and v32 and v34 and v34.Health > 0 and v30 and v31 and v31.Health > 0 do
								if v34 and v34.Health > 0 and v32 and v32:FindFirstChild("PartOwner") and v32.PartOwner.Value ~= LocalPlayer.Name then
									local cFrame = v30.CFrame
									local now2 = tick()

									while true do
										task.wait()

										if (v30.Position - v32.Position).Magnitude > 20 then
											Teleport(v30, v32.CFrame, CFrame.new(0, -8, 0))
										end

										v27 = Ownerboat(v32)
										if not (not WhitelistAntiGrabEnabled or not v32 or not v34 or v34.Health <= 0 or not v30 or not v31 or v31.Health <= 0 or v27 or tick() - now2 > 1.5) then
											continue
										end
										break
									end

									if v30 then
										Teleport(v30, cFrame, CFrame.new(0, 0, 0))
									end

									if v27 then
										if WhitelistAntiGrabMode == "Default" then
											GrabEvents.DestroyGrabLine:FireServer(v32)
										elseif WhitelistAntiGrabMode == "Bring" then
											Teleport(v32, cFrame, CFrame.new(0, 3, -3))
											GrabEvents.DestroyGrabLine:FireServer(v32)
										end

										task.wait(0.01)

										if v34 and v34.Health > 0 then
											v34.Sit = false
										end
									end
								end
							end
						end
					end
				end
			end
		end
	end,
})

WLS:AddToggle("WhitelistAntiBurnToggle", {
	Text = "Anti Burn",
	Default = false,
	Callback = function(arg)
		WhitelistAntiBurnEnabled = arg
		local v27

		while WhitelistAntiBurnEnabled and task.wait() do
			if char then
				local v28, v29, v30 = GetHRH(char)

				if v29 and v30 and v30.Health > 0 then
					for _, v31 in toysFolder:GetChildren() do
						if v31.Name == "WhitelistAntiBurn" then
							v31.Name = "иди нахуй отсюда"
							DestroyT(v31)
						end
					end

					local FireExtinguisher = NewToy("FireExtinguisher", v29.CFrame * CFrame.new(0, 15, 20))

					if FireExtinguisher then
						FireExtinguisher.Name = "WhitelistAntiBurn"

						task.spawn(function()
							if FireExtinguisher.Parent == toysFolder then
								local fireExtinguisher = LocalPlayer.PlayerGui.MenuGui.Menu.TabContents.ToyDestroy
								.Contents:WaitForChild("FireExtinguisher", 1)

								if fireExtinguisher then
									fireExtinguisher.Name = "WhitelistAntiBurn"
									fireExtinguisher.ViewItemButton.Season.Visible = true
									fireExtinguisher.ViewItemButton.Season.Text = "Whitelist Anti Burn"
								end
							end
						end)

						local soundPart = FireExtinguisher:WaitForChild("SoundPart", 1)
						local fakeButton = FireExtinguisher:WaitForChild("FakeButton", 1)

						if soundPart and fakeButton and fakeButton.Transparency == 1 then
							local now2 = tick()

							while true do
								task.wait()
								v27 = Ownerboat(soundPart)
								if not (not WhitelistAntiBurnEnabled or not v29 or not soundPart or (v29.Position - soundPart.Position).Magnitude > 20 or v27 or tick() - now2 > 1.5) then
									continue
								end
								break
							end

							if v27 then
								local bodyPosition = Instance.new("BodyPosition", soundPart)
								bodyPosition.Position = Vector3.new(0, 676767, 0)
								bodyPosition.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
								bodyPosition.D = 100

								while WhitelistAntiBurnEnabled and task.wait() and soundPart and soundPart.Parent and soundPart:FindFirstChild("PartOwner") and soundPart.PartOwner.Value == LocalPlayer.Name do
									for _, v31 in AllWhitelisted, nil, nil do
										if v31.Character then
											local v32, v33, v34 = GetHRH(v31.Character)

											if v33 and v34 and v34.Health > 0 then
												local firePlayerPart = v33:FindFirstChild("FirePlayerPart")

												if firePlayerPart and firePlayerPart:FindFirstChild("CanBurn") and firePlayerPart.CanBurn.Value then
													Teleport(soundPart, v33.CFrame, CFrame.new(-1.4, 5, 0))
													task.wait(0.01)
													local cframe = CFrame.new
													Teleport(soundPart, CFrame.new(0, 676767, 0), cframe(0, 0, 0))
													task.wait(0.01)
												end
											end
										end
									end
								end

								DestroyT(FireExtinguisher)
							else
								DestroyT(FireExtinguisher)
							end
						else
							DestroyT(FireExtinguisher)
						end
					end
				end
			end
		end
	end,
})

WLS:AddToggle("WhitelistAntiKickToggle", {
	Text = "Anti Kick",
	Default = false,
	Callback = function(arg)
		WhitelistAntiKickEnabled = arg
		local v27

		while WhitelistAntiKickEnabled and task.wait() do
			for _, v28 in AllWhitelisted, nil, nil do
				if not (AntiKickEnabled and not AntiKickSticked) then
					if char and v28.Character then
						local v29, v30, v31 = GetHRH(char)
						local v32, v33, v34 = GetHRH(v28.Character)

						if v30 and v31 and v31.Health > 0 and v33 and v33:FindFirstChild("FirePlayerPart") and v34 and v34.Health > 0 then
							local firePlayerPart = v33:FindFirstChild("FirePlayerPart")

							if not table.find(WhitelistAntiKickTable, v28.Name .. "AntiKick") and WhitelistAntiKickEnabled then
								local v35 = NewToy(AntiKickItem, v30.CFrame * CFrame.new(3, 5, 17))

								if v35 then
									task.spawn(function()
										if v35.Parent == toysFolder then
											local v36 = LocalPlayer.PlayerGui.MenuGui.Menu.TabContents.ToyDestroy
											.Contents:WaitForChild(AntiKickItem, 1)

											if v36 then
												v36.Name = v28.Name .. "AntiKick"
												v36.ViewItemButton.Season.Visible = true
												v36.ViewItemButton.Season.Text = v28.DisplayName
											end
										end
									end)

									v35.Name = v28.Name .. "AntiKick"
									local stickyPart = v35:WaitForChild("StickyPart", 1)

									if stickyPart then
										local stickyWeld = stickyPart:WaitForChild("StickyWeld", 1)
										local v36 = nil

										for _, v37 in v35:GetChildren() do
											if v37:IsA("Part") and v37.CanQuery then
												v36 = v37
												break
											else
												v36 = nil
											end
										end

										if stickyWeld and v36 then
											local now2 = tick()

											while true do
												task.wait()
												v27 = Ownerboat(v36)
												if not (not WhitelistAntiKickEnabled or not v30 or not v31 or v31.Health <= 0 or not v36 or not v36.Parent or (v30.Position - v36.Position).Magnitude > 20 or tick() - now2 > 1 or v27) then
													continue
												end
												break
											end

											if v27 and stickyPart and stickyPart.Parent and firePlayerPart and v34 and v34.Health > 0 then
												local cframe = CFrame.Angles
												local rad = math.rad
												local v37 = AntiKickRotationZ
												StickyPartEvent:FireServer(stickyPart, firePlayerPart,
													CFrame.new(AntiKickOffsetX, AntiKickOffsetY, AntiKickOffsetZ) *
													cframe(math.rad(AntiKickRotationX), math.rad(AntiKickRotationY),
														rad(v37)))
												local now3 = tick()

												while true do
													task.wait()
													if not (not WhitelistAntiKickEnabled or not v34 or v34.Health <= 0 or not firePlayerPart or not v27 or not stickyWeld or not stickyWeld.Parent or stickyWeld.Part1 and stickyWeld.Part1 == firePlayerPart or tick() - now3 > 1) then
														continue
													end
													break
												end

												if v27 and firePlayerPart and v34 and v34.Health > 0 and stickyWeld and stickyWeld.Part1 and stickyWeld.Part1 == firePlayerPart then
													table.insert(WhitelistAntiKickTable, v28.Name .. "AntiKick")

													task.spawn(function()
														while WhitelistAntiKickEnabled and task.wait() and P:FindFirstChild(v28.Name) and v34 and v34.Health > 0 and firePlayerPart and v27 and stickyWeld and stickyWeld.Parent and stickyWeld.Part1 and stickyWeld.Part1 == firePlayerPart do
															for _, v38 in v35:GetChildren() do
																if v38:IsA("Part") or v38:IsA("MeshPart") then
																	v38.CanQuery = false
																end
															end
														end

														for k, v38 in WhitelistAntiKickTable, nil, nil do
															if v38 == v28.Name .. "AntiKick" then
																table.remove(WhitelistAntiKickTable, k)
															end
														end

														if v35 then
															DestroyT(v35)
														end
													end)
												else
													DestroyT(v35)
												end
											else
												DestroyT(v35)
											end
										else
											DestroyT(v35)
										end
									else
										DestroyT(v35)
									end
								end
							end
						end
					end

					continue
				end

				break
			end
		end
	end,
})

TargetsHeightNum = 10
LoopTargetMethod = "Kick [Faster]"
LoopTargetEnabled = false
AutoBreakGucci = false
BreakingNow = false
TargetsWalkSpeed = 16

LTRNB:AddDropdown("LoopTargetMethodDropdown", {
	Text = "Loop Method",
	Values = { "Kick [Faster]", "Kick [Slower]", "Network", "Kill", "Send To The Heaven", "Void" },
	Default = "Kick [Faster]",
	ValueImages = {
		["Kick [Faster]"] = "rabbit",
		["Kick [Slower]"] = "turtle",
		Network = "globe",
		Kill = "skull",
		["Send To The Heaven"] = "cloud-upload",
		Void = "arrow-down-from-line",
	},
	Multi = false,
	Callback = function(arg)
		LoopTargetMethod = arg
		Options.TargetsHeightSlider:SetVisible(false)
		Options.TargetsWalkSpeedSlider:SetVisible(false)

		if LoopTargetMethod ~= "Network" and LoopTargetMethod ~= "Kill" and LoopTargetMethod ~= "Void" and LoopTargetMethod ~= "Send To The Heaven" then
			Options.TargetsHeightSlider:SetVisible(true)
		elseif LoopTargetMethod == "Network" then
			Options.TargetsWalkSpeedSlider:SetVisible(true)
		end
	end,
})

LTRNB:AddSlider("TargetsHeightSlider", {
	Text = "Targets Height",
	Default = 10,
	Min = 5,
	Max = 15,
	Rounding = 0,
	Compact = true,
	Callback = function(arg)
		TargetsHeightNum = arg
	end,
})

LTRNB:AddSlider("TargetsWalkSpeedSlider", {
	Text = "WalkSpeed",
	Default = 16,
	Min = 16,
	Max = 100,
	Rounding = 0,
	Compact = true,
	Visible = false,
	Callback = function(arg)
		TargetsWalkSpeed = arg
	end,
})

LTRNB:AddToggle("LoopTargetToggle", {
	Text = "Loop Target",
	Default = false,
	Callback = function(arg)
		LoopTargetEnabled = arg

		for _, v27 in AllTargets, nil, nil do
			task.spawn(function()
				while LoopTargetEnabled and task.wait() do
					if v27 and v27.Character and LoopTargetMethod ~= "Network" and LoopTargetMethod ~= "Kill" and LoopTargetMethod ~= "Void" and LoopTargetMethod ~= "Send To The Heaven" then
						for _, v28 in v27.Character:GetChildren() do
							if v28:IsA("Part") or v28:IsA("MeshPart") then
								v28.CanCollide = false
								v28.Velocity = Vector3.zero
								v28.RotVelocity = Vector3.zero

								if v27.Character:FindFirstChild("Torso") and v27.Character:FindFirstChild("Humanoid") and v27.Character.Humanoid:FindFirstChild("Ragdolled") and v27.Character.Humanoid.Ragdolled.Value then
									if v28.Name == "Head" then
										v28.CFrame = v27.Character.Torso.CFrame * CFrame.new(0, 1.5, 0)
									elseif v28.Name == "Left Arm" then
										v28.CFrame = v27.Character.Torso.CFrame * CFrame.new(-1.5, 0, 0)
									elseif v28.Name == "Right Arm" then
										v28.CFrame = v27.Character.Torso.CFrame * CFrame.new(1.5, 0, 0)
									elseif v28.Name == "Left Leg" then
										v28.CFrame = v27.Character.Torso.CFrame * CFrame.new(-0.5, -2, 0)
									elseif v28.Name == "Right Leg" then
										v28.CFrame = v27.Character.Torso.CFrame * CFrame.new(0.5, -2, 0)
									end
								end
							end
						end
					end
				end
			end)
		end

		local v27, v28

		while LoopTargetEnabled do
			for k, v29 in AllTargets, nil, nil do
				if char then
					local v30, v31, v32 = GetHRH(char)

					if v30 and v31 and v32 and v32.Health > 0 and v29 and v29.Character and v29.InPlot and not v29.InPlot.Value then
						local v33, v34, v35 = GetHRH(v29.Character)

						if v33 and v34 and v35 and v35.Health > 0 then
							local cFrame = v31.CFrame
							local v36 = nil

							if AutoBreakGucci and not BreakingNow then
								local v37 = workspace:FindFirstChild(v29.Name .. "SpawnedInToys")

								if v37 then
									task.spawn(function()
										BreakingNow = true

										while v37 and LoopTargetEnabled and AutoBreakGucci and not AutoGucciEnabled and not v36 and task.wait() do
											for _, v38 in v37:GetChildren() do
												local vehicleSeat = v38:FindFirstChildOfClass("VehicleSeat")

												if vehicleSeat then
													for _, v39 in v38:GetChildren() do
														if v39:IsA("Part") or v39:IsA("MeshPart") then
															v39.CanCollide = false
															v39.CanTouch = false
														end
													end

													Teleport(vehicleSeat, v31.CFrame, CFrame.new(0, -5, 0))
													v31.Anchored = true
													task.wait()
													vehicleSeat:Sit(v32)

													for i = 1, 10 do
														if v32 and v32.Health > 0 and vehicleSeat and vehicleSeat.Parent and vehicleSeat.Occupant and vehicleSeat.Occupant == v32 then
															for _, v39 in char:GetChildren() do
																if v39.Name == "LocalCreatureControl" then
																	v39.Enabled = false
																end
															end

															if workspace:FindFirstChild("GrabParts") then
																workspace.GrabParts:Destroy()
															end

															if char:FindFirstChild("GrabbingScript") then
																char.GrabbingScript.Enabled = false
																task.wait()
																char.GrabbingScript.Enabled = true
															end

															v32.Sit = true
															task.wait()
															v32.Sit = false
														end
													end

													if v31 then
														v31.Velocity = Vector3.zero
														task.wait()
														v31.Anchored = fasle
													end
												end
											end
										end

										BreakingNow = false
									end)
								end
							end

							if (v31.Position - v34.Position).Magnitude > 20 and LoopTargetMethod ~= "Network" and LoopTargetMethod ~= "Kill" and LoopTargetMethod ~= "Void" and LoopTargetMethod ~= "Send To The Heaven" then
								while true do
									task.wait()
									Teleport(v31, v34.CFrame, CFrame.new(0, -8, 0))
									v36 = Ownerboat(v33)
									if not (not LoopTargetEnabled or not v31 or not v34 or not v33 or not v35 or v35.Health <= 0 or v36) then
										continue
									end
									break
								end

								if v31 then
									Teleport(v31, cFrame, CFrame.new(0, 0, 0))
								end

								if v36 then
									Teleport(v33, v31.CFrame, CFrame.new(0, TargetsHeightNum, 0))
								end
							end

							if LoopTargetMethod ~= "Network" and LoopTargetMethod ~= "Kill" and LoopTargetMethod ~= "Void" and LoopTargetMethod ~= "Send To The Heaven" then
								local n13 = k * 6.2831853071795862 / #AllTargets
								local n14 = math.cos(n13) * 10
								local n15 = math.sin(n13) * 10

								if v31 and v34 and not v34:FindFirstChild("LoopBodyPos") then
									local bodyPosition = Instance.new("BodyPosition", v34)
									bodyPosition.Position = v31.Position + Vector3.new(n14, TargetsHeightNum, n15)
									bodyPosition.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
									bodyPosition.D = 100
									bodyPosition.Name = "LoopBodyPos"
								end

								v34.LoopBodyPos.Position = v31.Position + Vector3.new(n14, TargetsHeightNum, n15)

								if v31 and v34 and not v34:FindFirstChild("LoopBodyGyro") then
									local bodyGyro = Instance.new("BodyGyro", v34)
									bodyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
									bodyGyro.D = 1000
									bodyGyro.P = 90000
									bodyGyro.Name = "LoopBodyGyro"
								end
							elseif v34 and v34:FindFirstChild("LoopBodyPos") and v34:FindFirstChild("LoopBodyGyro") then
								v34.LoopBodyPos:Destroy()
								v34.LoopBodyGyro:Destroy()
							end

							if LoopTargetMethod == "Kick [Faster]" then
								RagdollNow = true

								for i = 1, 2 do
									Ownerboat(v33)
								end

								if v32 and v32.MoveDirection == Vector3.zero then
									UnGrab(v33)
								end
							elseif LoopTargetMethod == "Kick [Slower]" then
								RagdollNow = true

								for i = 1, 2 do
									Ownerboat(v33)
								end

								if v32 and v32.MoveDirection == Vector3.zero then
									for i = 1, 2 do
										UnGrab(v33)
									end

									task.wait()
								end
							elseif LoopTargetMethod == "Network" then
								if not v33:FindFirstChild("PartOwner") or v33.PartOwner.Value ~= LocalPlayer.Name then
									while true do
										task.wait()
										Teleport(v31, v33.CFrame, CFrame.new(0, -1.5, 3))
										local v37 = Ownerboat(v33)
										if not (not LoopTargetEnabled or not v31 or not v33 or not v35 or v35.Health <= 0 or v37) then
											continue
										end
										break
									end

									if v31 then
										Teleport(v31, cFrame, CFrame.new(0, 0, 0))
									end
								end

								v35.Sit = false
								v35.WalkSpeed = TargetsWalkSpeed
								v35.JumpPower = TargetsJumpPower
							elseif LoopTargetMethod == "Kill" then
								local fallenPartsDestroyHeight = workspace.FallenPartsDestroyHeight

								while true do
									task.wait()
									Teleport(v31, v33.CFrame, CFrame.new(0, -1.5, 3))
									v27 = Ownerboat(v33)
									if not (not LoopTargetEnabled or not v31 or not v33 or not v35 or v35.Health <= 0 or v27) then
										continue
									end
									break
								end

								if v31 then
									Teleport(v31, cFrame, CFrame.new(0, 0, 0))
								end

								if v27 then
									local cframe = CFrame.new
									Teleport(v34, CFrame.new(0, -50000, 0), cframe(0, 0, 0))
									task.wait(0.1)
									workspace.FallenPartsDestroyHeight = -45000
									task.wait()
									workspace.FallenPartsDestroyHeight = fallenPartsDestroyHeight
								end

								task.wait(0.4)
							elseif LoopTargetMethod == "Send To The Heaven" then
								if not v33:FindFirstChild("PartOwner") or v33.PartOwner.Value ~= LocalPlayer.Name then
									while true do
										task.wait()
										Teleport(v31, v33.CFrame, CFrame.new(0, -1.5, 3))
										local v37 = Ownerboat(v33)
										if not (not LoopTargetEnabled or not v31 or not v33 or not v35 or v35.Health <= 0 or v37) then
											continue
										end
										break
									end

									if v31 then
										Teleport(v31, cFrame, CFrame.new(0, 0, 0))
									end
								end

								if not v33:FindFirstChild("Send To The Heaven") then
									local bodyVelocity = Instance.new("BodyVelocity", v33)
									bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
									bodyVelocity.Velocity = Vector3.new(0, 50, 0)
									bodyVelocity.Name = "Send To The Heaven"

									task.spawn(function()
										while v33 and v33.Parent and v33:FindFirstChild("PartOwner") and v33.PartOwner.Value == LocalPlayer.Name do
											task.wait()
										end

										if bodyVelocity then
											bodyVelocity:Destroy()
										end
									end)
								end
							elseif LoopTargetMethod == "Void" then
								if v34 and v34.Position.Y > -100 then
									while true do
										task.wait()
										Teleport(v31, v33.CFrame, CFrame.new(0, -1.5, 3))
										v28 = Ownerboat(v33)
										if not (not LoopTargetEnabled or not v31 or not v33 or not v35 or v35.Health <= 0 or v28) then
											continue
										end
										break
									end

									if v31 then
										Teleport(v31, cFrame, CFrame.new(0, 0, 0))
									end

									v28 = v28 and v34

									if v28 then
										v34.Velocity = Vector3.new(0, -100000000, 0)
										UnGrab(v33)
									end
								end
							end
						end
					end
				end
			end

			if #AllTargets > 1 then
				task.wait(0.01)
			else
				task.wait()
			end
		end

		RagdollNow = false

		for _, v29 in AllTargets, nil, nil do
			if v29 and v29.Character and v29.Character:FindFirstChild("LoopBodyPos", true) and v29.Character:FindFirstChild("LoopBodyGyro", true) then
				v29.Character:FindFirstChild("LoopBodyPos", true):Destroy()
				v29.Character:FindFirstChild("LoopBodyGyro", true):Destroy()
			end
		end
	end,
})

BlobmanLoopMethod = "Kick [Loop]"
AutoSitEnabled = false
BlobmanLoopTargetEnabled = false
RagdollTargetEnabled = false
RagdollNow = false

LTRB:AddDropdown("BlobmanLoopMethodDropdown", {
	Text = "Blobman Loop Method",
	Values = { "Kill", "Lock", "Kick [Instant]", "Kick [Loop]" },
	ValueImages = {
		Kill = "skull",
		Lock = "user-lock",
		["Kick [Instant]"] = "zap",
		["Kick [Loop]"] = "refresh-cw",
	},
	Default = "Kick [Loop]",
	Multi = false,
	Callback = function(arg)
		BlobmanLoopMethod = arg
	end,
})

LTRB:AddCheckbox("AutoSitToggle", {
	Text = "Auto Sit",
	Default = false,
	Callback = function(arg)
		AutoSitEnabled = arg

		while AutoSitEnabled and task.wait(0.05) do
			if char then
				local v27, v28, v29 = GetHRH(char)

				if v28 and v29 and v29.Health > 0 then
					if toysFolder:FindFirstChild("CreatureBlobman") then
						local vehicleSeat = toysFolder.CreatureBlobman:FindFirstChild("VehicleSeat")

						if vehicleSeat then
							vehicleSeat:Sit(v29)
						else
							DestroyT(toysFolder.CreatureBlobman)
						end
					else
						local CreatureBlobman = NewToy("CreatureBlobman", v28.CFrame * CFrame.new(0, 15, 20))

						if CreatureBlobman then
							local vehicleSeat = toysFolder.CreatureBlobman:WaitForChild("VehicleSeat", 1)

							if vehicleSeat and v29 then
								vehicleSeat:Sit(v29)
							else
								DestroyT(CreatureBlobman)
							end
						end
					end
				end
			end
		end
	end,
})

LTRB:AddToggle("BlobmanLoopTargetToggle", {
	Text = "Loop Target",
	Default = false,
	Callback = function(arg)
		BlobmanLoopTargetEnabled = arg
		local v27 = GetFirstTarget()

		task.spawn(function()
			while BlobmanLoopTargetEnabled and task.wait() do
				if v27 and v27.Character and LoopTargetMethod ~= "Kick [Instant]" then
					for _, v28 in v27.Character:GetChildren() do
						if v28:IsA("Part") or v28:IsA("MeshPart") then
							v28.Velocity = Vector3.zero
							v28.RotVelocity = Vector3.zero
						end
					end
				end
			end
		end)

		local seatPart

		while BlobmanLoopTargetEnabled and task.wait(0.01) do
			local v28 = GetFirstTarget()

			if char then
				local v29, v30, v31 = GetHRH(char)

				if v29 and v30 and v31 and v31.Health > 0 and v31.SeatPart and v31.SeatPart.Parent and v31.SeatPart.Parent:FindFirstChild("HumanoidCreature") then
					local parent = v31.SeatPart.Parent
					parent.HumanoidCreature:ChangeState(2)
					local blobmanSeatAndOwnerScript = parent:FindFirstChild("BlobmanSeatAndOwnerScript")
					local humanoidRootPart = parent:FindFirstChild("HumanoidRootPart")
					local leftDetector = parent:FindFirstChild("LeftDetector")

					if blobmanSeatAndOwnerScript and humanoidRootPart and leftDetector then
						local creatureGrab = blobmanSeatAndOwnerScript:FindFirstChild("CreatureGrab")
						local creatureRelease = blobmanSeatAndOwnerScript:FindFirstChild("CreatureRelease")
						local leftWeld = leftDetector:FindFirstChild("LeftWeld")

						if creatureGrab and creatureRelease and leftWeld and v28 and v28.Character then
							leftWeld.Enabled = false
							local v32, v33, flag7 = GetHRH(v28.Character)

							if v32 and v33 and flag7 and flag7.Health > 0 then
								if BlobmanLoopMethod ~= "Kill" and BlobmanLoopMethod ~= "Kick [Instant]" then
									if (v30.Position - v33.Position).Magnitude > 27.5 then
										local cFrame = v30.CFrame

										while true do
											Teleport(v30, v33.CFrame, CFrame.new(0, -1.5, 3))
											creatureGrab:FireServer(leftDetector, v33, leftWeld)
											task.wait(0.01)
											local flag8 = not BlobmanLoopTargetEnabled or not v30 or not v33 or not flag7 or
											flag7.Health <= 0 or not leftDetector or not leftWeld
											local flag9

											if flag8 then
												flag9 = flag8
											else
												flag9 = leftWeld.Attachment0 and leftWeld.Attachment0.Parent and
												leftWeld.Attachment0.Parent == v33
											end

											if not flag9 then
												continue
											end
											break
										end

										if v30 then
											Teleport(v30, cFrame, CFrame.new(0, 0, 0))
										end
									end

									if v30 and v33 and not v33:FindFirstChild("BlobmanLoopBodyPos") then
										local bodyPosition = Instance.new("BodyPosition", v33)

										if BlobmanLoopMethod == "Lock" then
											bodyPosition.Position = leftDetector.Position
										else
											bodyPosition.Position = v30.Position + Vector3.new(0, 25, 0)
										end

										bodyPosition.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
										bodyPosition.D = 100
										bodyPosition.Name = "BlobmanLoopBodyPos"
									elseif v30 and v33 and v33:FindFirstChild("BlobmanLoopBodyPos") then
										if BlobmanLoopMethod == "Lock" then
											v33.BlobmanLoopBodyPos.Position = leftDetector.Position
										else
											v33.BlobmanLoopBodyPos.Position = v30.Position + Vector3.new(0, 25, 0)
										end
									end
								elseif v33 and v33:FindFirstChild("BlobmanLoopBodyPos") then
									v33.BlobmanLoopBodyPos:Destroy()
								end

								if BlobmanLoopMethod == "Kill" then
									local cFrame = v30.CFrame
									local now2 = tick()

									while true do
										task.wait()
										Teleport(v30, v33.CFrame, CFrame.new(0, 5, 20))
										creatureGrab:FireServer(leftDetector, v33, leftWeld)
										if not (not BlobmanLoopTargetEnabled or not v30 or not v31 or not v31.SeatPart or not v33 or not flag7 or flag7.Health <= 0 or not leftDetector or not leftWeld or leftWeld.Attachment0 and leftWeld.Attachment0.Parent and leftWeld.Attachment0.Parent == v33 or tick() - now2 > 1.5) then
											continue
										end
										break
									end

									if v31 and v31.SeatPart and v31.SeatPart.Parent == parent and leftWeld and leftWeld.Attachment0 and leftWeld.Attachment0.Parent and leftWeld.Attachment0.Parent == v33 and flag7 then
										creatureRelease:FireServer(leftWeld)
										flag7:ChangeState("Dead")
									else
										task.wait(1.5)
									end

									if v30 then
										Teleport(v30, cFrame, CFrame.new(0, 0, 0))
									end
								elseif BlobmanLoopMethod == "Kick [Instant]" then
									local cFrame = v30.CFrame

									while true do
										task.wait()
										Teleport(v30, v32.CFrame, CFrame.new(0, -1.5, 10))
										seatPart = Ownerboat(v32)
										if not (not BlobmanLoopTargetEnabled or not v30 or not v32 or not flag7 or flag7.Health <= 0 or seatPart) then
											continue
										end
										break
									end

									seatPart = seatPart and v33 and v30 and v31 and v31.SeatPart

									if seatPart and v31.SeatPart.Parent == parent then
										UnGrab(v32)
										local bodyPosition = Instance.new("BodyPosition", v33)
										bodyPosition.Position = v33.Position + Vector3.new(0, 30, 0)
										bodyPosition.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
										bodyPosition.D = 100
										bodyPosition.Name = "InstantKickBodyPosition"
										local position = bodyPosition.Position

										while true do
											task.wait()
											Teleport(v30, v33.CFrame, CFrame.new(0, 0, 10))
											creatureGrab:FireServer(leftDetector, v33, leftWeld)
											if not (not BlobmanLoopTargetEnabled or not v30 or not v31 or not v31.SeatPart or not v33 or not flag7 or flag7.Health <= 0 or not leftDetector or not leftWeld or leftWeld.Attachment0 and leftWeld.Attachment0.Parent and leftWeld.Attachment0.Parent == v33) then
												continue
											end
											break
										end

										if v30 then
											Teleport(v30, cFrame, CFrame.new(0, 0, 0))

											if parent and parent:FindFirstChild("HumanoidCreature") then
												parent.HumanoidCreature:ChangeState(2)
											end
										end

										flag7 = v31 and v31.SeatPart and v31.SeatPart.Parent == parent and leftWeld and
										leftWeld.Attachment0 and leftWeld.Attachment0.Parent and
										leftWeld.Attachment0.Parent == v33 and flag7
										v32 = flag7 and v32

										if v32 then
											while BlobmanLoopTargetEnabled and v28 and v28.Character and v28.Character:FindFirstChild("HumanoidRootPart") and v28.Character.HumanoidRootPart == v33 and (v33.CFrame.Position - position).Magnitude < 5 do
												task.wait()
											end

											if bodyPosition then
												bodyPosition:Destroy()
											end
										end
									end
								elseif BlobmanLoopMethod == "Lock" then
									creatureGrab:FireServer(leftDetector, v33, leftWeld)
									creatureRelease:FireServer(leftWeld)
									flag7.Sit = true
									task.wait(0.01)
								elseif BlobmanLoopMethod == "Kick [Loop]" then
									RagdollNow = true
									creatureGrab:FireServer(leftDetector, v33, leftWeld)
									Ownerboat(v32)

									for i = 1, 2 do
										UnGrab(v32)
									end

									creatureRelease:FireServer(leftWeld)
									flag7.Sit = true
									task.wait(0.01)
								end
							end
						end
					end
				end
			end
		end

		RagdollNow = false

		if v27 and v27.Character and v27.Character:FindFirstChild("BlobmanLoopBodyPos", true) then
			v27.Character:FindFirstChild("BlobmanLoopBodyPos", true):Destroy()
		end
	end,
})

CTR:AddToggle("RagdollTargetToggle", {
	Text = "Ragdoll Target",
	Default = false,
	Callback = function(arg)
		RagdollTargetEnabled = arg
		local v27

		while RagdollTargetEnabled and task.wait() do
			if char and not LocalPlayer.InPlot.Value then
				local v28, v29, v30 = GetHRH(char)

				if v28 and v29 and v30 and v30.Health > 0 then
					for _, v31 in toysFolder:GetChildren() do
						if v31.Name == "PalletLightBrown" or v31.Name == "RagdollTarget" then
							v31.Name = "иди нахуй отсюда"
							DestroyT(v31)
						end
					end

					local PalletLightBrown = NewToy("PalletLightBrown", v29.CFrame * CFrame.new(0, 15, 20))

					if PalletLightBrown then
						PalletLightBrown.Name = "RagdollTarget"
						local soundPart = PalletLightBrown:WaitForChild("SoundPart", 3)

						if soundPart then
							soundPart.CanCollide = false

							task.spawn(function()
								if PalletLightBrown.Parent == toysFolder then
									local palletLightBrown = LocalPlayer.PlayerGui.MenuGui.Menu.TabContents.ToyDestroy
									.Contents:WaitForChild("PalletLightBrown", 1)

									if palletLightBrown then
										palletLightBrown.Name = "RagdollTarget"
										palletLightBrown.ViewItemButton.Season.Visible = true
										palletLightBrown.ViewItemButton.Season.Text = "Ragdoll Target"
									end
								end
							end)

							for _, v31 in PalletLightBrown:GetChildren() do
								if v31:IsA("Part") then
									v31.Transparency = 1
								end
							end

							while true do
								task.wait()
								v27 = Ownerboat(soundPart)
								if not (not RagdollTargetEnabled or not soundPart or not v29 or (v29.Position - soundPart.Position).Magnitude > 20 or v27) then
									continue
								end
								break
							end

							if v27 then
								soundPart.CanQuery = false
								local bodyPosition = Instance.new("BodyPosition", soundPart)
								bodyPosition.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
								bodyPosition.D = 100
								bodyPosition.Position = Vector3.new(0, 1000000, 0)

								while RagdollTargetEnabled and task.wait() and PalletLightBrown and soundPart do
									PalletLightBrown = toysFolder:FindFirstChild("RagdollTarget")

									for _, v31 in AllTargets, nil, nil do
										if RagdollNow and PalletLightBrown and v31 and v31.Character then
											local v32, v33, v34 = GetHRH(v31.Character)

											if v32 and v33 and v34 and v34.Health > 0 then
												soundPart.CFrame = v33.CFrame
												task.wait()
												soundPart.CFrame = CFrame.new(0, 1000000, 0)
												task.wait(0.075)
											end
										end
									end
								end

								if PalletLightBrown then
									DestroyT(PalletLightBrown)
								end
							end
						end
					end
				end
			end
		end
	end,
})

BananaRagdollEnabled = false

CTR:AddToggle("BananaRagdollToggle", {
	Text = "Banana Ragdoll",
	Default = false,
	Callback = function(arg)
		BananaRagdollEnabled = arg
		local v27

		while BananaRagdollEnabled and task.wait() do
			if char then
				local v28, v29, v30 = GetHRH(char)

				if v29 and v30 and v30.Health > 0 then
					local FoodBanana = NewToy("FoodBanana", v29.CFrame * CFrame.new(0, 15, 20))

					if FoodBanana then
						FoodBanana.Name = "BananaRagdoll"

						task.spawn(function()
							if FoodBanana.Parent == toysFolder then
								local foodBanana = LocalPlayer.PlayerGui.MenuGui.Menu.TabContents.ToyDestroy.Contents
								:WaitForChild("FoodBanana", 1)

								if foodBanana then
									foodBanana.Name = "BananaRagdoll"
									foodBanana.ViewItemButton.Season.Visible = true
									foodBanana.ViewItemButton.Season.Text = "Banana Ragdoll"
								end
							end
						end)

						local soundPart = FoodBanana:WaitForChild("SoundPart", 1)
						local holdPart = FoodBanana:WaitForChild("HoldPart", 1)

						if soundPart and holdPart then
							local holdItemRemoteFunction = holdPart:WaitForChild("HoldItemRemoteFunction", 1)
							local dropItemRemoteFunction = holdPart:WaitForChild("DropItemRemoteFunction", 1)
							local rigidConstraint = holdPart:WaitForChild("RigidConstraint", 1)

							if holdItemRemoteFunction and dropItemRemoteFunction and rigidConstraint then
								local now2 = tick()

								while true do
									task.wait()
									holdItemRemoteFunction:InvokeServer(FoodBanana, char)
									if not (not BananaRagdollEnabled or not v29 or not v30 or v30.Health <= 0 or not FoodBanana or not holdItemRemoteFunction or not rigidConstraint or rigidConstraint.Attachment1 and rigidConstraint.Attachment1.Parent and rigidConstraint.Attachment1.Parent.Parent and rigidConstraint.Attachment1.Parent.Parent.Name == LocalPlayer.Name or tick() - now2 > 3) then
										continue
									end
									break
								end

								if rigidConstraint and rigidConstraint.Attachment1 and rigidConstraint.Attachment1.Parent and rigidConstraint.Attachment1.Parent.Parent and rigidConstraint.Attachment1.Parent.Parent.Name == LocalPlayer.Name then
									ReplicatedStorage.HoldEvents.Use:FireServer(FoodBanana)

									while true do
										task.wait()
										if not (not FoodBanana or not FoodBanana:FindFirstChild("EdiblePart")) then
											continue
										end
										break
									end

									pcall(function()
										dropItemRemoteFunction:InvokeServer(FoodBanana)
									end)

									local now3 = tick()

									while true do
										task.wait()
										v27 = Ownerboat(soundPart)
										if not (not BananaRagdollEnabled or not soundPart or not v29 or not v30 or v30.Health <= 0 or (v29.Position - soundPart.Position).Magnitude > 20 or tick() - now3 > 3 or v27) then
											continue
										end
										break
									end

									if v27 then
										soundPart.CanCollide = false
										local highlight = Instance.new("Highlight", FoodBanana)
										highlight.FillColor = Color3.fromRGB(0, 0, 0)
										highlight.OutlineColor = Color3.new(255, 255, 255)
										local billboardGui = Instance.new("BillboardGui", FoodBanana)
										billboardGui.AlwaysOnTop = true
										billboardGui.Size = UDim2.new(5, 50, 1, 50)
										local textLabel = Instance.new("TextLabel", billboardGui)
										textLabel.Size = UDim2.new(1, 0, 1, 0)
										textLabel.TextColor3 = Color3.new(255, 255, 255)
										textLabel.TextStrokeTransparency = 0
										textLabel.BackgroundTransparency = 1
										textLabel.Size = UDim2.new(1, 0, 1, 0)
										textLabel.Text = "Banana Ragdoll"
										UnGrab(soundPart)

										while true do
											task.wait()
											if not (not BananaRagdollEnabled or not soundPart or not soundPart:FindFirstChild("PartOwner")) then
												continue
											end
											break
										end

										while BananaRagdollEnabled and task.wait() and soundPart and soundPart.Parent and not soundPart:FindFirstChild("PartOwner") do
											local random = math.random
											Teleport(soundPart, workspace.SpawnLocation.CFrame,
												CFrame.new(math.random(-6767, 6767), 6767, random(-6767, 6767)))

											for _, v31 in AllTargets, nil, nil do
												if v31.Character then
													local v32, v33, v34 = GetHRH(v31.Character)

													if v33 and v34 and v34.Health > 0 and (v31.Character:FindFirstChild("Left Leg") or v31.Character:FindFirstChild("Right Leg")) then
														Teleport(soundPart, v33.CFrame, CFrame.new(0, -1.5, 0))
														task.wait(0.1)
														local random2 = math.random
														Teleport(soundPart, workspace.SpawnLocation.CFrame,
															CFrame.new(math.random(-6767, 6767), 6767,
																random2(-6767, 6767)))
														task.wait(0.05)
													end
												end
											end
										end

										DestroyT(FoodBanana)
									else
										DestroyT(FoodBanana)
									end
								else
									DestroyT(FoodBanana)
								end
							else
								DestroyT(FoodBanana)
							end
						else
							DestroyT(FoodBanana)
						end
					end
				end
			end
		end
	end,
})

CTR:AddDivider()

CTR:AddDropdown("ExplodeType", {
	Text = "Explode Item",
	Values = {
		"BombMissile",
		"BombDarkMatter",
		"BombBalloon",
		"FireworkMissile",
		"PresentBig",
		"PresentSmall",
	},
	Default = nil,
	Multi = false,
	Callback = function(arg)
		ExplodeItem = arg
	end,
})

LoopExploder = false

CTR:AddToggle("LoopExplode", {
	Text = "Loop Explode",
	Default = false,
	Callback = function(arg)
		if arg then
			LoopExploder = true

			while LoopExploder and RunService.RenderStepped:Wait() do
				if char then
					local humanoidRootPart = char:WaitForChild("HumanoidRootPart", 1)

					if humanoidRootPart then
						local v27 = GetFirstTarget()

						if v27 and v27.Character then
							local humanoidRootPart2 = v27.Character:WaitForChild("HumanoidRootPart", 1)
							local humanoid = v27.Character:WaitForChild("Humanoid", 1)

							if humanoidRootPart2 and humanoid and humanoid.Health > 0 then
								for _, v28 in toysFolder:GetChildren() do
									if v28.Name == "BombMissile" or v28.Name == "BombDarkMatter" or v28.Name == "BombBalloon" or v28.Name == "FireworkMissile" or v28.Name == "PresentSmall" or v28.Name == "PresentBig" then
										DestroyT(v28)
									end
								end

								while true do
									RunService.RenderStepped:Wait()
									if not (LocalPlayer.CanSpawnToy.Value == true or arg == false) then
										continue
									end
									break
								end

								SpawnToy(ExplodeItem, humanoidRootPart.CFrame * CFrame.new(0, 10, 20))
								local v28, v29 = GetPlot()
								local v30

								if v28 and v29 then
									v30 = v29:WaitForChild(ExplodeItem, 1)
								else
									v30 = toysFolder:WaitForChild(ExplodeItem, 1)
								end

								if v30 and ExplodeItem == "BombMissile" then
									local part3 = v30:WaitForChild("Part", 1)

									if part3 then
										local now2 = tick()

										while true do
											SetNetworkOwner:FireServer(part3, part3.CFrame)
											RunService.RenderStepped:Wait()
											local partOwner = part3:FindFirstChild("PartOwner")

											if partOwner then
												local name = LocalPlayer.Name
												partOwner = part3:FindFirstChild("PartOwner").Value == name
											end

											if not (partOwner or tick() - now2 > 1 or not v30 or not part3 or not humanoidRootPart) then
												continue
											end
											break
										end

										local partOwner = v30 and part3 and part3:FindFirstChild("PartOwner")

										if partOwner then
											local name = LocalPlayer.Name
											partOwner = part3:FindFirstChild("PartOwner").Value == name
										end

										humanoidRootPart = partOwner and humanoidRootPart and humanoidRootPart2 and
										humanoid and humanoid.Health > 0

										if humanoidRootPart then
											ReplicatedStorage.BombEvents.BombExplode:FireServer(unpack({
												{
													Hitbox = v30:FindFirstChild("PartHitDetector"),
													Model = v30,
													PositionPart = humanoidRootPart2,
												},
												humanoidRootPart2.Position,
											}))
										end
									end
								elseif v30 and ExplodeItem == "FireworkMissile" then
									local part3 = v30:WaitForChild("Part", 1)

									if part3 then
										local now2 = tick()

										while true do
											SetNetworkOwner:FireServer(part3, part3.CFrame)
											RunService.RenderStepped:Wait()
											local partOwner = part3:FindFirstChild("PartOwner")

											if partOwner then
												local name = LocalPlayer.Name
												partOwner = part3:FindFirstChild("PartOwner").Value == name
											end

											if not (partOwner or tick() - now2 > 1 or not v30 or not part3 or not humanoidRootPart) then
												continue
											end
											break
										end

										local partOwner = v30 and part3 and part3:FindFirstChild("PartOwner")

										if partOwner then
											local name = LocalPlayer.Name
											partOwner = part3:FindFirstChild("PartOwner").Value == name
										end

										humanoidRootPart = partOwner and humanoidRootPart and humanoidRootPart2 and
										humanoid and humanoid.Health > 0

										if humanoidRootPart then
											ReplicatedStorage.BombEvents.BombExplode:FireServer(unpack({
												{
													Hitbox = v30:FindFirstChild("PartHitDetector"),
													Model = v30,
													PositionPart = humanoidRootPart2,
												},
												humanoidRootPart2.Position,
											}))
										end
									end
								elseif v30 and ExplodeItem == "BombBalloon" then
									local balloon = v30:WaitForChild("Balloon", 1)

									if balloon then
										local now2 = tick()

										while true do
											SetNetworkOwner:FireServer(balloon, balloon.CFrame)
											RunService.RenderStepped:Wait()
											local partOwner = balloon:FindFirstChild("PartOwner")

											if partOwner then
												local name = LocalPlayer.Name
												partOwner = balloon:FindFirstChild("PartOwner").Value == name
											end

											if not (partOwner or tick() - now2 > 1 or not v30 or not balloon or not humanoidRootPart) then
												continue
											end
											break
										end

										local partOwner = v30 and balloon and balloon:FindFirstChild("PartOwner")

										if partOwner then
											local name = LocalPlayer.Name
											partOwner = balloon:FindFirstChild("PartOwner").Value == name
										end

										humanoidRootPart = partOwner and humanoidRootPart and humanoidRootPart2 and
										humanoid

										if humanoidRootPart and humanoid.Health > 0 then
											ReplicatedStorage.BombEvents.BombExplode:FireServer(unpack({
												{ Hitbox = balloon, Model = v30, PositionPart = humanoidRootPart2 },
												humanoidRootPart2.Position,
											}))
										end
									end
								elseif v30 and ExplodeItem == "BombDarkMatter" then
									local spinner = v30:WaitForChild("Spinner", 1)

									if spinner then
										local now2 = tick()

										while true do
											SetNetworkOwner:FireServer(spinner, spinner.CFrame)
											RunService.RenderStepped:Wait()
											local partOwner = spinner:FindFirstChild("PartOwner")

											if partOwner then
												local name = LocalPlayer.Name
												partOwner = spinner:FindFirstChild("PartOwner").Value == name
											end

											if not (partOwner or tick() - now2 > 1 or not v30 or not spinner or not humanoidRootPart) then
												continue
											end
											break
										end

										local partOwner = v30 and spinner and spinner:FindFirstChild("PartOwner")

										if partOwner then
											local name = LocalPlayer.Name
											partOwner = spinner:FindFirstChild("PartOwner").Value == name
										end

										if partOwner and humanoidRootPart and humanoidRootPart2 and humanoid and humanoid.Health > 0 then
											ReplicatedStorage.BombEvents.BombExplode:FireServer(unpack({
												{
													Hitbox = v30:FindFirstChild("PartHitDetector"),
													Model = v30,
													PositionPart = humanoidRootPart2,
												},
												humanoidRootPart2.Position,
											}))
										end
									end
								elseif v30 and ExplodeItem == "PresentBig" then
									local box = v30:WaitForChild("Box", 1)

									if box then
										local now2 = tick()

										while true do
											SetNetworkOwner:FireServer(box, box.CFrame)
											RunService.RenderStepped:Wait()
											local partOwner = box:FindFirstChild("PartOwner")

											if partOwner then
												local name = LocalPlayer.Name
												partOwner = box:FindFirstChild("PartOwner").Value == name
											end

											if not (partOwner or tick() - now2 > 1 or not v30 or not box or not humanoidRootPart) then
												continue
											end
											break
										end

										local partOwner = v30 and box and box:FindFirstChild("PartOwner")

										if partOwner then
											local name = LocalPlayer.Name
											partOwner = box:FindFirstChild("PartOwner").Value == name
										end

										humanoidRootPart = partOwner and humanoidRootPart

										if humanoidRootPart and humanoidRootPart2 and humanoid and humanoid.Health > 0 then
											ReplicatedStorage.BombEvents.BombExplode:FireServer(unpack({
												{ Hitbox = box, Model = v30, PositionPart = humanoidRootPart2 },
												humanoidRootPart2.Position,
											}))
										end
									end
								elseif v30 and ExplodeItem == "PresentSmall" then
									local box = v30:WaitForChild("Box", 1)

									if box then
										local now2 = tick()

										while true do
											SetNetworkOwner:FireServer(box, box.CFrame)
											RunService.RenderStepped:Wait()
											local partOwner = box:FindFirstChild("PartOwner")

											if partOwner then
												local name = LocalPlayer.Name
												partOwner = box:FindFirstChild("PartOwner").Value == name
											end

											if not (partOwner or tick() - now2 > 1 or not v30 or not box or not humanoidRootPart) then
												continue
											end
											break
										end

										local partOwner = v30 and box and box:FindFirstChild("PartOwner")

										if partOwner then
											local name = LocalPlayer.Name
											partOwner = box:FindFirstChild("PartOwner").Value == name
										end

										if partOwner and humanoidRootPart and humanoidRootPart2 and humanoid and humanoid.Health > 0 then
											ReplicatedStorage.BombEvents.BombExplode:FireServer(unpack({
												{ Hitbox = box, Model = v30, PositionPart = humanoidRootPart2 },
												humanoidRootPart2.Position,
											}))
										end
									end
								end
							end
						end
					end
				end
			end
		else
			LoopExploder = false
		end
	end,
})

CTR:AddToggle("LoopSnowball", {
	Text = "Loop Snowball",
	Default = false,
	Callback = function(arg)
		if arg then
			Lsnowball = true

			while Lsnowball and RunService.RenderStepped:Wait() do
				local v27 = GetFirstTarget()

				if v27 and v27.Character then
					local humanoidRootPart = char:WaitForChild("HumanoidRootPart", 1)
					local humanoidRootPart2 = v27.Character:WaitForChild("HumanoidRootPart", 1)
					local humanoid = v27.Character:WaitForChild("Humanoid", 1)

					if humanoidRootPart and humanoidRootPart2 and humanoid and humanoid.Health > 0 then
						for _, v28 in toysFolder:GetChildren() do
							if v28.Name == "BallSnowball" then
								v28.Name = "иди нахуй отсюда"
								DestroyT(v28)
							end
						end

						while true do
							RunService.RenderStepped:Wait()
							if not (LocalPlayer.CanSpawnToy.Value == true or arg == false) then
								continue
							end
							break
						end

						SpawnToy("BallSnowball", CFrame.new(humanoidRootPart.Position + Vector3.new(-3, 10, 15)))
						local v28, v29 = GetPlot()
						local ballSnowball

						if v28 and v29 then
							ballSnowball = v29:WaitForChild("BallSnowball", 1)
						else
							ballSnowball = toysFolder:WaitForChild("BallSnowball", 1)
						end

						if ballSnowball then
							local soundPart = ballSnowball:WaitForChild("SoundPart", 1)

							if soundPart then
								sW = tick()

								while true do
									SetNetworkOwner:FireServer(soundPart, soundPart.CFrame)
									RunService.RenderStepped:Wait()
									local partOwner = soundPart:FindFirstChild("PartOwner")

									if partOwner then
										local name = LocalPlayer.Name
										partOwner = soundPart:FindFirstChild("PartOwner").Value == name
									end

									partOwner = partOwner or arg == false

									if not partOwner then
										local v30 = sW
										partOwner = tick() - v30 > 0.5
									end

									if not (partOwner or not ballSnowball or not soundPart) then
										continue
									end
									break
								end

								if humanoidRootPart2 and humanoid and humanoid.Health >= 0 and humanoidRootPart then
									Instance.new("BodyVelocity", soundPart).Velocity = Vector3.new(0, 250, 0)
								end

								sW = tick()
								local v30

								repeat
									task.wait(0.01)
									firetouchinterest(soundPart, humanoidRootPart2, 0)
									v30 = sW
								until tick() - v30 > 0.5
							end
						end
					end
				end
			end
		else
			Lsnowball = false

			for _, v27 in toysFolder:GetChildren() do
				if v27.Name == "BallSnowball" then
					DestroyT(v27)
				end
			end
		end
	end,
})

RagdollKillEnabled = false

CTR:AddToggle("RagdollKillToggle", {
	Text = "Ragdoll Kill [Pencil]",
	Default = false,
	Callback = function(arg)
		RagdollKillEnabled = arg
		local v27

		while RagdollKillEnabled and task.wait() do
			local v28 = GetFirstTarget()

			if char and v28 and v28.Character then
				local v29, v30, v31 = GetHRH(char)
				local v32, v33, v34 = GetHRH(v28.Character)

				if v29 and v30 and v31 and v31.Health > 0 and v32 and v33 and v34 and v34.Health > 0 then
					for _, v35 in toysFolder:GetChildren() do
						if v35.Name == "ToolPencil" or v35.Name == "RagdollKill" then
							v35.Name = "иди нахуй отсюда"
							DestroyT(v35)
						end
					end

					local ToolPencil = NewToy("ToolPencil", v30.CFrame * CFrame.new(0, 10, 20))

					if ToolPencil then
						ToolPencil.Name = "RagdollKill"
						local soundPart = ToolPencil:WaitForChild("SoundPart", 1)
						local stickyPart = ToolPencil:WaitForChild("StickyPart", 1)

						if soundPart and stickyPart then
							while true do
								task.wait()
								v27 = Ownerboat(soundPart)
								if not (not RagdollKillEnabled or not v30 or not soundPart or (v30.Position - soundPart.Position).Magnitude > 20 or v27) then
									continue
								end
								break
							end

							if v27 and stickyPart and v32 and v34 and v34.Health > 0 then
								while true do
									task.wait()
									StickyPartEvent:FireServer(stickyPart, v32, CFrame.new(0, (0 / 0), 0))
									local flag7 = not RagdollKillEnabled or not stickyPart or not v32 or not v34 or
									v34.Health <= 0

									if not flag7 then
										flag7 = stickyPart and v32 and stickyPart:FindFirstChild("StickyWeld") and
										stickyPart.StickyWeld.Part1 and stickyPart.StickyWeld.Part1 == v32
									end

									if not (flag7 or not v27) then
										continue
									end
									break
								end

								if stickyPart and v32 and stickyPart:FindFirstChild("StickyWeld") and stickyPart.StickyWeld.Part1 and stickyPart.StickyWeld.Part1 == v32 then
									while RagdollKillEnabled and v34 and v34.Health > 0 and stickyPart and v32 and stickyPart:FindFirstChild("StickyWeld") and stickyPart.StickyWeld.Part1 and stickyPart.StickyWeld.Part1 == v32 do
										task.wait()
									end

									DestroyT(ToolPencil)
								else
									DestroyT(ToolPencil)
								end
							else
								DestroyT(ToolPencil)
							end
						else
							DestroyT(ToolPencil)
						end
					end
				end
			end
		end
	end,
})

StealAntiKickEnabled = false

TRT:AddToggle("RemoveTargetToys", {
	Text = "Steal Anti Kick",
	Default = false,
	Callback = function(arg)
		StealAntiKickEnabled = arg

		while StealAntiKickEnabled and task.wait() do
			for _, v27 in AllTargets, nil, nil do
				local v28, v29, v30 = GetHRH(char)
				local v31 = workspace:FindFirstChild(v27.Name .. "SpawnedInToys")

				if v28 and v30 and v30.Health > 0 and v31 then
					for _, v32 in v31:GetChildren() do
						if v32:FindFirstChild("StickyPart") and v32.StickyPart:FindFirstChild("StickyWeld") then
							if not v32.StickyPart.StickyWeld.Part1 or v32.StickyPart.StickyWeld.Part1.Parent and v32.StickyPart.StickyWeld.Part1.Parent ~= char then
								for _, v33 in v32:GetChildren() do
									if (v33:IsA("Part") or v33:IsA("MeshPart")) and v33.CanQuery and (v33.Position - v28.Position).Magnitude <= 25 then
										if Ownerboat(v33) and v33.Parent and v33.Parent:FindFirstChild("StickyPart") then
											local cframe = CFrame.new
											StickyPartEvent:FireServer(v33.Parent:FindFirstChild("StickyPart"), v28,
												cframe(0, -4.5, 0))
											task.wait(0.1)
											break
										end
									end
								end
							end
						end
					end
				end
			end
		end
	end,
})

TRT:AddDivider()
StealHodlablesMode = "Hold"
StealHodlablesEnabled = false

TRT:AddDropdown("StealHodlablesModeDropdown", {
	Text = "Steal Mode",
	Values = { "Hold", "Break", "Delete" },
	ValueImages = { Hold = "hand-grab", Break = "bone-fracture", Delete = "trash-2" },
	Default = "Hold",
	Multi = false,
	Callback = function(arg)
		StealMode = arg
	end,
})

TRT:AddToggle("StealHodlablesToggle", {
	Text = "Steal Holdables",
	Default = false,
	Callback = function(arg)
		StealHodlablesEnabled = arg

		while StealHodlablesEnabled and task.wait() do
			if char then
				local v27, v28, v29 = GetHRH(char)

				if v28 and v29 and v29.Health > 0 then
					for _, v30 in AllTargets, nil, nil do
						if workspace:FindFirstChild(v30.Name .. "SpawnedInToys") then
							local v31 = workspace:FindFirstChild(v30.Name .. "SpawnedInToys")

							for _, v32 in v31:GetChildren() do
								if v32:FindFirstChild("HoldPart") and v32.Name ~= "Broken" then
									local holdPart = v32:FindFirstChild("HoldPart")
									local holdItemRemoteFunction = holdPart:FindFirstChild("HoldItemRemoteFunction")
									local dropItemRemoteFunction = holdPart:FindFirstChild("DropItemRemoteFunction")
									local rigidConstraint = holdPart:FindFirstChild("RigidConstraint")

									if holdItemRemoteFunction and dropItemRemoteFunction and rigidConstraint then
										local now2 = tick()

										while true do
											task.wait()
											holdItemRemoteFunction:InvokeServer(v32, char)
											if not (not char or not char.Parent or not v29 or v29.Health <= 0 or not v32 or not v32.Parent or rigidConstraint.Attachment1 or tick() - now2 > 1) then
												continue
											end
											break
										end

										if rigidConstraint and rigidConstraint.Parent and rigidConstraint.Attachment1 and rigidConstraint.Attachment1.Parent and rigidConstraint.Attachment1.Parent.Parent and rigidConstraint.Attachment1.Parent.Parent.Name == LocalPlayer.Name then
											if StealMode == "Hold" then
												v32.Name = "Broken"
											elseif StealMode == "Break" then
												v32.Name = "Broken"

												pcall(function()
													dropItemRemoteFunction:InvokeServer(v32)
												end)
											elseif StealMode == "Delete" then
												dropItemRemoteFunction:InvokeServer(v32, CFrame.new(0, -5000, 0),
													Vector3.zero)
												task.wait(0.1)
											end
										end
									end
								end
							end
						end
					end
				end
			end
		end
	end,
})

TRT:AddDivider()

TRT:AddToggle("AutoBreakGucciToggle", {
	Text = "Break Gucci",
	Default = false,
	Callback = function(arg)
		AutoBreakGucci = arg
	end,
})

local v28 = Tabs["UI Settings"]:AddLeftGroupbox("UI Settings", "app-window")

v28:AddSlider("UICornerSlider", {
	Text = "Corner Radius",
	Default = Library.CornerRadius,
	Min = 0,
	Max = 20,
	Rounding = 0,
	Callback = function(arg)
		Window:SetCornerRadius(arg)
	end,
})

LockedMouse = false

v28:AddToggle("LockMouseToggle", {
	Text = "Lock Mouse",
	Default = false,
	Callback = function(arg)
		LockedMouse = arg

		if LockedMouse then
			while LockedMouse and task.wait() do
				UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
			end
		else
			task.wait(0.01)
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		end
	end,
}):AddKeyPicker("ToggleLockMouse", {
	Default = "None",
	Callback = function()
		if LockedMouse then
			Library:Notify({ Title = "Nil'e", Description = "Lock Mouse Off", Time = 1.5, BigIcon = "info" })
			Toggles.LockMouseToggle:SetValue(false)
		else
			Library:Notify({ Title = "Nil'e", Description = "LockMouse On", Time = 1.5, BigIcon = "info" })
			Toggles.LockMouseToggle:SetValue(true)
		end
	end,
})

BG:AddInput("BackgroundImageIdInput", {
	Finished = false,
	ClearTextOnFocus = false,
	Text = "Image",
	Placeholder = "Image Link Here...",
	Callback = function(arg)
		local str5 = tostring(os.time())
		writefile(str5 .. ".png", game:HttpGet(arg))
		Window:SetBackgroundImage(getcustomasset(str5 .. ".png"))

		if isfile(str5 .. ".png") then
			delfile(str5 .. ".png")
		end
	end,
})

ImportJsonName = "NewConfig.json"
ImportJson = nil

IMPORT:AddInput("ImportJsonNameInput", {
	Finished = false,
	ClearTextOnFocus = false,
	Text = "File Name",
	Placeholder = "Name Here...",
	Default = "NewConfig",
	Callback = function(arg)
		ImportJsonName = arg .. ".json"
	end,
})

IMPORT:AddInput("ImportJsonInput", {
	Finished = false,
	ClearTextOnFocus = false,
	Text = "Json",
	Placeholder = "Json Here...",
	Callback = function(arg)
		ImportJson = arg
	end,
})

IMPORT:AddButton({
	Text = "Create Config",
	Func = function()
		writefile("Nil'e/Configs/settings/" .. ImportJsonName, ImportJson)
	end,
})

ExportJsonName = nil

EXPORT:AddInput("ExportJsonNameInput", {
	Finished = false,
	ClearTextOnFocus = false,
	Text = "File Name",
	Placeholder = "File Name Here...",
	Default = "NewConfig",
	Callback = function(arg)
		ExportJsonName = "Nil'e/Configs/settings/" .. arg .. ".json"
	end,
})

EXPORT:AddButton({
	Text = "Copy Json",
	Func = function()
		if isfile(ExportJsonName) then
			local v29 = readfile(ExportJsonName)
			setclipboard(v29)
		end
	end,
})

Library.ToggleKeybind = Options.MenuKeybind
ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)
SaveManager:IgnoreThemeSettings()
ThemeManager:SetFolder("Nil'e")
SaveManager:SetFolder("Nil'e/Configs")
SaveManager:BuildConfigSection(Tabs["UI Settings"])
ThemeManager:ApplyToTab(Tabs["UI Settings"])
SaveManager:LoadAutoloadConfig()

SaveManager:SetIgnoreIndexes({
	"TargetPlayer",
	"SelectWhitelistedPlayer",
	"SelectPosePlayer",
	"BodyPartsRedactor",
	"SliderHeadRotX",
	"SliderHeadRotY",
	"SliderHeadRotZ",
	"SliderTorsoRotX",
	"SliderTorsoRotY",
	"SliderTorsoRotZ",
	"SliderLARotX",
	"SliderLARotY",
	"SliderLARotZ",
	"SliderRARotX",
	"SliderRARotY",
	"SliderRARotZ",
	"SliderLLRotX",
	"SliderLLRotY",
	"SliderLLRotZ",
	"SliderRLRotX",
	"SliderRLRotY",
	"SliderRLRotZ",
	"SliderHeadOffsetX",
	"SliderHeadOffsetY",
	"SliderHeadOffsetZ",
	"SliderTorsoOffsetX",
	"SliderTorsoOffsetY",
	"SliderTorsoOffsetZ",
	"SliderLAOffsetX",
	"SliderLAOffsetY",
	"SliderLAOffsetZ",
	"SliderRAOffsetX",
	"SliderRAOffsetY",
	"SliderRAOffsetZ",
	"SliderLLOffsetX",
	"SliderLLOffsetY",
	"SliderLLOffsetZ",
	"SliderRLOffsetX",
	"SliderRLOffsetY",
	"SliderRLOffsetZ",
	"ImportPoseJsonNameInput",
	"ImportPoseJsonInput",
	"EXportPoseJsonNameInput",
	"ImportJsonNameInput",
	"ImportJsonInput",
	"EXportJsonNameInput",
})

