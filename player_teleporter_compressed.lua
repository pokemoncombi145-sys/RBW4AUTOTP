local  Players=game:GetService("Players")
local  UserInputService=game:GetService("UserInputService")
local  RunService=game:GetService("RunService")
local  CoreGui=game:GetService("CoreGui")
local  LocalPlayer=Players.LocalPlayer
local  CONFIG={
UIVisible=true,
AutoTeleportOnExecution=false,
AutoTeleportEnabled=false,
SavedPlayerName="",
AutoLoadConfig="",
CloseUIOnToggle=false,
TeleportMethod="Instant",
TeleportOffset=Vector3.new(0,0,3),
AutoReteleport=false,
ReteleportInterval=1,
WalkSpeed=16,
WalkSpeedEnabled=false,
}
local  Teleporter={
UI=nil,
CurrentTab="Teleport",
TargetPlayer=nil,
SavedConfigs={},
ConfigName="Default",
LastTeleport=0,
TeleportConnection=nil,
PlayerListButtons={},
WalkSpeedConnection=nil,
}
local  function  ApplyWalkSpeed()
if  CONFIG.WalkSpeedEnabled then 
local  character=LocalPlayer.Character
if  character then 
local  humanoid=character:FindFirstChildOfClass("Humanoid")
if  humanoid then 
humanoid.WalkSpeed=CONFIG.WalkSpeed
end 
end 
end 
end 
local  function  SetupWalkSpeedLoop()
LocalPlayer.CharacterAdded:Connect(function  (character)
task.wait(0.1)
ApplyWalkSpeed()
end )
if  LocalPlayer.Character then 
ApplyWalkSpeed()
end 
if  not Teleporter.WalkSpeedConnection then 
Teleporter.WalkSpeedConnection=RunService.Heartbeat:Connect(function  ()
if  CONFIG.WalkSpeedEnabled then 
ApplyWalkSpeed()
end 
end )
end 
end 
local  function  StopWalkSpeed()
if  Teleporter.WalkSpeedConnection then 
Teleporter.WalkSpeedConnection:Disconnect()
Teleporter.WalkSpeedConnection=nil
end 
local  character=LocalPlayer.Character
if  character then 
local  humanoid=character:FindFirstChildOfClass("Humanoid")
if  humanoid then 
humanoid.WalkSpeed=16
end 
end 
end 
local  function  SaveConfig(name)
local  configData={
AutoTeleportOnExecution=CONFIG.AutoTeleportOnExecution,
AutoTeleportEnabled=CONFIG.AutoTeleportEnabled,
SavedPlayerName=CONFIG.SavedPlayerName,
TeleportMethod=CONFIG.TeleportMethod,
TeleportOffset={
X=CONFIG.TeleportOffset.X,
Y=CONFIG.TeleportOffset.Y,
Z=CONFIG.TeleportOffset.Z,
},
AutoReteleport=CONFIG.AutoReteleport,
ReteleportInterval=CONFIG.ReteleportInterval,
WalkSpeed=CONFIG.WalkSpeed,
WalkSpeedEnabled=CONFIG.WalkSpeedEnabled,
}
Teleporter.SavedConfigs[name]=configData
local  HttpService=game:GetService("HttpService")
local  success,encoded=pcall(function  ()
return  HttpService:JSONEncode(Teleporter.SavedConfigs)
end )
if  success then 
writefile("PlayerTeleporter_Configs.json",encoded)
print("✓ Config '" .. name .. "' saved successfully!")
return  true
else 
warn("✗ Failed to save config")
return  false
end 
end 
local  function  LoadConfig(name)
if  Teleporter.SavedConfigs[name]then 
local  configData=Teleporter.SavedConfigs[name]
CONFIG.AutoTeleportOnExecution=configData.AutoTeleportOnExecution
CONFIG.AutoTeleportEnabled=configData.AutoTeleportEnabled
CONFIG.SavedPlayerName=configData.SavedPlayerName
CONFIG.TeleportMethod=configData.TeleportMethod
if  configData.TeleportOffset then 
CONFIG.TeleportOffset=Vector3.new(
configData.TeleportOffset.X,
configData.TeleportOffset.Y,
configData.TeleportOffset.Z
)
end 
CONFIG.AutoReteleport=configData.AutoReteleport or false
CONFIG.ReteleportInterval=configData.ReteleportInterval or 1
CONFIG.WalkSpeed=configData.WalkSpeed or 16
CONFIG.WalkSpeedEnabled=configData.WalkSpeedEnabled or false
if  CONFIG.WalkSpeedEnabled then 
SetupWalkSpeedLoop()
ApplyWalkSpeed()
end 
print("✓ Config '" .. name .. "' loaded successfully!")
UpdateStatus()
return  true
else 
warn("✗ Config '" .. name .. "' not found")
return  false
end 
end 
local  function  LoadAllConfigs()
local  HttpService=game:GetService("HttpService")
if  isfile and isfile("PlayerTeleporter_Configs.json")then 
local  success,data=pcall(function  ()
return  readfile("PlayerTeleporter_Configs.json")
end )
if  success then 
local  decoded=pcall(function  ()
return  HttpService:JSONDecode(data)
end )
if  decoded then 
Teleporter.SavedConfigs=HttpService:JSONDecode(data)
print("✓ Loaded saved configurations")
end 
end 
end 
end 
local  function  DeleteConfig(name)
if  Teleporter.SavedConfigs[name]then 
Teleporter.SavedConfigs[name]=nil
local  HttpService=game:GetService("HttpService")
local  success,encoded=pcall(function  ()
return  HttpService:JSONEncode(Teleporter.SavedConfigs)
end )
if  success then 
writefile("PlayerTeleporter_Configs.json",encoded)
print("✓ Config '" .. name .. "' deleted")
return  true
end 
end 
return  false
end 
local  function  FindPlayer(query)
query=query:lower()
for  _,player in ipairs(Players:GetPlayers())do 
if  player.Name:lower()==query or player.DisplayName:lower()==query then 
return  player
end 
end 
for  _,player in ipairs(Players:GetPlayers())do 
if  player.Name:lower():find(query)or player.DisplayName:lower():find(query)then 
return  player
end 
end 
return  nil
end 
local  function  TeleportToPlayer(playerName)
local  targetPlayer=FindPlayer(playerName)
if  not targetPlayer then 
warn("✗ Player '" .. playerName .. "' not found")
UpdateStatus("Player not found: " .. playerName,Color3.fromRGB(255,100,100))
return  false
end 
if  targetPlayer==LocalPlayer then 
warn("✗ Cannot teleport to yourself")
UpdateStatus("Cannot teleport to yourself",Color3.fromRGB(255,100,100))
return  false
end 
local  character=targetPlayer.Character
local  local Character=LocalPlayer.Character
if  not character or not character:FindFirstChild("HumanoidRootPart")then 
warn("✗ Target player has no character")
UpdateStatus("Target has no character",Color3.fromRGB(255,100,100))
return  false
end 
if  not local Character or not local Character:FindFirstChild("HumanoidRootPart")then 
warn("✗ You have no character")
UpdateStatus("You have no character",Color3.fromRGB(255,100,100))
return  false
end 
local  targetPos=character.HumanoidRootPart.Position+CONFIG.TeleportOffset
if  CONFIG.TeleportMethod=="Instant" then 
local Character.HumanoidRootPart.CFrame=CFrame.new(targetPos)
print("✓ Teleported to " .. targetPlayer.DisplayName .. "(@" .. targetPlayer.Name .. ")")
UpdateStatus("Teleported to " .. targetPlayer.DisplayName,Color3.fromRGB(0,255,100))
else 
local  tweenInfo=TweenInfo.new(0.5,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
local  tween=game:GetService("TweenService"):Create(
local Character.HumanoidRootPart,
tweenInfo,
{CFrame=CFrame.new(targetPos)}
)
tween:Play()
print("✓ Smoothly teleporting to " .. targetPlayer.DisplayName .. "(@" .. targetPlayer.Name .. ")")
UpdateStatus("Teleporting to " .. targetPlayer.DisplayName,Color3.fromRGB(0,255,100))
end 
Teleporter.TargetPlayer=targetPlayer
Teleporter.LastTeleport=tick()
return  true
end 
local  function  StartAutoReteleport()
if  Teleporter.TeleportConnection then 
Teleporter.TeleportConnection:Disconnect()
end 
Teleporter.TeleportConnection=RunService.Heartbeat:Connect(function  ()
if  CONFIG.AutoReteleport and CONFIG.SavedPlayerName ~="" then 
local  currentTime=tick()
if  currentTime-Teleporter.LastTeleport>=CONFIG.ReteleportInterval then 
TeleportToPlayer(CONFIG.SavedPlayerName)
end 
end 
end )
end 
local  function  StopAutoReteleport()
if  Teleporter.TeleportConnection then 
Teleporter.TeleportConnection:Disconnect()
Teleporter.TeleportConnection=nil
end 
end 
local  function  CreateUI()
local  screenGui=Instance.new("ScreenGui")
screenGui.Name="PlayerTeleporter_UI"
screenGui.ResetOnSpawn=false
screenGui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
local  success=pcall(function  ()
screenGui.Parent=CoreGui
end )
if  not success then 
screenGui.Parent=LocalPlayer:WaitForChild("PlayerGui")
end 
local  mainFrame=Instance.new("Frame")
mainFrame.Name="MainFrame"
mainFrame.Size=UDim2.new(0,400,0,540)
mainFrame.Position=UDim2.new(0.5,-200,0.5,-270)
mainFrame.BackgroundColor3=Color3.fromRGB(25,25,30)
mainFrame.BorderSizePixel=0
mainFrame.Active=true
mainFrame.Draggable=true
mainFrame.Parent=screenGui
local  corner=Instance.new("UICorner")
corner.CornerRadius=UDim.new(0,12)
corner.Parent=mainFrame
local  stroke=Instance.new("UIStroke")
stroke.Color=Color3.fromRGB(100,200,255)
stroke.Thickness=2
stroke.Parent=mainFrame
local  titleBar=Instance.new("Frame")
titleBar.Name="TitleBar"
titleBar.Size=UDim2.new(1,0,0,45)
titleBar.BackgroundColor3=Color3.fromRGB(100,200,255)
titleBar.BorderSizePixel=0
titleBar.Parent=mainFrame
local  titleCorner=Instance.new("UICorner")
titleCorner.CornerRadius=UDim.new(0,12)
titleCorner.Parent=titleBar
local  titleCover=Instance.new("Frame")
titleCover.Size=UDim2.new(1,0,0,10)
titleCover.Position=UDim2.new(0,0,1,-10)
titleCover.BackgroundColor3=Color3.fromRGB(100,200,255)
titleCover.BorderSizePixel=0
titleCover.Parent=titleBar
local  title=Instance.new("TextLabel")
title.Size=UDim2.new(1,-15,1,0)
title.Position=UDim2.new(0,15,0,0)
title.BackgroundTransparency=1
title.Text="🎯 Player Teleporter"
title.TextColor3=Color3.fromRGB(255,255,255)
title.TextSize=20
title.Font=Enum.Font.GothamBold
title.TextXAlignment=Enum.TextXAlignment.Left
title.Parent=titleBar
local  version=Instance.new("TextLabel")
version.Size=UDim2.new(0,50,1,0)
version.Position=UDim2.new(1,-60,0,0)
version.BackgroundTransparency=1
version.Text="v1.1"
version.TextColor3=Color3.fromRGB(220,220,220)
version.TextSize=12
version.Font=Enum.Font.Gotham
version.Parent=titleBar
local  tabBar=Instance.new("Frame")
tabBar.Name="TabBar"
tabBar.Size=UDim2.new(1,-30,0,40)
tabBar.Position=UDim2.new(0,15,0,55)
tabBar.BackgroundTransparency=1
tabBar.Parent=mainFrame
local  tabLayout=Instance.new("UIListLayout")
tabLayout.FillDirection=Enum.FillDirection.Horizontal
tabLayout.Padding=UDim.new(0,5)
tabLayout.Parent=tabBar
local  tabContainer=Instance.new("Frame")
tabContainer.Name="TabContainer"
tabContainer.Size=UDim2.new(1,-30,1,-155)
tabContainer.Position=UDim2.new(0,15,0,105)
tabContainer.BackgroundTransparency=1
tabContainer.Parent=mainFrame
local  function  CreateTabButton(name,icon)
local  button=Instance.new("TextButton")
button.Name=name .. "Tab"
button.Size=UDim2.new(0,115,1,0)
button.BackgroundColor3=Color3.fromRGB(35,35,40)
button.Text=icon .. " " .. name
button.TextColor3=Color3.fromRGB(200,200,200)
button.TextSize=13
button.Font=Enum.Font.GothamBold
button.BorderSizePixel=0
button.Parent=tabBar
local  buttonCorner=Instance.new("UICorner")
buttonCorner.CornerRadius=UDim.new(0,6)
buttonCorner.Parent=button
return  button
end 
local  function  CreateTabFrame(name)
local  frame=Instance.new("ScrollingFrame")
frame.Name=name .. "Frame"
frame.Size=UDim2.new(1,0,1,0)
frame.BackgroundTransparency=1
frame.BorderSizePixel=0
frame.ScrollBarThickness=4
frame.CanvasSize=UDim2.new(0,0,0,0)
frame.Visible=false
frame.Parent=tabContainer
local  layout=Instance.new("UIListLayout")
layout.Padding=UDim.new(0,8)
layout.SortOrder=Enum.SortOrder.LayoutOrder
layout.Parent=frame
layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function  ()
frame.CanvasSize=UDim2.new(0,0,0,layout.AbsoluteContentSize.Y+10)
end )
return  frame
end 
local  function  CreateToggle(parent,name,defaultValue,callback)
local  toggleFrame=Instance.new("Frame")
toggleFrame.Size=UDim2.new(1,0,0,40)
toggleFrame.BackgroundColor3=Color3.fromRGB(35,35,40)
toggleFrame.BorderSizePixel=0
toggleFrame.Parent=parent
local  toggleCorner=Instance.new("UICorner")
toggleCorner.CornerRadius=UDim.new(0,8)
toggleCorner.Parent=toggleFrame
local  label=Instance.new("TextLabel")
label.Size=UDim2.new(1,-80,1,0)
label.Position=UDim2.new(0,15,0,0)
label.BackgroundTransparency=1
label.Text=name
label.TextColor3=Color3.fromRGB(255,255,255)
label.TextSize=13
label.Font=Enum.Font.Gotham
label.TextXAlignment=Enum.TextXAlignment.Left
label.Parent=toggleFrame
local  button=Instance.new("TextButton")
button.Size=UDim2.new(0,60,0,28)
button.Position=UDim2.new(1,-70,0.5,-14)
button.BackgroundColor3=defaultValue and Color3.fromRGB(100,200,255)or Color3.fromRGB(80,80,90)
button.Text=defaultValue and "ON" or "OFF"
button.TextColor3=Color3.fromRGB(255,255,255)
button.TextSize=12
button.Font=Enum.Font.GothamBold
button.BorderSizePixel=0
button.Parent=toggleFrame
local  buttonCorner=Instance.new("UICorner")
buttonCorner.CornerRadius=UDim.new(0,6)
buttonCorner.Parent=button
local  isOn=defaultValue
button.MouseButton1Click:Connect(function  ()
isOn=not isOn
button.BackgroundColor3=isOn and Color3.fromRGB(100,200,255)or Color3.fromRGB(80,80,90)
button.Text=isOn and "ON" or "OFF"
callback(isOn)
end )
return  toggleFrame,button
end 
local  function  CreateButton(parent,text,color,callback)
local  button=Instance.new("TextButton")
button.Size=UDim2.new(1,0,0,40)
button.BackgroundColor3=color
button.Text=text
button.TextColor3=Color3.fromRGB(255,255,255)
button.TextSize=14
button.Font=Enum.Font.GothamBold
button.BorderSizePixel=0
button.Parent=parent
local  buttonCorner=Instance.new("UICorner")
buttonCorner.CornerRadius=UDim.new(0,8)
buttonCorner.Parent=button
button.MouseButton1Click:Connect(callback)
return  button
end 
local  function  CreateTextBox(parent,placeholderText,defaultText)
local  textBox=Instance.new("TextBox")
textBox.Size=UDim2.new(1,0,0,40)
textBox.BackgroundColor3=Color3.fromRGB(35,35,40)
textBox.PlaceholderText=placeholderText
textBox.Text=defaultText or ""
textBox.TextColor3=Color3.fromRGB(255,255,255)
textBox.PlaceholderColor3=Color3.fromRGB(150,150,150)
textBox.TextSize=13
textBox.Font=Enum.Font.Gotham
textBox.BorderSizePixel=0
textBox.ClearTextOnFocus=false
textBox.Parent=parent
local  textBoxCorner=Instance.new("UICorner")
textBoxCorner.CornerRadius=UDim.new(0,8)
textBoxCorner.Parent=textBox
return  textBox
end 
local  function  CreateSlider(parent,name,minValue,maxValue,defaultValue,decimals,suffix,callback)
local  sliderFrame=Instance.new("Frame")
sliderFrame.Size=UDim2.new(1,0,0,50)
sliderFrame.BackgroundColor3=Color3.fromRGB(35,35,40)
sliderFrame.BorderSizePixel=0
sliderFrame.Parent=parent
local  sliderCorner=Instance.new("UICorner")
sliderCorner.CornerRadius=UDim.new(0,8)
sliderCorner.Parent=sliderFrame
local  label=Instance.new("TextLabel")
label.Size=UDim2.new(1,-30,0,20)
label.Position=UDim2.new(0,15,0,5)
label.BackgroundTransparency=1
label.Text=name
label.TextColor3=Color3.fromRGB(255,255,255)
label.TextSize=12
label.Font=Enum.Font.Gotham
label.TextXAlignment=Enum.TextXAlignment.Left
label.Parent=sliderFrame
local  valueLabel=Instance.new("TextLabel")
valueLabel.Size=UDim2.new(0,70,0,20)
valueLabel.Position=UDim2.new(1,-75,0,5)
valueLabel.BackgroundTransparency=1
valueLabel.Text=defaultValue .. suffix
valueLabel.TextColor3=Color3.fromRGB(100,200,255)
valueLabel.TextSize=12
valueLabel.Font=Enum.Font.GothamBold
valueLabel.TextXAlignment=Enum.TextXAlignment.Right
valueLabel.Parent=sliderFrame
local  sliderBg=Instance.new("Frame")
sliderBg.Size=UDim2.new(1,-30,0,6)
sliderBg.Position=UDim2.new(0,15,1,-15)
sliderBg.BackgroundColor3=Color3.fromRGB(50,50,55)
sliderBg.BorderSizePixel=0
sliderBg.Parent=sliderFrame
local  sliderBgCorner=Instance.new("UICorner")
sliderBgCorner.CornerRadius=UDim.new(1,0)
sliderBgCorner.Parent=sliderBg
local  sliderFill=Instance.new("Frame")
sliderFill.Size=UDim2.new((defaultValue-minValue)/(maxValue-minValue),0,1,0)
sliderFill.BackgroundColor3=Color3.fromRGB(100,200,255)
sliderFill.BorderSizePixel=0
sliderFill.Parent=sliderBg
local  sliderFillCorner=Instance.new("UICorner")
sliderFillCorner.CornerRadius=UDim.new(1,0)
sliderFillCorner.Parent=sliderFill
local  sliderButton=Instance.new("TextButton")
sliderButton.Size=UDim2.new(1,0,1,0)
sliderButton.BackgroundTransparency=1
sliderButton.Text=""
sliderButton.Parent=sliderBg
local  dragging=false
local  function  updateSlider(input)
local  pos=math.clamp((input.Position.X-sliderBg.AbsolutePosition.X)/sliderBg.AbsoluteSize.X,0,1)
local  value=minValue+(maxValue-minValue)*pos
if  decimals then 
local  multiplier=10 ^ decimals
value=math.floor (value*multiplier+0.5)/multiplier
else 
value=math.floor (value)
end 
sliderFill.Size=UDim2.new(pos,0,1,0)
valueLabel.Text=value .. suffix
callback(value)
end 
sliderButton.MouseButton1Down:Connect(function  ()
dragging=true
end )
UserInputService.InputEnded:Connect(function  (input)
if  input.UserInputType==Enum.UserInputType.MouseButton1 then 
dragging=false
end 
end )
UserInputService.InputChanged:Connect(function  (input)
if  dragging and input.UserInputType==Enum.UserInputType.MouseMovement then 
updateSlider(input)
end 
end )
sliderButton.MouseButton1Click:Connect(function  (x,y)
updateSlider({Position=Vector2.new(x,y)})
end )
return  sliderFrame
end 
local  teleportTab=CreateTabButton("Teleport","🎯")
local  settingsTab=CreateTabButton("Settings","⚙️")
local  configTab=CreateTabButton("Config","💾")
local  teleportFrame=CreateTabFrame("Teleport")
local  settingsFrame=CreateTabFrame("Settings")
local  configFrame=CreateTabFrame("Config")
local  function  SwitchTab(tabName)
Teleporter.CurrentTab=tabName
teleportTab.BackgroundColor3=tabName=="Teleport" and Color3.fromRGB(100,200,255)or Color3.fromRGB(35,35,40)
teleportTab.TextColor3=tabName=="Teleport" and Color3.fromRGB(255,255,255)or Color3.fromRGB(200,200,200)
settingsTab.BackgroundColor3=tabName=="Settings" and Color3.fromRGB(100,200,255)or Color3.fromRGB(35,35,40)
settingsTab.TextColor3=tabName=="Settings" and Color3.fromRGB(255,255,255)or Color3.fromRGB(200,200,200)
configTab.BackgroundColor3=tabName=="Config" and Color3.fromRGB(100,200,255)or Color3.fromRGB(35,35,40)
configTab.TextColor3=tabName=="Config" and Color3.fromRGB(255,255,255)or Color3.fromRGB(200,200,200)
teleportFrame.Visible=tabName=="Teleport"
settingsFrame.Visible=tabName=="Settings"
configFrame.Visible=tabName=="Config"
end 
teleportTab.MouseButton1Click:Connect(function  ()SwitchTab("Teleport")end )
settingsTab.MouseButton1Click:Connect(function  ()SwitchTab("Settings")end )
configTab.MouseButton1Click:Connect(function  ()SwitchTab("Config")end )
local  playerNameBox=CreateTextBox(teleportFrame,"Enter player name or username...",CONFIG.SavedPlayerName)
playerNameBox:GetPropertyChangedSignal("Text"):Connect(function  ()
CONFIG.SavedPlayerName=playerNameBox.Text
end )
CreateButton(teleportFrame,"🎯 Teleport to Player",Color3.fromRGB(100,200,255),function  ()
if  CONFIG.SavedPlayerName ~="" then 
TeleportToPlayer(CONFIG.SavedPlayerName)
else 
warn("Please enter a player name")
end 
end )
CreateToggle(teleportFrame,"Auto Re-Teleport",CONFIG.AutoReteleport,function  (value)
CONFIG.AutoReteleport=value
if  value then 
StartAutoReteleport()
else 
StopAutoReteleport()
end 
end )
local  playerListFrame=Instance.new("Frame")
playerListFrame.Size=UDim2.new(1,0,0,200)
playerListFrame.BackgroundColor3=Color3.fromRGB(35,35,40)
playerListFrame.BorderSizePixel=0
playerListFrame.Parent=teleportFrame
local  playerListCorner=Instance.new("UICorner")
playerListCorner.CornerRadius=UDim.new(0,8)
playerListCorner.Parent=playerListFrame
local  playerListLabel=Instance.new("TextLabel")
playerListLabel.Size=UDim2.new(1,-10,0,25)
playerListLabel.Position=UDim2.new(0,5,0,5)
playerListLabel.BackgroundTransparency=1
playerListLabel.Text="Players in Server:"
playerListLabel.TextColor3=Color3.fromRGB(255,255,255)
playerListLabel.TextSize=13
playerListLabel.Font=Enum.Font.GothamBold
playerListLabel.TextXAlignment=Enum.TextXAlignment.Left
playerListLabel.Parent=playerListFrame
local  playerList=Instance.new("ScrollingFrame")
playerList.Name="PlayerList"
playerList.Size=UDim2.new(1,-10,1,-35)
playerList.Position=UDim2.new(0,5,0,30)
playerList.BackgroundColor3=Color3.fromRGB(45,45,50)
playerList.BorderSizePixel=0
playerList.ScrollBarThickness=4
playerList.CanvasSize=UDim2.new(0,0,0,0)
playerList.Parent=playerListFrame
local  playerListInnerCorner=Instance.new("UICorner")
playerListInnerCorner.CornerRadius=UDim.new(0,6)
playerListInnerCorner.Parent=playerList
local  playerListLayout=Instance.new("UIListLayout")
playerListLayout.Padding=UDim.new(0,3)
playerListLayout.Parent=playerList
playerListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function  ()
playerList.CanvasSize=UDim2.new(0,0,0,playerListLayout.AbsoluteContentSize.Y+5)
end )
local  function  UpdatePlayerList()
for  _,child in ipairs(playerList:GetChildren())do 
if  child:IsA("TextButton")then 
child:Destroy()
end 
end 
for  _,player in ipairs(Players:GetPlayers())do 
if  player ~=LocalPlayer then 
local  playerButton=Instance.new("TextButton")
playerButton.Size=UDim2.new(1,-5,0,30)
playerButton.BackgroundColor3=Color3.fromRGB(60,60,65)
playerButton.Text=" 👤 " .. player.DisplayName .. "(@" .. player.Name .. ")"
playerButton.TextColor3=Color3.fromRGB(255,255,255)
playerButton.TextSize=11
playerButton.Font=Enum.Font.Gotham
playerButton.TextXAlignment=Enum.TextXAlignment.Left
playerButton.BorderSizePixel=0
playerButton.Parent=playerList
local  playerButtonCorner=Instance.new("UICorner")
playerButtonCorner.CornerRadius=UDim.new(0,4)
playerButtonCorner.Parent=playerButton
playerButton.MouseButton1Click:Connect(function  ()
TeleportToPlayer(player.Name)
end )
playerButton.MouseButton2Click:Connect(function  ()
CONFIG.SavedPlayerName=player.Name
playerNameBox.Text=player.Name
print("✓ Set " .. player.Name .. " as target")
end )
end 
end 
end 
task.spawn(function  ()
while  true do 
UpdatePlayerList()
task.wait(2)
end 
end )
CreateToggle(settingsFrame,"Auto-Teleport on Execution",CONFIG.AutoTeleportOnExecution,function  (value)
CONFIG.AutoTeleportOnExecution=value
end )
CreateToggle(settingsFrame,"Auto-Teleport Enabled",CONFIG.AutoTeleportEnabled,function  (value)
CONFIG.AutoTeleportEnabled=value
end )
CreateToggle(settingsFrame,"Enable Custom WalkSpeed",CONFIG.WalkSpeedEnabled,function  (value)
CONFIG.WalkSpeedEnabled=value
if  value then 
SetupWalkSpeedLoop()
ApplyWalkSpeed()
else 
StopWalkSpeed()
end 
end )
CreateSlider(settingsFrame,"WalkSpeed",16,200,CONFIG.WalkSpeed,0,"",function  (value)
CONFIG.WalkSpeed=value
if  CONFIG.WalkSpeedEnabled then 
ApplyWalkSpeed()
end 
end )
CreateToggle(settingsFrame,"Close UI on Toggle",CONFIG.CloseUIOnToggle,function  (value)
CONFIG.CloseUIOnToggle=value
end )
local  methodFrame=Instance.new("Frame")
methodFrame.Size=UDim2.new(1,0,0,40)
methodFrame.BackgroundColor3=Color3.fromRGB(35,35,40)
methodFrame.BorderSizePixel=0
methodFrame.Parent=settingsFrame
local  methodCorner=Instance.new("UICorner")
methodCorner.CornerRadius=UDim.new(0,8)
methodCorner.Parent=methodFrame
local  methodLabel=Instance.new("TextLabel")
methodLabel.Size=UDim2.new(0.5,-10,1,0)
methodLabel.Position=UDim2.new(0,15,0,0)
methodLabel.BackgroundTransparency=1
methodLabel.Text="Teleport Method"
methodLabel.TextColor3=Color3.fromRGB(255,255,255)
methodLabel.TextSize=13
methodLabel.Font=Enum.Font.Gotham
methodLabel.TextXAlignment=Enum.TextXAlignment.Left
methodLabel.Parent=methodFrame
local  methodButton=Instance.new("TextButton")
methodButton.Size=UDim2.new(0,100,0,28)
methodButton.Position=UDim2.new(1,-110,0.5,-14)
methodButton.BackgroundColor3=Color3.fromRGB(100,200,255)
methodButton.Text=CONFIG.TeleportMethod
methodButton.TextColor3=Color3.fromRGB(255,255,255)
methodButton.TextSize=12
methodButton.Font=Enum.Font.GothamBold
methodButton.BorderSizePixel=0
methodButton.Parent=methodFrame
local  methodButtonCorner=Instance.new("UICorner")
methodButtonCorner.CornerRadius=UDim.new(0,6)
methodButtonCorner.Parent=methodButton
methodButton.MouseButton1Click:Connect(function  ()
CONFIG.TeleportMethod=CONFIG.TeleportMethod=="Instant" and "Smooth" or "Instant"
methodButton.Text=CONFIG.TeleportMethod
end )
CreateSlider(settingsFrame,"Re-Teleport Interval",0.5,5,CONFIG.ReteleportInterval,1,"s",function  (value)
CONFIG.ReteleportInterval=value
end )
CreateButton(settingsFrame,"🔄 Reset to Defaults",Color3.fromRGB(100,100,255),function  ()
CONFIG.AutoTeleportOnExecution=false
CONFIG.AutoTeleportEnabled=false
CONFIG.TeleportMethod="Instant"
CONFIG.ReteleportInterval=1
CONFIG.WalkSpeed=16
CONFIG.WalkSpeedEnabled=false
methodButton.Text=CONFIG.TeleportMethod
StopWalkSpeed()
print("✓ Settings reset to defaults")
end )
local  configNameBox=CreateTextBox(configFrame,"Enter config name...",Teleporter.ConfigName)
configNameBox:GetPropertyChangedSignal("Text"):Connect(function  ()
Teleporter.ConfigName=configNameBox.Text
end )
CreateButton(configFrame,"💾 Save Current Config",Color3.fromRGB(0,200,100),function  ()
if  Teleporter.ConfigName ~="" then 
if  SaveConfig(Teleporter.ConfigName)then 
UpdateConfigList()
end 
else 
warn("Please enter a config name")
end 
end )
CreateButton(configFrame,"📂 Load Config",Color3.fromRGB(100,150,255),function  ()
if  Teleporter.ConfigName ~="" then 
if  LoadConfig(Teleporter.ConfigName)then 
playerNameBox.Text=CONFIG.SavedPlayerName
end 
else 
warn("Please enter a config name")
end 
end )
CreateButton(configFrame,"🗑️ Delete Config",Color3.fromRGB(255,100,100),function  ()
if  Teleporter.ConfigName ~="" then 
if  DeleteConfig(Teleporter.ConfigName)then 
UpdateConfigList()
end 
end 
end )
local  autoLoadLabel=Instance.new("TextLabel")
autoLoadLabel.Size=UDim2.new(1,0,0,30)
autoLoadLabel.BackgroundColor3=Color3.fromRGB(35,35,40)
autoLoadLabel.Text="Auto-Load Config: " ..(CONFIG.AutoLoadConfig ~="" and CONFIG.AutoLoadConfig or "None")
autoLoadLabel.TextColor3=Color3.fromRGB(255,255,255)
autoLoadLabel.TextSize=12
autoLoadLabel.Font=Enum.Font.GothamBold
autoLoadLabel.BorderSizePixel=0
autoLoadLabel.Parent=configFrame
local  autoLoadCorner=Instance.new("UICorner")
autoLoadCorner.CornerRadius=UDim.new(0,8)
autoLoadCorner.Parent=autoLoadLabel
CreateButton(configFrame,"🔄 Set as Auto-Load",Color3.fromRGB(150,100,255),function  ()
if  Teleporter.ConfigName ~="" and Teleporter.SavedConfigs[Teleporter.ConfigName]then 
CONFIG.AutoLoadConfig=Teleporter.ConfigName
autoLoadLabel.Text="Auto-Load Config: " .. CONFIG.AutoLoadConfig
SaveConfig("_settings")
print("✓ Auto-load set to: " .. Teleporter.ConfigName)
else 
warn("Save the config first befor e setting auto-load")
end 
end )
local  configListFrame=Instance.new("Frame")
configListFrame.Size=UDim2.new(1,0,0,150)
configListFrame.BackgroundColor3=Color3.fromRGB(35,35,40)
configListFrame.BorderSizePixel=0
configListFrame.Parent=configFrame
local  configListCorner=Instance.new("UICorner")
configListCorner.CornerRadius=UDim.new(0,8)
configListCorner.Parent=configListFrame
local  configListLabel=Instance.new("TextLabel")
configListLabel.Size=UDim2.new(1,-10,0,25)
configListLabel.Position=UDim2.new(0,5,0,5)
configListLabel.BackgroundTransparency=1
configListLabel.Text="Saved Configs:"
configListLabel.TextColor3=Color3.fromRGB(255,255,255)
configListLabel.TextSize=13
configListLabel.Font=Enum.Font.GothamBold
configListLabel.TextXAlignment=Enum.TextXAlignment.Left
configListLabel.Parent=configListFrame
local  configList=Instance.new("ScrollingFrame")
configList.Name="ConfigList"
configList.Size=UDim2.new(1,-10,1,-35)
configList.Position=UDim2.new(0,5,0,30)
configList.BackgroundColor3=Color3.fromRGB(45,45,50)
configList.BorderSizePixel=0
configList.ScrollBarThickness=4
configList.CanvasSize=UDim2.new(0,0,0,0)
configList.Parent=configListFrame
local  configListInnerCorner=Instance.new("UICorner")
configListInnerCorner.CornerRadius=UDim.new(0,6)
configListInnerCorner.Parent=configList
local  configListLayout=Instance.new("UIListLayout")
configListLayout.Padding=UDim.new(0,3)
configListLayout.Parent=configList
configListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function  ()
configList.CanvasSize=UDim2.new(0,0,0,configListLayout.AbsoluteContentSize.Y+5)
end )
function  UpdateConfigList()
for  _,child in ipairs(configList:GetChildren())do 
if  child:IsA("TextButton")then 
child:Destroy()
end 
end 
for  name,_ in pairs(Teleporter.SavedConfigs)do 
if  name ~="_settings" then 
local  configButton=Instance.new("TextButton")
configButton.Size=UDim2.new(1,-5,0,25)
configButton.BackgroundColor3=Color3.fromRGB(60,60,65)
configButton.Text=" 📄 " .. name
configButton.TextColor3=Color3.fromRGB(255,255,255)
configButton.TextSize=11
configButton.Font=Enum.Font.Gotham
configButton.TextXAlignment=Enum.TextXAlignment.Left
configButton.BorderSizePixel=0
configButton.Parent=configList
local  configButtonCorner=Instance.new("UICorner")
configButtonCorner.CornerRadius=UDim.new(0,4)
configButtonCorner.Parent=configButton
configButton.MouseButton1Click:Connect(function  ()
configNameBox.Text=name
Teleporter.ConfigName=name
end )
end 
end 
end 
local  statusFrame=Instance.new("Frame")
statusFrame.Name="StatusFrame"
statusFrame.Size=UDim2.new(1,-30,0,50)
statusFrame.Position=UDim2.new(0,15,1,-60)
statusFrame.BackgroundColor3=Color3.fromRGB(35,35,40)
statusFrame.BorderSizePixel=0
statusFrame.Parent=mainFrame
local  statusCorner=Instance.new("UICorner")
statusCorner.CornerRadius=UDim.new(0,8)
statusCorner.Parent=statusFrame
local  statusIndicator=Instance.new("Frame")
statusIndicator.Name="StatusIndicator"
statusIndicator.Size=UDim2.new(0,10,0,10)
statusIndicator.Position=UDim2.new(0,12,0.5,-5)
statusIndicator.BackgroundColor3=Color3.fromRGB(100,200,255)
statusIndicator.BorderSizePixel=0
statusIndicator.Parent=statusFrame
local  indicatorCorner=Instance.new("UICorner")
indicatorCorner.CornerRadius=UDim.new(1,0)
indicatorCorner.Parent=statusIndicator
local  statusText=Instance.new("TextLabel")
statusText.Name="StatusText"
statusText.Size=UDim2.new(1,-35,1,0)
statusText.Position=UDim2.new(0,30,0,0)
statusText.BackgroundTransparency=1
statusText.Text="Ready to teleport"
statusText.TextColor3=Color3.fromRGB(200,200,200)
statusText.TextSize=11
statusText.Font=Enum.Font.Gotham
statusText.TextXAlignment=Enum.TextXAlignment.Left
statusText.TextWrapped=true
statusText.Parent=statusFrame
SwitchTab("Teleport")
Teleporter.UI=screenGui
Teleporter.StatusIndicator=statusIndicator
Teleporter.StatusText=statusText
Teleporter.UpdateConfigList=UpdateConfigList
Teleporter.PlayerNameBox=playerNameBox
return  screenGui
end 
function  UpdateStatus(text,color)
if  Teleporter.StatusText then 
Teleporter.StatusText.Text=text or "Ready to teleport"
if  color then 
Teleporter.StatusIndicator.BackgroundColor3=color
end 
end 
end 
local  function  Initialize()
print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
print("🎯 Player Teleporter v1.1")
print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
print("✓ Press RIGHT CTRL to toggle UI")
print("✓ Walkspeed control added")
print("✓ Config system enabled")
print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
LoadAllConfigs()
if  CONFIG.AutoLoadConfig ~="" and Teleporter.SavedConfigs[CONFIG.AutoLoadConfig]then 
LoadConfig(CONFIG.AutoLoadConfig)
print("✓ Auto-loaded config: " .. CONFIG.AutoLoadConfig)
end 
CreateUI()
UpdateConfigList()
if  CONFIG.AutoTeleportOnExecution and CONFIG.SavedPlayerName ~="" then 
task.wait(1)
print("🎯 Auto-teleporting to: " .. CONFIG.SavedPlayerName)
TeleportToPlayer(CONFIG.SavedPlayerName)
end 
if  CONFIG.AutoReteleport then 
StartAutoReteleport()
end 
if  CONFIG.WalkSpeedEnabled then 
SetupWalkSpeedLoop()
end 
UserInputService.InputBegan:Connect(function  (input,gameProcessed)
if  gameProcessed then  return  end 
if  input.KeyCode==Enum.KeyCode.RightControl then 
if  CONFIG.CloseUIOnToggle then 
Teleporter.UI:Destroy()
Cleanup()
else 
CONFIG.UIVisible=not CONFIG.UIVisible
if  Teleporter.UI then 
Teleporter.UI.Enabled=CONFIG.UIVisible
end 
print("UI: " ..(CONFIG.UIVisible and "Visible" or "Hidden"))
end 
end 
end )
end 
local  function  Cleanup()
StopAutoReteleport()
StopWalkSpeed()
if  Teleporter.UI then 
Teleporter.UI:Destroy()
end 
print("🎯 Player Teleporter Unloaded")
end 
Initialize()
return {
Cleanup=Cleanup,
Config=CONFIG,
TeleportToPlayer=TeleportToPlayer,
SaveConfig=SaveConfig,
LoadConfig=LoadConfig,
}