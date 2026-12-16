local frames, logs, sounds={}, {},0
local proto={}
local function new() local o=setmetatable({shown=true},{__index=proto}); frames[#frames+1]=o; return o end
for _,k in ipairs({'SetSize','SetPoint','SetFrameStrata','SetClampedToScreen','SetMovable','SetAllPoints','SetColorTexture','SetHeight','EnableMouse','RegisterForDrag','StartMoving','StopMovingOrSizing','SetWidth','SetJustifyH','SetTextColor','SetTexture','SetTexCoord'}) do proto[k]=function()end end
function proto:CreateTexture() return new() end
function proto:CreateFontString() local f=new(); f.owner=self; return f end
function proto:SetText(s) self.text=s end
function proto:SetTextColor(r,g,b) self.color={r,g,b} end
function proto:Show() self.shown=true end
function proto:Hide() local old=self.shown; self.shown=false; if old and self.OnHide then self.OnHide(self) end end
function proto:SetScript(k,v) self[k]=v end
function proto:RegisterEvent(e) self.events=self.events or {}; self.events[e]=true end
function proto:SetPoint(a,b,c,x,y) self.point=a; self.x=x; self.y=y; if a=='TOPLEFT' and b==UIParent then self.left=x; self.top=1000+y end end
function proto:ClearAllPoints() self.point=nil end
function proto:GetLeft() return self.left end
function proto:GetTop() return self.top end
function proto:SetUserPlaced(v) self.userPlaced=v end
function proto:StartMoving() self.moving=true end
function proto:StopMovingOrSizing() self.moving=false end
function proto:GetStringWidth() return #(self.text or '')*7 end
function proto:SetAlpha(a) self.alpha=a end
function proto:SetWidth(w) self.width=w end
function proto:SetHeight(h) self.height=h end
CreateFrame=new; UIParent={GetLeft=function()return 0 end,GetTop=function()return 1000 end}; SlashCmdList={}; DEFAULT_CHAT_FRAME={AddMessage=function(_,s) logs[#logs+1]=s end}
local secret=setmetatable({},{__tostring=function()error('secret formatted')end}); issecretvalue=function(x)return rawequal(x,secret)end; canaccessvalue=function(x)return not issecretvalue(x)end; issecrettable=function()return false end
local bg=false; local combat=false; local units={player={name='Own-Player',enemy=false,class='MAGE'}}
IsInInstance=function() return bg,bg and 'pvp' or 'none' end; InCombatLockdown=function()return combat end
UnitExists=function(u)return units[u]~=nil end; UnitIsPlayer=function(u)return units[u]~=nil end; UnitIsEnemy=function(_,u)return units[u] and units[u].enemy or false end
UnitName=function(u)return units[u] and units[u].name end; UnitFullName=function(u)return units[u] and units[u].full or secret end; GetUnitName=UnitName; UnitClass=function(u)return secret,units[u] and units[u].class or secret end; GetServerTime=function()return 10000 end
RAID_CLASS_COLORS={MAGE={r=0,g=1,b=1},ROGUE={r=1,g=1,b=0}}; CLASS_ICON_TCOORDS={MAGE={0,1,0,1},ROGUE={0,1,0,1}}
KillOnSight_DB={realmDB={data={players={['enemy-rogue']={type='KoS',class='ROGUE'}},statsPlayers={}},profile={nearbyAutoHide=false}}}; KillOnSightDB={bountyRevenge={['own-player']={['other-enemy']={at=9999}}}}; KillOnSight_Bounty={scope='guild',index={['other-enemy']={points=30}}}; PlaySoundFile=function()sounds=sounds+1;return true end
local timers={}; local now=0; GetTime=function()return now end
C_Timer={After=function(delay,f)timers[#timers+1]={at=now+delay,fn=f}end}
local function advance(dt)
  local stop=now+dt
  while true do
    local idx,earliest
    for i,t in ipairs(timers) do if t.at<=stop and (not earliest or t.at<earliest) then idx,earliest=i,t.at end end
    if not idx then break end
    now=earliest; local t=table.remove(timers,idx);t.fn()
  end
  now=stop
end
local function tick()advance(.1)end
KillOnSight_Util={PublicClass=function(_,v) if not issecretvalue(v) then return v end end}
GetNormalizedRealmName=function()return 'Player' end
dofile(arg[1]..'/Modules/PlayerIdentity.lua')
dofile(arg[1]..'/Modules/Battleground.lua')
local ef=frames[#frames]; local function event(e,...)ef.OnEvent(ef,e,...);tick()end
local function row(name)for _,f in ipairs(frames)do if f.text==name then return f end end end
local function report()SlashCmdList.KOSBGTEST('report');return table.concat(logs,'\n')end
assert(ef.events.NAME_PLATE_UNIT_REMOVED)
event('PLAYER_LOGIN'); assert(not frames[1].shown)
bg=true;event('PLAYER_ENTERING_WORLD');assert(frames[1].shown)
local panel=frames[1]; local header=frames[3]; local p=KillOnSight_DB.realmDB.profile
assert(panel.point=='CENTER')
header.OnDragStart(); assert(panel.moving); panel.left=321;panel.top=765;header.OnDragStop()
assert(not panel.moving and panel.userPlaced==false)
assert(p.bgNearbyPosition.x==321 and p.bgNearbyPosition.y==-235)
assert(panel.point=='TOPLEFT' and panel.x==321 and panel.y==-235)
local saved=p.bgNearbyPosition

combat=true;units.nameplate1={name='Enemy-Rogue',enemy=true,class=secret};event('NAME_PLATE_UNIT_ADDED','nameplate1');assert(row('Enemy-Rogue'));assert(sounds==1)
event('NAME_PLATE_UNIT_ADDED','nameplate1');assert(sounds==1)
units.nameplate2={name='Other-Enemy',enemy=true,class='MAGE'};event('NAME_PLATE_UNIT_ADDED','nameplate2');assert(row('Other-Enemy'));assert(sounds==2)
units.nameplate3={name='Friendly-Person',enemy=false,class='MAGE'};event('NAME_PLATE_UNIT_ADDED','nameplate3');assert(not row('Friendly-Person'))
units.nameplate4={name=secret,enemy=true,class=secret};event('NAME_PLATE_UNIT_ADDED','nameplate4');assert(sounds==2)
event('NAME_PLATE_UNIT_REMOVED','nameplate1');assert(row('Other-Enemy'));assert(report():find('removals 1'));assert(report():find('caught errors 0'))
units.nameplate2={name=secret,enemy=true};event('NAME_PLATE_UNIT_ADDED','nameplate2');assert(report():find('caught errors 0'))
SlashCmdList.KOSBGTEST('off');assert(not frames[1].shown)
SlashCmdList.KOSBGTEST('on');tick();assert(frames[1].shown)
assert(panel.point=='TOPLEFT' and panel.x==321 and panel.y==-235 and p.bgNearbyPosition==saved)
bg=false;event('PLAYER_ENTERING_WORLD');assert(not frames[1].shown)
panel.x=99; panel.y=99; bg=true; event('PLAYER_ENTERING_WORLD'); assert(panel.x==321 and panel.y==-235)
-- Combat drag remains blocked.
header.OnDragStart(); assert(not panel.moving); header.OnDragStop(); assert(p.bgNearbyPosition==saved)
combat=false;header.OnDragStart(); panel.left=450;panel.top=650; bg=false;event('PLAYER_ENTERING_WORLD');assert(not panel.moving and p.bgNearbyPosition.x==450 and p.bgNearbyPosition.y==-350)
-- A fresh module load (simulated reload) must restore the same profile position.
local oldCount=#frames; dofile(arg[1]..'/Modules/Battleground.lua'); local fresh=frames[oldCount+1]; ef=frames[#frames]; bg=true;event('PLAYER_LOGIN');assert(fresh.point=='TOPLEFT' and fresh.x==450 and fresh.y==-350)
-- Independent profile without position uses default and doesn't overwrite original.
bg=false; event('PLAYER_ENTERING_WORLD'); KillOnSight_DB.activeProfile={}; bg=true;event('PLAYER_ENTERING_WORLD');assert(fresh.point=='CENTER' and p.bgNearbyPosition.x==450)
print('PASS: drag save, stable top-left, BG reentry, combat drag block, hide mid-drag, fresh load, independent profile')
print('Mock BG lifecycle, secret rejection, KoS/bounty/revenge matching, dedup, removal, enable/disable, and combat UI tests passed.')

-- Actual active profile, with an empty BG and auto-hide enabled.
local p2=KillOnSight_DB.activeProfile
local bgmod=KillOnSight_BattlegroundTest
p2.nearbyAutoHide=true; bgmod:RefreshVisibility(); assert(not fresh.shown)
units.nameplate5={name='Enemy-Rogue',enemy=true,class='ROGUE'}
event('NAME_PLATE_UNIT_ADDED','nameplate5'); assert(fresh.shown)
units.nameplate6={name='Other-Enemy',enemy=true,class='MAGE'}
event('NAME_PLATE_UNIT_ADDED','nameplate6'); assert(fresh.shown)
event('NAME_PLATE_UNIT_REMOVED','nameplate5'); assert(fresh.shown)
event('NAME_PLATE_UNIT_REMOVED','nameplate6'); assert(fresh.shown); advance(30.2); assert(not fresh.shown)
p2.nearbyAutoHide=false; bgmod:RefreshVisibility(); assert(fresh.shown)
p2.showNearbyFrame=false; bgmod:RefreshVisibility(); assert(not fresh.shown)
p2.showNearbyFrame=true; bgmod:RefreshVisibility(); assert(fresh.shown)
p2.nearbyAutoHide=true; bgmod:RefreshVisibility(); assert(not fresh.shown)
units.nameplate7={name='Enemy-Rogue',enemy=true,class='ROGUE'}
event('NAME_PLATE_UNIT_ADDED','nameplate7'); assert(fresh.shown)
p2.showNearbyFrame=false; bgmod:RefreshVisibility(); assert(not fresh.shown)
p2.showNearbyFrame=true; bgmod:RefreshVisibility(); assert(fresh.shown)
bg=false;event('PLAYER_ENTERING_WORLD');assert(not fresh.shown)
p2.nearbyAutoHide=false;bgmod:RefreshVisibility();assert(not fresh.shown)
p2.nearbyAutoHide=true;bg=true;event('PLAYER_ENTERING_WORLD');assert(not fresh.shown)
print('PASS: hide empty, show first enemy, hide last removal, live toggles, master visibility, BG reentry')

-- Hold, duplicate-token, recycled-token, refresh and expiration regressions.
local function visibleRow(name)
  for _,f in ipairs(frames) do if f.text==name and f.owner and f.owner.shown then return f.owner end end
end
-- Only the current module is active; old rows may still have text but are not visible.
local function freshRow(name)
  for i=oldCount+1,#frames do local f=frames[i]; if f.text==name and f.owner and f.owner.shown then return f.owner end end
end
assert(not fresh.shown)
combat=true
units.nameplate10={name='Enemy-Rogue',enemy=true,class=secret}
event('NAME_PLATE_UNIT_ADDED','nameplate10');assert(freshRow('Enemy-Rogue').alpha==1)
local before=sounds
units.nameplate11=units.nameplate10
event('NAME_PLATE_UNIT_ADDED','nameplate11');event('NAME_PLATE_UNIT_REMOVED','nameplate10');assert(freshRow('Enemy-Rogue').alpha==1)
event('NAME_PLATE_UNIT_REMOVED','nameplate11');assert(freshRow('Enemy-Rogue').alpha==.5)
advance(20);assert(fresh.shown and freshRow('Enemy-Rogue').alpha==.5)
event('NAME_PLATE_UNIT_ADDED','nameplate10');assert(freshRow('Enemy-Rogue').alpha==1 and sounds==before)
advance(12);assert(freshRow('Enemy-Rogue').alpha==1)
-- Recycle a token: preserve former name only as an inactive row.
units.nameplate10={name='Other-Enemy',enemy=true,class='MAGE'}
event('NAME_PLATE_UNIT_ADDED','nameplate10');assert(freshRow('Enemy-Rogue').alpha==.5 and freshRow('Other-Enemy').alpha==1)
advance(15);event('NAME_PLATE_UNIT_REMOVED','nameplate10');assert(freshRow('Other-Enemy').alpha==.5)
advance(15.2);assert(not freshRow('Enemy-Rogue') and freshRow('Other-Enemy').alpha==.5)
advance(15.2);assert(not fresh.shown)
-- A stale expiry callback cannot clear the next match's rows.
event('NAME_PLATE_UNIT_ADDED','nameplate11');event('NAME_PLATE_UNIT_REMOVED','nameplate11')
bg=false;event('PLAYER_ENTERING_WORLD');assert(not fresh.shown)
bg=true;event('PLAYER_ENTERING_WORLD');event('NAME_PLATE_UNIT_ADDED','nameplate11');advance(31);assert(freshRow('Enemy-Rogue').alpha==1)
event('NAME_PLATE_UNIT_REMOVED','nameplate11');SlashCmdList.KOSBGTEST('off');assert(not fresh.shown)
SlashCmdList.KOSBGTEST('on');tick();event('NAME_PLATE_UNIT_ADDED','nameplate11');advance(31);assert(freshRow('Enemy-Rogue').alpha==1)
assert(report():find('caught errors 0'))
print('PASS: inactive hold, reappearance, duplicate nameplates, token recycling, staggered expiry, auto-hide, session isolation, no repeated alert, combat mock')

-- Scoreboard cache and late join, including live update in combat.
local scores={}; local requests=0
GetNumBattlefieldScores=function()return #scores end
C_PvP={GetScoreInfo=function(i)return scores[i] end}
RequestBattlefieldScoreData=function()requests=requests+1 end
local function freshName(name)
 for i=oldCount+1,#frames do local f=frames[i]; if f.text==name and f.owner and f.owner.shown then return f end end
end
bg=false; event('PLAYER_ENTERING_WORLD'); combat=false
scores={{name='Initial-Player',classToken='MAGE'}}
bg=true; event('PLAYER_ENTERING_WORLD'); assert(requests==1)
combat=true; units.nameplate12={name='Initial-Player',enemy=true,class=secret}
event('NAME_PLATE_UNIT_ADDED','nameplate12'); assert(freshName('Initial-Player').color[1]==0)
units.nameplate13={name='Late-Player',enemy=true,class=secret};event('NAME_PLATE_UNIT_ADDED','nameplate13');assert(freshName('Late-Player').color[1]==1 and freshName('Late-Player').color[3]==1)
scores[2]={name='Late-Player',classToken='ROGUE'}; scores[3]={name=secret,classToken='MAGE'};scores[4]={name='Secret-Class',classToken=secret}
event('UPDATE_BATTLEFIELD_SCORE');advance(5.1);assert(freshName('Late-Player').color[3]==0);assert(requests==1)
-- Legacy fallback and ambiguity rejection.
C_PvP.GetScoreInfo=nil
GetBattlefieldScore=function(i) local v=scores[i];return v.name,nil,nil,nil,nil,nil,nil,nil,v.classToken end
scores[5]={name='Legacy-Player',classToken='MAGE'}; units.nameplate14={name='Legacy-Player',enemy=true,class=secret};event('NAME_PLATE_UNIT_ADDED','nameplate14');event('UPDATE_BATTLEFIELD_SCORE');advance(5.1);assert(freshName('Legacy-Player').color[1]==0)
scores[6]={name='Late-Player',classToken='MAGE'};event('UPDATE_BATTLEFIELD_SCORE');advance(5.1);assert(freshName('Late-Player').color[3]==1)
assert(report():find('caught errors 0'))
bg=false;event('PLAYER_ENTERING_WORLD');scores={};bg=true;event('PLAYER_ENTERING_WORLD');event('NAME_PLATE_UNIT_ADDED','nameplate12');assert(freshName('Initial-Player').color[1]==1)
print('PASS: initial scoreboard, late join in combat, visible row recolour, secret row rejection, legacy fallback, conflicting classes, cache cleared across matches')
-- 4.1.6 settings, live list edits and row update regressions.
local bgmod=KillOnSight_BattlegroundTest
local prof=KillOnSight_DB.activeProfile
prof.nearbyShowLastNames=false; bgmod:RefreshVisibility(); assert(freshName('Initial'))
prof.nearbyShowLastNames=true; bgmod:RefreshVisibility(); assert(freshName('Initial-Player'))
prof.nearbyFrameLocked=true; local h=frames[oldCount+3]; h.OnDragStart(); assert(not fresh.moving)
prof.nearbyFrameLocked=false
KillOnSight_DB.realmDB.data.players['initial-player']={type='KoS',class='MAGE'}
bgmod:RefreshTracked('initial-player'); tick(); assert(freshName('Initial-Player').color[1]==0)
local function tagFor(name)
 local f=freshName(name); if not f then return end
 for _,other in ipairs(frames) do if other~=f and other.owner==f.owner then return other.text end end
end
assert(tagFor('Initial-Player')=='KoS')
KillOnSight_DB.realmDB.data.players['initial-player']=nil; bgmod:RefreshTracked('initial-player'); tick(); assert(tagFor('Initial-Player')=='')
prof.nearbyMaxVisibleRows=1; units.nameplate15={name='Second-Player',enemy=true,class='ROGUE'}; event('NAME_PLATE_UNIT_ADDED','nameplate15'); assert(not freshName('Second-Player'))
prof.nearbyMaxVisibleRows=20; bgmod:RefreshVisibility(); assert(freshName('Second-Player'))
prof.nearbyFrame={bgAlpha=.35}; bgmod:RefreshVisibility()
-- Previously identified class updated by mouseover, not requiring another plate event.
units.mouseover={name='Initial-Player',enemy=true,class='ROGUE'};event('UPDATE_MOUSEOVER_UNIT');assert(freshName('Initial-Player').color[3]==0)
-- One burst of 100 mouseover events is sampled at most once at a given timestamp.
local function sampleCount()local n; for v in report():gmatch('samples (%d+)') do n=tonumber(v) end; return n end
advance(.2); local start=sampleCount(); for i=1,100 do ef.OnEvent(ef,'UPDATE_MOUSEOVER_UNIT') end; assert(sampleCount()-start==1)
assert(report():find('caught errors 0'))
print('PASS: surname preference, lock, live KoS changes, row cap, mouseover class update, mouseover burst throttled 100:1')

prof.nearbyMaxVisibleRows=20
units.nameplate16={name='Cross',full='Cross',enemy=true,class='MAGE'}
local oldFull,oldName=UnitFullName,UnitName
UnitFullName=function(u) if u=='nameplate16' then return 'Cross','Remote Realm' elseif u=='nameplate17' then return 'Uncertain',secret end return oldFull(u) end
UnitName=function(u) if u=='nameplate16' then return 'Cross','Remote Realm' elseif u=='nameplate17' then return 'Uncertain',secret end return oldName(u) end
GetUnitName=function(u) if u=='nameplate16' then return 'Cross-RemoteRealm' elseif u=='nameplate17' then return 'Uncertain' end return oldName(u) end
event('NAME_PLATE_UNIT_ADDED','nameplate16'); assert(freshName('Cross-RemoteRealm'))
units.nameplate17={name='Uncertain',enemy=true,class='MAGE'}; event('NAME_PLATE_UNIT_ADDED','nameplate17'); assert(not freshName('Uncertain-Player'))
print('PASS: cross-realm identity, secret realm rejected')
