local T = _G.KillOnSight_BountyText or function(s) return s end
local B=_G.KillOnSight_Bounty
local function label(p,text,x,y,w,font)
  local f=p:CreateFontString(nil,"OVERLAY",font or "GameFontHighlightSmall"); f:SetPoint("TOPLEFT",x,y); f:SetWidth(w or 200); f:SetJustifyH("LEFT"); f:SetText(T(text)); return f
end
local nonEnglish = GetLocale and GetLocale() ~= "enUS"
local function buttonText(f,text,forceFit)
  if f.kosLastText==text then return end
  f.kosLastText=text
  f:SetText(text)
  -- Fit column headers in every locale; other English buttons keep their existing font.
  if (not nonEnglish and not forceFit) or not f.GetFontString then return end
  local fs=f:GetFontString(); if not fs or not fs.GetFont or not fs.GetStringWidth or not fs.SetFont or not f.GetWidth then return end
  if not f.kosFont then local path,size,flags=fs:GetFont(); if not path or not size then return end; f.kosFont={path,size,flags} end
  local base=f.kosFont; fs:SetFont(base[1],base[2],base[3])
  local width=fs:GetStringWidth(); local available=f:GetWidth()-12
  if width and available>0 and width>available then fs:SetFont(base[1],math.max(8,math.floor(base[2]*available/width)),base[3]) end
end
local function button(p,text,x,y,w,fn)
  local f=CreateFrame("Button",nil,p,"UIPanelButtonTemplate"); f:SetSize(w,24); f:SetPoint("TOPLEFT",x,y); buttonText(f,T(text)); f:SetScript("OnClick",fn); return f
end
local function edit(p,x,y,w,max)
  local f=CreateFrame("EditBox",nil,p,"InputBoxTemplate"); f:SetSize(w,24); f:SetPoint("TOPLEFT",x,y); f:SetAutoFocus(false); f:SetMaxLetters(max); f:SetScript("OnEscapePressed",function(self) self:ClearFocus() end); return f
end
local function check(p,text,x,y,w,fn)
  local f=CreateFrame("CheckButton",nil,p,"UICheckButtonTemplate"); f:SetPoint("TOPLEFT",x,y); label(p,text,x+29,y-8,w); f:SetScript("OnClick",fn); return f
end
local function panel(p,x,y,w,h)
  local f=CreateFrame("Frame",nil,p,"BackdropTemplate"); f:SetSize(w,h); f:SetPoint("TOPLEFT",x,y)
  f:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=12,insets={left=3,right=3,top=3,bottom=3}})
  f:SetBackdropColor(.035,.035,.045,.94); f:SetBackdropBorderColor(.36,.33,.28,1); return f
end
local function esc(s) return tostring(s or ""):gsub("|","||") end
local function gold(s) return "|cffffd100"..esc(s).."|r" end
local function who(k) return esc((B.roster[k] or {}).name or k) end
local function stamp(id)
  local at=tonumber((id or ""):match("^(%d+)%.")); if at then local ok,value=pcall(date,"%d %b %Y %H:%M",at); if ok and value then return value end end; return T("Unknown time")
end
local function stats(name) local d=_G.KillOnSight_DB; return d and d:StatsGetPlayer(name) or {} end
local function class(name) local s=stats(name); local c=s.classFile or s.class; return type(c)=="string" and c:upper() or nil end
local function colored(name)
  local c=class(name); local color=c and RAID_CLASS_COLORS and RAID_CLASS_COLORS[c]
  return color and ("|cff%02x%02x%02x%s|r"):format(math.floor(color.r*255),math.floor(color.g*255),math.floor(color.b*255),esc(name)) or esc(name)
end
local function status(owner,id,r)
  if B:IsCompleted(owner,id,r) then return "Claimed" end
  return r.active and "Open" or "Closed"
end
local stateColors={Achieved="|cff72db83",Open="|cff40ff40",Claimed="|cffffd100",Closed="|cff999999",Pending="|cffff9933",Approved="|cff40ff40",Rejected="|cffff5555"}
local function state(s) local color=stateColors[s]; return color and (color..T(s).."|r") or esc(T(s)) end
function B:Open(name)
  if _G.KillOnSight_Util:IsCombatBlocked() then self:Print(T("Open Bounty after combat.")); return end
  local g=_G.KillOnSight_GUI; if g and g.OpenBounty then g:OpenBounty(name) end
