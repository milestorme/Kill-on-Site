-- Smoke test only. Frame methods emulate layout calls, not rendering or lockdown.
local root=arg[1] or "."
local build=tonumber(arg[2]) or 11509
local function noop() end
local function no() return false end
local function yes() return true end
local function zero() return 0 end
local function px() return 320 end
local methods={GetWidth=px,GetHeight=px,GetRight=px,GetLeft=zero,GetTop=px,GetBottom=zero,GetStringWidth=px,GetStringHeight=px,GetVerticalScroll=zero,GetVerticalScrollRange=zero,IsEnabled=yes,GetChecked=no,GetValue=zero,IsShown=function(t)return not t.hidden end,IsVisible=function(t)return not t.hidden end,SetText=function(t,v)t.txt=v end,GetText=function(t)return t.txt or "" end,SetID=function(t,id)t.id=id end,GetID=function(t)return t.id end,GetName=function(t)return t.label end,SetScript=function(t,k,v)t[k]=v end,Hide=function(t)t.hidden=true end,Show=function(t)t.hidden=false end,GetFont=function()return "font",12,"" end,GetParent=function(t)return t.parent end}
local mt={__index=function(t,k) if methods[k] then return methods[k] end;if k:match("^[A-Z]") then return noop end end}
local function element() return setmetatable({},mt) end
methods.CreateFontString=element;methods.CreateTexture=element;methods.GetFontString=element
CreateFrame=function(kind,name,parent)
 local f=element();f.label=name; f.parent=parent; f.Text=element();f.ScrollBar=element()
 if name then _G[name]=f; for _,suffix in ipairs({"Low","High","Text"}) do _G[name..suffix]=element() end end
 return f
end
methods.GetHighlightTexture=element;methods.GetNormalTexture=element
methods.NewDataObject=element;LibStub=function(_,optional) if not optional then return element() end end
FauxScrollFrame_GetOffset=zero;FauxScrollFrame_Update=noop;UnitIsUnit=no;GetRealZoneText=function()return "World" end
UIParent=element(); StaticPopupDialogs={}; SlashCmdList={};DEFAULT_CHAT_FRAME=element()
GetTime=os.time; time=os.time;date=os.date
GetBuildInfo=function()return "", "", "",build end
GetLocale=function() return arg[3] or "enUS" end
GetRealmName=function() return "Home" end;UnitFactionGroup=function()return "Alliance" end
UnitName=function()return "Player","Home" end; UnitFullName=UnitName
IsInInstance=no;IsInGuild=no;InCombatLockdown=no;UnitExists=no;UnitIsPlayer=no
UIDropDownMenu_SetWidth=noop;UIDropDownMenu_Initialize=noop;UIDropDownMenu_SetText=noop;hooksecurefunc=noop
C_Timer={After=noop,NewTicker=element};C_ChatInfo={RegisterAddonMessagePrefix=yes}
GetAddOnMetadata=function()return "4.0.0" end
wipe=function(t)for k in pairs(t)do t[k]=nil end;return t end
RAID_CLASS_COLORS={};UISpecialFrames={};GetCVar=function() return "1" end
for file in io.lines(root.."/KillOnSight.toc") do
 if file:find("%.lua$") then assert(loadfile(root.."/"..file))("KillOnSight",{}) end
end
local db=KillOnSight_DB
KillOnSight_Core:OnEvent("ADDON_LOADED","KillOnSight")
KillOnSight_Core:OnEvent("PLAYER_LOGIN")
KillOnSight_Core:OnEvent("PLAYER_ENTERING_WORLD")
local G=KillOnSight_GUI
db:AddPlayer("Red","KoS")
db:AddHonor("Green")
db:AddGuild("Test Guild","Guild")
for i=1,1000 do db:NoteEnemySeen("Red"..i,"ROGUE","Test Guild","Player-"..i) end
local tags=0;local tag=KillOnSight_Util.ClassicTags
KillOnSight_Util.ClassicTags=function(...) tags=tags+1;return tag(...) end
G:Show()
local f=KillOnSight_MainFrame
for i=1,8 do f:ShowTab(i); assert(f.tabPanels[i]:IsShown()) end
assert(tags>0 and tags<100,"Stats row budget "..tags)
G:OpenBounty(nil,true)
local p=KillOnSight_Bounty.panel
for _,mode in ipairs({"Claims","Board","Leaderboard","Revenge"})do p.mode=mode;p:Refresh() end
G:OpenAlerts();G:OpenHonor()
SlashCmdList.KILLONSIGHT("whatsnew")
assert(KillOnSight_WhatsNewFrame)
print("UI smoke OK",build,GetLocale(),tags,"formatted stats rows")
local B=KillOnSight_Bounty
B.scope="test"; B.me="player-home"; B.rosterReady=true
B.roster={["player-home"]={name="Player-Home",rank=0},["ally-home"]={name="Ally-Home",rank=1}}
B.store={records={},serials={}}; B:Changed()
assert(B:Place("Red-Home","shared",25,false))
G:OpenBounty("Red")
p:SettingsDialog(); p:NotificationsDialog(); p:RevengeDialog()
KillOnSight_Share:Open("KOS",{"Red-Home"})
db:GetProfile().nearbySound=false
KillOnSight_Nearby:Seen("Blue-Other","MAGE",nil,nil,60,"Player-X")
KillOnSight_Nearby:Refresh()
assert(KillOnSight_Nearby.entries["blue-other"])
