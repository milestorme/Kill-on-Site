-- Classic event adapters. No independent polling or automatic public sends.
local A={}; KillOnSight_ClassicAlerts=A
local U=KillOnSight_Util
local function enabled(key)
  local db=KillOnSight_DB
  return db and db.realmDB and db:GetProfile()[key]~=false and not U:IsDisabledInstance()
end
local spells={}
local function register(message,...)
  for i=1,select("#",...) do spells[select(i,...)]=message end
end
register("Sapped!",6770,2070,11297,51724)
register("Sheeped!",118,12824,12825,12826,28271,28272,61305,61721,61780)
register("Banished!",710,18647)
local input=CreateFrame("Frame",nil,UIParent)
input:Hide(); input:SetSize(1,1)
local ready,pending,active,untilAt
local targeted={}
function A:Reset()
  pending,active,untilAt=nil,nil,nil
  input:Hide()
  targeted={}
  self:Prepare()
end
function A:Prepare()
  if not ready and not U:IsCombatBlocked() and input.SetPropagateKeyboardInput then
    ready=pcall(function() input:SetPropagateKeyboardInput(true); input:EnableKeyboard(true) end)
  end
end
function A:Control(event,id)
  local msg=spells[id]; if not msg then return end
  if event=="SPELL_AURA_REMOVED" or event=="SPELL_AURA_BROKEN" or event=="SPELL_AURA_BROKEN_SPELL" then
    if active==id then active,pending=nil,nil; input:Hide() end
    return
  end
  if event~="SPELL_AURA_APPLIED" or not enabled("controlAlerts") then return end
  if active==id and GetTime()<untilAt then return end
  active,pending,untilAt=id,msg,GetTime()+60
  if UIErrorsFrame then UIErrorsFrame:AddMessage(msg,1,.65,.1) end
  if ready and KillOnSight_DB:GetProfile().controlSay==true then input:Show() end
end
local function stillControlled(id)
  if C_UnitAuras and C_UnitAuras.GetUnitAuraBySpellID then
    return C_UnitAuras.GetUnitAuraBySpellID("player",id)~=nil
  end
  for i=1,40 do
    if C_UnitAuras and C_UnitAuras.GetAuraDataByIndex then
      local a=C_UnitAuras.GetAuraDataByIndex("player",i,"HARMFUL")
      if not a then break end
      if a.spellId==id then return true end
    elseif UnitDebuff then
      local name,_,_,_,_,_,_,_,_,spell=UnitDebuff("player",i)
      if not name then break end
      if spell==id then return true end
    else break end
  end
  return false
end
input:SetScript("OnKeyDown",function()
  local msg=pending; pending=nil; input:Hide()
  if not msg or not active or GetTime()>untilAt or not enabled("controlAlerts") or KillOnSight_DB:GetProfile().controlSay~=true then return end
  local ok,found=pcall(stillControlled,active)
  local send=C_ChatInfo and C_ChatInfo.SendChatMessage or SendChatMessage
  if ok and found and send then pcall(send,msg,"SAY") end
end)
function A:CheckTarget(unit,knownID,knownName)
  if not unit or not UnitIsUnit(unit.."target","player") or (not knownID and (not UnitIsPlayer(unit) or not UnitCanAttack("player",unit))) or not enabled("targetedAlert") then return end
  local nearby=KillOnSight_Nearby
  if nearby and nearby.IsSuppressed and nearby:IsSuppressed(KillOnSight_DB:GetProfile()) then return end
  local id=knownID or UnitGUID(unit); local now=GetTime()
  if not id or (targeted[id] and now-targeted[id]<30) then return end
  targeted[id]=now
  local name=knownName or U:UnitPlayerName(unit) or UnitName(unit)
  if UIErrorsFrame then UIErrorsFrame:AddMessage("Targeting you: "..(name or "?"),1,.22,.15) end
  if KillOnSight_DB:GetProfile().targetedAlertSound~=false then KillOnSight_AlertAudio:Play("targeted") end
end
function A:Prune(now)
  for id,t in pairs(targeted) do if now-t>=30 then targeted[id]=nil end end
  if active and now>=untilAt then pending,active=nil,nil; input:Hide() end
end
