-- Midnight: canonical character-realm identities. No Forever surname migration.
local I={}
function I:PublicValue(v)
 if type(issecretvalue)=="function" and issecretvalue(v) then return nil end
 if type(issecrettable)=="function" and type(v)=="table" and issecrettable(v) then return nil end
 return v
end
function I:IsForeverNames() return false end
function I:LocalRealm()
 local fn=GetNormalizedRealmName or GetRealmName
 if type(fn)~="function" then return nil end
 local ok,r=pcall(fn); if not ok then return nil end
 r=self:PublicValue(r); if type(r)=="string" and r~="" then return (r:gsub("%s+","")) end
end
function I:NormalizePlayerName(name)
 name=self:PublicValue(name)
 if type(name)~="string" then return nil end
 name=name:match("^%s*(.-)%s*$")
 if name=="" or name:find("[%c|;:]") then return nil end
 local n,r=name:match("^([^%s%-]+)%-(.+)$")
 if n and r then r=r:gsub("%s+",""); if r~="" then return n.."-"..r end end
 if name:find("[%s%-]") then return nil end
 return name
end
function I:Qualify(name,realm)
 name=self:NormalizePlayerName(name); realm=self:PublicValue(realm)
 if not name then return nil end
 if name:find("-",1,true) then return name end
 if type(realm)~="string" or realm=="" then realm=self:LocalRealm() end
 if not realm then return nil end
 return self:NormalizePlayerName(name.."-"..realm)
end
function I:UnitPlayerName(unit)
 if type(unit)~="string" then return nil end
 local fn=UnitFullName or UnitName
 if type(fn)~="function" then return nil end
 local ok,n,r=pcall(fn,unit); if not ok then return nil end
 if type(issecretvalue)=="function" and (issecretvalue(n) or issecretvalue(r)) then return nil end
 return self:Qualify(n,r)
end
function I:PlayerKey(name)
 name=self:NormalizePlayerName(name); return name and name:lower()
end
function I:StatsKey(name) return self:PlayerKey(name) end
function I:SamePlayer(a,b) local x,y=self:PlayerKey(a),self:PlayerKey(b); return x~=nil and y~=nil and x==y end
function I:NameForUnitOr(unit,fallback) return self:UnitPlayerName(unit) or self:NormalizePlayerName(fallback) end
function I:MigrationIdentity(name) local n=self:NormalizePlayerName(name); return n and n:lower(),n end
_G.KillOnSight_Identity=I

-- Preserve legacy local keys and keep explicit non-local realms distinct.
function I:ClassicName(raw)
 if not raw then return end
 local n,r=raw:match("^([^%-]+)%-(.+)$")
 if not r then return raw end
 r=r:gsub("%s+","")
 if r:lower()==(self:LocalRealm() or ""):lower() then return n end
 return n.."-"..r
end