end
function B:CreatePanel(parent)
  if self.panel then return self.panel end
  local p=CreateFrame("Frame",nil,parent); p:SetPoint("TOPLEFT",12,-45); p:SetPoint("BOTTOMRIGHT",-12,12); self.panel=p
  p.mode="Board"; p.offset=0; p.claimOffset=0; p.sort="points"; p.desc=true
  local function result(ok,why) p.status:SetText(ok and T("Saved. Guild updates queued.") or esc(T(why or "Unavailable"))); p:Refresh(); return ok end
  local function switch(mode) p.mode=mode; p.offset=0; p.claimOffset=0; p.selected=nil; p.sort=mode=="Revenge" and "at" or "points"; p.desc=true; p.closed:SetChecked(false); p:Refresh() end
  button(p,"Bounty Board",0,0,120,function() switch("Board") end)
  button(p,"Claims",125,0,80,function() switch("Claims") end)
  button(p,"Leaderboard",210,0,110,function() switch("Leaderboard") end)
  p.post=button(p,"Post Bounty",325,0,110,function() p:PostDialog() end)
  button(p,"Sync",440,0,65,function() B:ManualSync(); p:Refresh() end)
  p.settings=button(p,"Bounty Settings",510,0,125,function() p:SettingsDialog() end)
  button(p,"Revenge Settings",640,0,135,function() p:RevengeDialog() end)
  button(p,"Revenge",780,0,105,function() switch("Revenge") end)
  p.notifications=button(p,"Notifications",890,0,140,function() p:NotificationsDialog() end)
  p.guild=label(p,"",4,-34,1020)
  label(p,"Search",4,-59,50); p.search=edit(p,60,-53,245,64)
  p.search:SetScript("OnTextChanged",function() p.offset=0; p.selected=nil; p:Refresh() end)
  p.closed=check(p,"",315,-50,0,function() p.offset=0; p:Refresh() end)
  p.closedText=label(p,"Show closed",344,-58,110)
  local list=panel(p,0,-88,605,432); local d=panel(p,613,-88,419,432)
  p.cols={}; p.rows={}; local boardWidths={146,109,126,72,68,58}; local revengeWidths={168,74,58,99,90,96}
  local widths=boardWidths; local pos={10,156,265,391,463,531}
  local headers={"Target","Bounty","Posted By","Status","Claims","Type"}; local keys={"name","points","author","status","claims","type"}
  for i=1,6 do
    local index=i
    p.cols[i]=button(list,headers[i],pos[i],-8,widths[i]-3,function()
      local k=(p.mode=="Claims" and ({"name","author","creator","status","points","type"}) or p.mode=="Leaderboard" and ({"name","points","claims"}) or p.mode=="Revenge" and ({"name","status","deaths","kills","at","last"}) or keys)[index]
      if not k then return end
      if p.sort==k then p.desc=not p.desc else p.sort=k; p.desc=(k=="points" or k=="claims") end; p.offset=0; p:Refresh()
    end)
  end
  for i=1,14 do
    local r=CreateFrame("Button",nil,list); r:SetSize(585,25); r:SetPoint("TOPLEFT",10,-36-(i-1)*25)
    local stripe=r:CreateTexture(nil,"BACKGROUND"); stripe:SetAllPoints(); stripe:SetColorTexture(1,1,1,i%2==0 and .035 or .01)
    r.sel=r:CreateTexture(nil,"ARTWORK"); r.sel:SetAllPoints(); r.sel:SetColorTexture(.35,.17,.55,.42); r.sel:Hide()
    r:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight","ADD")
    r.icon=r:CreateTexture(nil,"ARTWORK"); r.icon:SetSize(16,16); r.icon:SetPoint("LEFT",2,0); r.icon:SetTexture("Interface\\Glues\\CharacterCreate\\UI-CharacterCreate-Classes"); r.icon:Hide()
    r.cells={}; for j=1,6 do local f=label(r,"",pos[j]-8,-6,widths[j]-8); f:SetWordWrap(false); r.cells[j]=f end
    r:SetScript("OnClick",function(self) if self.key then p.selected=self.key; p.claimOffset=0; p:Refresh() end end); p.rows[i]=r
  end
  -- Revenge uses different fields. Reflow only when switching to/from that view.
  local function layoutColumns(mode)
    local nextWidths=mode=="Revenge" and revengeWidths or boardWidths
    if widths==nextWidths then return end
    widths=nextWidths; local x=10
    for j,w in ipairs(widths) do
      pos[j]=x; local b=p.cols[j]; b:ClearAllPoints(); b:SetPoint("TOPLEFT",x,-8); b:SetWidth(w-3); b.kosLastText=nil
      for _,r in ipairs(p.rows) do
        local f=r.cells[j]; f:ClearAllPoints(); f:SetPoint("TOPLEFT",x-8,-6); f:SetWidth(w-8)
      end
      x=x+w
    end
  end
  list:EnableMouseWheel(true); list:SetScript("OnMouseWheel",function(_,delta) p.offset=math.max(0,p.offset-delta*3); p:Refresh() end)
  button(list,"Previous",10,-392,80,function() p.offset=math.max(0,p.offset-14); p:Refresh() end)
  button(list,"Next",95,-392,65,function() p.offset=p.offset+14; p:Refresh() end)
  p.count=label(list,"",174,-399,410)
  p.detailIcon=d:CreateTexture(nil,"ARTWORK"); p.detailIcon:SetSize(34,34); p.detailIcon:SetPoint("TOPLEFT",12,-13); p.detailIcon:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcon_8")
  p.title=label(d,"Bounty Hunters",55,-14,350,"GameFontNormalLarge")
  p.sub=label(d,"",55,-40,350); p.sub:SetWordWrap(false)
  p.body=label(d,"",12,-60,395); p.body:SetWordWrap(true); p.body:SetHeight(101); p.body:SetJustifyV("TOP")
  p.claimHeader=label(d,"",12,-164,395,"GameFontNormal")
  p.claimRows={}
  for i=1,3 do
    local r=CreateFrame("Frame",nil,d); r:SetSize(395,54); r:SetPoint("TOPLEFT",12,-186-(i-1)*55)
    r.text=label(r,"",0,0,395); r.text:SetHeight(36); r.text:SetJustifyV("TOP"); r.text:SetWordWrap(true)
    r.yes=button(r,"Approve",225,-31,80,function() if r.item then result(B:Decide(r.item.owner,r.item.id,true)) end end)
    r.no=button(r,"Reject",310,-31,80,function() if r.item then result(B:Decide(r.item.owner,r.item.id,false)) end end)
    p.claimRows[i]=r
  end
  p.prevClaim=button(d,"<",12,-354,32,function() p.claimOffset=math.max(0,p.claimOffset-3); p:Refresh() end)
  p.nextClaim=button(d,">",49,-354,32,function() p.claimOffset=p.claimOffset+3; p:Refresh() end)
  p.claimCount=label(d,"",90,-361,310)
  p.action=button(d,"Claim Bounty",12,-392,124,function() if p.selection then if p.mode=="Revenge" then p:PostDialog(p.selection.name) else p:ClaimDialog(p.selection) end end end)
  p.edit=button(d,"Edit Bounty",142,-392,124,function() if p.selection then p:PostDialog(nil,p.selection) end end)
  p.close=button(d,"Close Bounty",272,-392,130,function() local x=p.selection; if x then p:CloseDialog(x) end end)
  p.status=label(p,"",4,-527,1020)
  p.syncStatus=label(p,"",4,-545,1020)
  -- One reusable modal, created on demand; no OnUpdate or permanent polling.
  function p:Modal(title,h)
    if self.modal then self.modal:Hide() end
    local m=CreateFrame("Frame",nil,self,"BackdropTemplate"); self.modal=m; m:SetSize(550,h); m:SetPoint("CENTER",self,"CENTER",0,0); m:SetFrameStrata("DIALOG"); m:EnableMouse(true)
    m:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=16,insets={left=4,right=4,top=4,bottom=4}}); m:SetBackdropColor(.045,.045,.055,1); m:SetBackdropBorderColor(.68,.55,.28,1)
    label(m,title,18,-14,490,"GameFontNormalLarge"); button(m,"X",510,-9,28,function() m:Hide() end)
    return m
  end
  -- Each dialog is created once and reused; switching never accumulates frames.
  function p:ShowDialog(key,title,h,build)
    if self.modal then self.modal:Hide() end
    self.dialogs=self.dialogs or {}; local m=self.dialogs[key]
    if not m then m=self:Modal(T(title),h); self.dialogs[key]=m; build(m) end
    self.modal=m; m.scope=B.scope; m.me=B.me; m:Show(); return m
  end
  function p:PostDialog(name,x)
    if not B:Ready() then result(false,"Guild roster unavailable. Press Sync."); return end
    local m=self:ShowDialog("post","Post / Edit Bounty",300,function(f)
      label(f,"Target (Name-Realm)",20,-48,200); f.name=edit(f,24,-65,500,64)
      f.tiers={}; for i=1,5 do local index=i; f.tiers[i]=button(f,"",20+(i-1)*102,-100,99,function() f.points:SetText(tostring(B:TierPoints(index))) end) end
      label(f,"Points",20,-145,65); f.points=edit(f,86,-138,75,6); f.points:SetNumeric(true)
      f.hint=label(f,"",174,-145,345); f.points:SetScript("OnTextChanged",function() local n=tonumber(f.points:GetText()); local t,c=B:Tier(n or 0); f.hint:SetText("|c"..c..t.."|r  -  "..T("Virtual points, not gold")) end)
      label(f,"Reason (shared with guild; 100 bytes max)",20,-179,500); f.note=edit(f,24,-196,500,100)
      f.repeatable=check(f,"Repeatable - stays open after approved claims",18,-225,490)
      f.save=button(f,"Post Bounty",205,-263,140,function()
        local ok,why,id
        if f.offer then ok,why,id=B:Replace(f.offer.owner,f.offer.id,f.note:GetText(),f.points:GetText(),f.repeatable:GetChecked()) else ok,why=B:Place(KillOnSight_Identity:Qualify(f.name:GetText()),f.note:GetText(),f.points:GetText(),f.repeatable:GetChecked()) end
        if ok then f:Hide(); p.mode="Board"; p.search:SetText(""); if id then p.selected=B.me.."|"..id end end; result(ok,why)
      end)
    end)
    m.offer=x; m.name:SetText(x and x.record.target or name or ""); if x then m.name:Disable() else m.name:Enable() end
    local short={"Annoyance","Ganker","Camper","Nemesis","Wanted"}
    for i,b in ipairs(m.tiers) do buttonText(b,"|c"..B.tierColors[i]..B:TierPoints(i).."|r "..T(short[i])) end
    m.points:SetText(tostring(x and x.record.points or B:TierPoints(name and B:SuggestedTier(name) or 3))); m.note:SetText(x and x.record.note or ""); m.repeatable:SetChecked(x and x.record.repeatable or false); buttonText(m.save,x and T("Replace Offer") or T("Post Bounty"))
    m.hint:SetText(x and T("Editing closes the old offer; pending claims expire.") or m.hint:GetText()); if not x and not name then m.name:SetFocus() else m.points:SetFocus() end
  end
  function p:ClaimDialog(x)
    local m=self:ShowDialog("claim","Claim Bounty",200,function(f)
      f.info=label(f,"",20,-47,510); f.info:SetWordWrap(true)
      label(f,"Optional claim note (60 bytes max)",20,-105,500); f.note=edit(f,24,-123,500,60)
      button(f,"Submit Claim",205,-161,140,function() if f.offer and result(B:Claim(f.offer.owner,f.offer.id,"manual",f.note:GetText())) then f:Hide() end end)
    end)
    m.offer=x; m.info:SetText(colored(x.record.target).."  "..gold(T("%d pts"):format(x.record.points)).."\n"..T("Manual claim; the creator or an officer must approve it.")); m.note:SetText("")
  end
  function p:CloseDialog(x)
    local m=self:ShowDialog("close","Close Bounty",142,function(f)
      f.info=label(f,"",20,-48,510); f.info:SetWordWrap(true)
      button(f,"Close Bounty",205,-105,140,function() if f.offer and result(B:Withdraw(f.offer.owner,f.offer.id)) then f:Hide() end end)
    end)
    m.offer=x; m.info:SetText(T("Close your offer on %s? Approved claims remain in history. Pending claims can no longer be approved."):format(esc(x.record.target)))
  end
  function p:SettingsDialog()
    local m=self:ShowDialog("settings","Bounty Settings",475,function(f)
      f.values={}; for i=1,5 do label(f,T(B.tierNames[i]),24,-50-(i-1)*34,200); f.values[i]=edit(f,230,-44-(i-1)*34,100,6); f.values[i]:SetNumeric(true) end
      f.alerts=check(f,"Nearby bounty alerts",20,-220,400)
      f.auto=check(f,"Suggest higher tiers after verified PvP deaths",20,-251,490)
      label(f,"Deaths per tier (five increasing values)",24,-287,300); f.thresholds=edit(f,335,-280,190,30)
      f.postAuto=check(f,"Automatically post / raise my automatic bounties",20,-312,480)
      f.complete=check(f,"Show approved bounty completion notifications",20,-342,480)
      f.announce=check(f,"Announce my newly approved bounties in guild chat",20,-372,480)
      label(f,"Automatic offers are one-time. Manual offers and existing claims are protected.",24,-408,500)
      button(f,"Save Settings",205,-442,140,function()
        if not B:Ready() or f.scope~=B.scope or f.me~=B.me then result(false,"Guild roster unavailable or changed"); return end
        local values={}; for i,e in ipairs(f.values) do local n=tonumber(e:GetText()); if not n or n~=math.floor(n) or n<1 or n>100000 or (i>1 and n<=values[i-1]) then result(false,"Tiers must be increasing whole numbers (1-100000)."); return end; values[i]=n end
        local thresholds=B:ParseThresholds(f.thresholds:GetText()); if not thresholds then result(false,"Use five increasing death counts (1-1000), separated by commas."); return end
        local prefs=B:ProgressPrefs(true); prefs.thresholds=thresholds; prefs.autoPost=not not f.postAuto:GetChecked(); prefs.completionAlerts=not not f.complete:GetChecked(); prefs.guildAnnouncements=not not f.announce:GetChecked()
        if not prefs.guildAnnouncements then B:ClearCompletionQueue() end
        B.store.tierPoints=values; B.store.alerts=not not f.alerts:GetChecked(); B.store.autoTier=not not f.auto:GetChecked(); f:Hide(); result(true)
      end)
    end)
    local prefs=B:ProgressPrefs() or {}; local thresholds={}
    for i,e in ipairs(m.values) do e:SetText(tostring(B:TierPoints(i))); thresholds[i]=B:DeathThreshold(i) end
    m.thresholds:SetText(table.concat(thresholds,", ")); m.alerts:SetChecked(B:AlertsEnabled()); m.auto:SetChecked(not B.store or B.store.autoTier~=false)
    m.postAuto:SetChecked(prefs.autoPost==true); m.complete:SetChecked(prefs.completionAlerts~=false); m.announce:SetChecked(prefs.guildAnnouncements==true)
  end
  function p:NotificationsDialog()
    local opts={{"syncLogin","Show login synchronization summary",true},{"syncManual","Show manual synchronization feedback",true},{"noticeNew","Notify when a new guild bounty is posted",true},{"noticeIncrease","Notify when a bounty reward increases",true},{"noticeClaim","Notify when a claim is submitted on my bounty",true},{"noticeComplete","Notify when a guild bounty is completed",false},{"noticeWithdraw","Notify when a bounty is withdrawn",false},{"noticeSound","Play sound for new guild bounties",false}}
    local m=self:ShowDialog("notifications","Notifications",350,function(f)
      f.options={}; for i,o in ipairs(opts) do f.options[o[1]]=check(f,o[2],20,-42-(i-1)*32,490) end
      button(f,"Save Settings",205,-315,140,function()
        if not B:Ready() or f.scope~=B.scope or f.me~=B.me then f:Hide(); return end
        local prefs=B:SyncPrefs(true); for k,c in pairs(f.options) do prefs[k]=not not c:GetChecked() end; f:Hide(); self:Refresh()
      end)
    end)
    local prefs=B:SyncPrefs(); for _,o in ipairs(opts) do local v=prefs[o[1]]; m.options[o[1]]:SetChecked(v==true or (v==nil and o[3])) end
  end
  function p:RevengeDialog()
    local m=self:ShowDialog("revenge","Revenge Settings",420,function(f)
      f.options={}; local opts={{"enabled","Enable revenge tracking"},{"alerts","Show revenge notifications"},{"sound","Play revenge sound"},{"say","Announce revenge in Say chat"},{"party","Announce revenge in Party chat"},{"guild","Announce revenge in Guild chat"},{"screenshot","Automatically capture revenge screenshots"},{"stats","Display revenge status in Stats"},{"nearbyTag","Display revenge tag in Nearby"},{"nearbyAlert","Notify when a revenge target is nearby"}}
      for i,o in ipairs(opts) do f.options[o[1]]=check(f,o[2],20,-42-(i-1)*32,490) end
      label(f,"Revenge is personal. Bounty claims and escalation are independent.",24,-367,500)
      button(f,"Save Settings",205,-392,140,function()
        if f.character~=B:RevengeCharacter() then f:Hide(); return end
        local prefs=B:RevengePrefs(true); if not prefs then return end
        for k,c in pairs(f.options) do prefs[k]=not not c:GetChecked() end
        if prefs.enabled==false then for _,r in pairs(B:RevengeStore() or {}) do if not r.avenged then r.avenged=true; r.skipped=true end end end
        B:ClearRevengeQueue(); f:Hide(); self:Refresh(); B:RefreshRevengeDetail()
        local gui=_G.KillOnSight_GUI; if gui and gui.RefreshAll then gui:RefreshAll() end
      end)
    end)
    m.character=B:RevengeCharacter(); local prefs=B:RevengePrefs() or {}
    for k,c in pairs(m.options) do local on=k=="enabled" or k=="alerts" or k=="sound" or k=="stats" or k=="nearbyTag" or k=="nearbyAlert"; c:SetChecked((on and prefs[k]~=false) or prefs[k]==true) end
  end
  function p:RefreshRevengeDetail()
    local x=self.selection
    if self.mode=="Board" and x then local s=stats(x.record.target); self.sub:SetText((B:RevengeStatus(x.record.target,s.guid) or "").."  "..esc(s.guild or "").."   "..esc((LOCALIZED_CLASS_NAMES_MALE or {})[class(x.record.target) or ""] or class(x.record.target) or "")) end
  end
  function p:Refresh()
    if not self:IsVisible() then return end
    if self.modal and (self.modal.scope~=B.scope or self.modal.me~=B.me) then self.modal:Hide() end
    local ready=B:Ready(); self.post:SetEnabled(not not ready); self.settings:SetEnabled(not not ready); self.notifications:SetEnabled(not not ready); self.closed:SetShown(self.mode=="Board" or self.mode=="Revenge"); self.closedText:SetShown(self.mode=="Board" or self.mode=="Revenge"); self.closedText:SetText(T(self.mode=="Revenge" and "Show completed" or "Show closed")); self.syncStatus:SetText(B:SyncDisplay())
    local rows,claimMap={},{}; local filter=self.search:GetText():lower(); local open=0
    local function add(x) if filter=="" or x.hay:lower():find(filter,1,true) then rows[#rows+1]=x end end
    if B:HasStore() and self.mode~="Revenge" then
      if self.mode~="Leaderboard" then
      for owner,records in pairs(B.store.records) do for id,r in pairs(records) do if r.kind=="C" then
        local b=B:Record(r.bowner,r.bid); if b and b.kind=="B" then
          local st=B.decisions[owner.."|"..id] or ((b.active and not B:IsCompleted(r.bowner,r.bid,b)) and "Pending" or "Unavailable")
          local item={owner=owner,id=id,record=r,status=st,key=owner.."|"..id,name=r.target,author=(B.roster[owner] or {}).name or owner,creator=(B.roster[r.bowner] or {}).name or r.bowner,points=b.points,type=r.evidence,hay=r.target.." "..owner.." "..r.bowner.." "..(r.note or "")}
          local k=r.bowner.."|"..r.bid; claimMap[k]=claimMap[k] or {}; table.insert(claimMap[k],item)
          if self.mode=="Claims" then add(item) end
        end
      end end end
      end
      if self.mode=="Board" then
        for owner,records in pairs(B.store.records) do for id,r in pairs(records) do if r.kind=="B" then
          local st=status(owner,id,r); if st=="Open" then open=open+1 end
          if st=="Open" or self.closed:GetChecked() then
            local key=owner.."|"..id; local claims=claimMap[key] or {}; local pending,approved=0,0; for _,c in ipairs(claims) do if c.status=="Pending" then pending=pending+1 elseif c.status=="Approved" then approved=approved+1 end end
            local a=(B.roster[owner] or {}).name or owner
            add({key=key,owner=owner,id=id,record=r,status=st,name=r.target,points=r.points,author=a,claims=pending*10000+approved,type=r.repeatable and "Repeat" or "Once",hay=r.target.." "..a.." "..r.note.." "..(filter~="" and (stats(r.target).guild or "") or ""),pending=pending,approved=approved})
          end
        end end end
      elseif self.mode=="Leaderboard" then
        for owner,r in pairs(B.leaders or {}) do local n=(B.roster[owner] or {}).name or owner; add({key=owner,name=n,points=r.points,claims=r.kills,hay=n}) end
      end
    end
    if self.mode=="Revenge" then
      local prefs=B:RevengePrefs() or {}; local now=B:Now()
      if prefs.enabled~=false then for key,r in pairs(B:RevengeStore() or {}) do
        if not r.skipped and now-r.at<=30*86400 and (not r.avenged or self.closed:GetChecked()) then
          local s=stats(key); local name=r.name or s.fullName or (s.name and B:Key(s.name)==key and s.name) or key
          add({key=key,name=name,record=r,status=r.avenged and "Achieved" or "Pending",deaths=r.count or 0,kills=r.revengeCount or 0,at=r.at,last=r.lastRevengeAt or 0,hay=name})
        end
      end end
    end
    self.guild:SetText(self.mode=="Revenge" and T("Personal revenge targets — independent of guild membership.") or ready and (gold(self.mode=="Board" and (T("%d open bounties"):format(open)) or T(self.mode)).."   "..esc(B.scope).."   -   "..T("Points are virtual; claims require creator or officer approval.")) or T("Guild roster unavailable. Join a guild and press Sync."))
    local heads=self.mode=="Claims" and {"Target","Claimant","Posted By","Status","Points","Evidence"} or self.mode=="Leaderboard" and {"Hunter","Points","Approved"} or self.mode=="Revenge" and {"Target","Status","Deaths","Revenge kills","Last death","Last revenge"} or headers
    local ks=self.mode=="Claims" and {"name","author","creator","status","points","type"} or self.mode=="Leaderboard" and {"name","points","claims"} or self.mode=="Revenge" and {"name","status","deaths","kills","at","last"} or keys
    layoutColumns(self.mode)
    for i,b in ipairs(self.cols) do b:SetShown(heads[i]~=nil); if heads[i] then buttonText(b,T(heads[i])..(ks[i]==self.sort and (self.desc and " v" or " ^") or ""),true) end end
    local valid=false; for _,k in ipairs(ks) do if k==self.sort then valid=true end end; if not valid then self.sort=self.mode=="Revenge" and "at" or "points"; self.desc=true end
    local sort,desc=self.sort,self.desc
    for _,x in ipairs(rows) do local v=x[sort]; x.sortValue=type(v)=="string" and v:lower() or v end
    table.sort(rows,function(a,b) local va,vb=a.sortValue,b.sortValue; if va==vb then return a.key<b.key end; if desc then return va>vb else return va<vb end end)
    self.offset=math.min(self.offset,math.max(0,#rows-14)); self.count:SetText(#rows==0 and T("No matching entries") or T("%d-%d of %d"):format(self.offset+1,math.min(self.offset+14,#rows),#rows))
    self.selection=nil; for _,x in ipairs(rows) do if x.key==self.selected then self.selection=x; break end end
    for i,r in ipairs(self.rows) do local x=rows[self.offset+i]; r.key=x and x.key; r:SetShown(x~=nil); if x then
      local cells
      if self.mode=="Board" then
        local offer=x.record; local tier,color=B:Tier(x.points)
        cells={colored(x.name),"|c"..color..x.points.."|r "..esc(tier),x.owner==B.me and "|cff40ff40"..T("You").."|r" or who(x.owner),state(x.status),(x.pending>0 and "|cffff9933"..x.pending.." "..T("new").."|r " or "")..x.approved,offer.repeatable and T("Repeat") or T("Once")}
      elseif self.mode=="Claims" then cells={colored(x.name),who(x.owner),who(x.record.bowner),state(x.status),gold(x.points),T(x.type)}
      elseif self.mode=="Revenge" then cells={colored(x.name),state(x.status),tostring(x.deaths),tostring(x.kills),date("%d %b",x.at),x.last>0 and date("%d %b",x.last) or "--"}
      else cells={who(x.key),gold(x.points),tostring(x.claims)} end
      for j,f in ipairs(r.cells) do f:SetText(cells[j] or "") end
      local cl=self.mode~="Leaderboard" and class(x.name); local coords=cl and CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[cl]
      r.icon:SetShown(not not coords); if coords then r.icon:SetTexCoord(unpack(coords)) end
      r.cells[1]:ClearAllPoints(); r.cells[1]:SetPoint("TOPLEFT",coords and 23 or 2,-6); r.cells[1]:SetWidth(widths[1]-(coords and 29 or 8)); r.sel:SetShown(x.key==self.selected)
    end end
    local x=self.selection; local claims={};
    local cl=x and self.mode~="Leaderboard" and class(x.name); local coords=cl and CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[cl]
    self.detailIcon:SetTexture(coords and "Interface\\Glues\\CharacterCreate\\UI-CharacterCreate-Classes" or "Interface\\TargetingFrame\\UI-RaidTargetingIcon_8")
    if coords then self.detailIcon:SetTexCoord(unpack(coords)) else self.detailIcon:SetTexCoord(0,1,0,1) end
     buttonText(self.action,T(self.mode=="Revenge" and "Place Bounty" or "Claim Bounty")); self.action:Hide(); self.edit:Hide(); self.close:Hide(); self.claimHeader:SetText("")
    if self.mode=="Board" and x then
      local r=x.record; local tier,c=B:Tier(r.points); local s=stats(r.target); self.title:SetText(colored(r.target)); self.sub:SetText((B:RevengeStatus(r.target,s.guid) or "").."  "..esc(s.guild or "").."   "..esc((LOCALIZED_CLASS_NAMES_MALE or {})[class(r.target) or ""] or class(r.target) or ""))
      local t=B:Get(r.target); self.body:SetText("|c"..c..T("%d pts"):format(r.points).." ("..tier..")|r   "..state(x.status).."   "..(r.repeatable and T("Repeatable") or T("One-time")).."\n"..T("Posted by %s"):format(who(x.owner)).."  -  "..esc(stamp(x.id))..(r.cached and "  |cffffbb55("..T("Cached")..")|r" or "").."\n"..esc(r.note).."\n"..(t and (T("%d active contributor(s), %d total points"):format(t.count,t.points)) or ""))
      claims=claimMap[x.key] or {}; self.claimHeader:SetText(T("Claims").."  ("..#claims..")")
      local mine=x.owner==B.me; local pending=false; for _,item in ipairs(claims) do if item.owner==B.me and item.status=="Pending" then pending=true end end
      self.action:SetShown(not not (ready and not mine and x.status=="Open" and not pending)); self.edit:SetShown(not not (ready and mine and x.status=="Open")); self.close:SetShown(not not (ready and mine and x.status=="Open"))
    elseif self.mode=="Revenge" then
      self.title:SetText(x and colored(x.name) or T("Revenge")); self.sub:SetText(x and state(x.status) or T("Personal revenge targets"))
      self.body:SetText(x and (T("Verified deaths: %d / Revenge kills: %d"):format(x.deaths,x.kills).."\n"..T("Last death")..": "..date("%d %b %Y %H:%M",x.at).."\n"..T("Last revenge")..": "..(x.last>0 and date("%d %b %Y %H:%M",x.last) or "--")) or T("No target selected. Select a revenge target for details."))
      self.action:SetShown(not not (x and ready))
    elseif self.mode=="Claims" and x then
      self.title:SetText(colored(x.record.target)); self.sub:SetText(T("Claim by %s"):format(who(x.owner))..(x.record.cached and "  |cffffbb55("..T("Cached")..")|r" or "")); self.body:SetText(state(x.status).."   "..gold(T("%d pts"):format(x.points)).."\n"..T("Posted by %s"):format(who(x.record.bowner)).."\n"..esc(stamp(x.id)).."  "..esc(x.record.zone).."\n"..esc(x.record.note)); claims={x}; self.claimHeader:SetText(T("Claim evidence"))
    else
      self.title:SetText(self.mode=="Leaderboard" and T("Bounty Hunters") or T("Bounty Board")); self.sub:SetText(T("Guild bounty hunters - approved claims only"))
      local leaders={}; for owner,r in pairs(B.leaders or {}) do leaders[#leaders+1]={owner=owner,points=r.points,kills=r.kills,cached=r.cached} end; table.sort(leaders,function(a,b) if a.points~=b.points then return a.points>b.points end return a.owner<b.owner end)
      local lines={}; for i=1,math.min(5,#leaders) do local r=leaders[i]; lines[#lines+1]=gold(i..".").." "..who(r.owner).."  "..gold(T("%d pts"):format(r.points)).."  ("..r.kills..")"..(r.cached and " |cffffbb55("..T("Cached")..")|r" or "") end
      self.body:SetText(#lines>0 and table.concat(lines,"\n") or T("No approved claims yet.\nPost a bounty or select an offer for details."))
    end
    table.sort(claims,function(a,b) if a.status~=b.status then if a.status=="Pending" then return true elseif b.status=="Pending" then return false end end; return a.key<b.key end)
    self.claimOffset=math.min(self.claimOffset,math.max(0,#claims-3)); self.prevClaim:SetShown(#claims>3); self.nextClaim:SetShown(#claims>3); self.claimCount:SetText(#claims>3 and T("%d-%d of %d"):format(self.claimOffset+1,math.min(self.claimOffset+3,#claims),#claims) or "")
    for i,r in ipairs(self.claimRows) do local c=claims[self.claimOffset+i]; r.item=c; r:SetShown(c~=nil); if c then
      local cr=c.record; r.text:SetText(who(c.owner)..(cr.cached and " |cffffbb55("..T("Cached")..")|r" or "").."  "..state(c.status).."  "..(cr.evidence=="kill" and "|cff40ff40"..T("Killing blow reported").."|r" or T("Manual")).."\n"..esc(stamp(c.id)).."  "..esc(cr.zone).."  "..esc(cr.note)); local can=ready and B.roster[c.owner] and c.status=="Pending" and B:CanDecide(cr.bowner) and c.owner~=B.me and c.owner~=cr.bowner; r.yes:SetShown(not not can); r.no:SetShown(not not can)
    end end
  end
  p:SetScript("OnShow",function() p:Refresh() end); p:SetScript("OnHide",function() if p.modal then p.modal:Hide() end end); p:Hide(); return p
end
