local T = _G.KillOnSight_BountyText or function(s) return s end
local B=_G.KillOnSight_Bounty
-- Independent test fixture: no live SavedVariables, guild messages or roster mutation.
function B:SelfTest(quiet)
  local a,b="alpha tester","bravo tester"
  local function fixture(me)
    return setmetatable({scope="TEST",me=me,rosterReady=true,roster={[a]={name="Alpha Tester"},[b]={name="Bravo Tester"}},store={records={},serials={}},index={},revision=0,refreshPending=true,queue={},queued={},peerHello={},rx={},relayParts={},relaySeen={},registered=true,Now=function() return 1000 end,Blocked=function() return false end,ProgressInstanceBlocked=function() return false end,Enqueue=function(self,wire) self.queue[#self.queue+1]=wire end},{__index=B})
  end
  local x,y=fixture(a),fixture(b)
  local count=0
  local function check(v,msg) assert(v,msg); count=count+1 end
  local function transfer(from,to)
    for _,wire in ipairs(from.queue) do to:Receive(B.prefix,wire,"GUILD",from.me) end; from.queue={}
  end
  local ok,err=pcall(function()
    check(x:Place("Enemy Tester","Shared note",500,false),"place")
    local offer=x:Get("Enemy Tester").offers[1]; local bid=offer.id
    check(not x:Place("Enemy Tester","duplicate",1,true),"duplicate owner")
    check(not x:Place("Enemy","missing surname",1,true),"partial name")
    transfer(x,y); check(y:Get("Enemy Tester").points==500,"guild receive")
    check(not y:Withdraw(a,bid),"ownership")
    check(y:Place("Enemy Tester","Other note",0,true),"second contributor")
    transfer(y,x); check(x:Get("Enemy Tester").count==2,"merge contributors")
    check(y:Claim(a,bid,"kill"),"kill claim")
    check(not y:Claim(a,bid,"manual"),"duplicate claim")
    transfer(y,x); local cid
    for id,r in pairs(x.store.records[b]) do if r.kind=="C" then cid=id end end
    check(cid~=nil,"claim sync")
    check(x:Decide(b,cid,true),"approve")
    check(not x:Decide(b,cid,true),"double approval")
    transfer(x,y); check(y.leaders[b].points==500,"leaderboard")
    check(y:Get("Enemy Tester").count==1,"one-time closed")
    check(not y:Claim(a,bid,"manual"),"closed claim")
    local second=y:Get("Enemy Tester").offers[1]; local old=y:Encode(second.record)
    check(y:Withdraw(b,second.id),"withdraw own")
    transfer(y,x); check(not x:Get("Enemy Tester"),"remove active target")
    x:Receive(B.prefix,old,"GUILD",b); check(not x:Get("Enemy Tester"),"stale replay")
    x:Receive(B.prefix,"B|1000.99|1|Enemy Tester|9|1|1|fake","GUILD","Unknown Tester"); check(not x:Get("Enemy Tester"),"reject outsider")
    x:Receive(B.prefix,"B|1000.99|1|Enemy Tester|9|1|1|fake","PARTY",b); check(not x:Get("Enemy Tester"),"reject channel")
    check(not x:Decode("B|1.2|1|Enemy Tester|-1|1|1|bad"),"reject negative")
    check(not x:Decode("B|1.2|1|Enemy Tester|1|1|1|bad|extra"),"reject malformed")
    x.roster[b]=nil; x:Changed(); check(x.leaders[b].points==500,"departed member retains approved reward")
    -- Independent three-member officer, edit and history scenario.
    local officer="charlie tester"
    x,y=fixture(a),fixture(b)
    local z=fixture(officer)
    for _,f in ipairs({x,y,z}) do f.roster[officer]={name="Charlie Tester",rank=1} end
    check(x:Place("Enemy Tester","Original",100,true),"repeatable offer")
    local original=x:Get("Enemy Tester").offers[1].id
    local wire=x.queue[1]; transfer(x,y); z:Receive(B.prefix,wire,"GUILD",a)
    check(y:Claim(a,original,"manual","Test note"),"claim with note")
    wire=y.queue[1]; transfer(y,x); z:Receive(B.prefix,wire,"GUILD",b)
    local claim; for id,r in pairs(z.store.records[b]) do if r.kind=="C" then claim=id; check(r.note=="Test note","claim note preserved") end end
    check(not y:Decide(b,claim,true),"no self approval")
    check(z:Decide(b,claim,true),"officer approves")
    wire=z.queue[1]; transfer(z,x); y:Receive(B.prefix,wire,"GUILD",officer)
    check(x.leaders[b].points==100 and y.leaders[b].points==100,"officer decision converges")
    local ok,why,new=x:Replace(a,original,"Updated",250,false)
    check(ok and new~=original,"edit creates new revision of offer")
    check(not x:Record(a,original).active and x:Get("Enemy Tester").points==250,"old closed new open")
    check(x.leaders[b].points==100,"historic award preserved")
    transfer(x,y); check(y:Get("Enemy Tester").points==250 and y.leaders[b].points==100,"edit sync and history")
    check(not y:Replace(a,new,"unauthorized",1,true),"edit ownership")
    check(not x:Replace(a,new,"bad|note",2,true),"invalid edit rejected")
    check(x:Get("Enemy Tester").points==250,"failed edit unchanged")
    check(not x:Decode("C|1.2|1|alpha tester|1.1|1|manual|Enemy Tester|"..string.rep("x",61).."|"),"oversize note rejected")
    -- Three clients: Alpha posts; Bravo caches; Charlie joins after Alpha logs out.
    x,y=fixture(a),fixture(b); z=fixture(officer)
    for _,f in ipairs({x,y,z}) do
      f.roster[officer]={name="Charlie Tester",rank=1,online=true,guid="Player-C"}
      f.roster[a].online=true; f.roster[a].guid="Player-A"; f.roster[b].online=true; f.roster[b].guid="Player-B"
    end
    check(x:Place("Enemy Tester",string.rep("n",100),500,true),"offline source offer")
    local bid=x:Get("Enemy Tester").offers[1].id
    transfer(x,y)
    y.roster[a].online=false; z.roster[a].online=false
    local function relay(from,to,owner,r)
      local frames=from:RelayFrames(owner,r)
      for i=#frames,1,-1 do to:Receive(B.prefix,frames[i],"GUILD",from.me) end
      return frames
    end
    local r=y:Record(a,bid); local frames=relay(y,z,a,r)
    check(z:Get("Enemy Tester").points==500 and z:Record(a,bid).cached,"offline recovery")
    check(z:Record(a,bid).note==string.rep("n",100),"complete note recovered")
    check(#frames>=1 and #frames[1]<=250,"bounded relay frames")
    local rev=z.revision; relay(y,z,a,r); check(z.revision==rev,"duplicate relay no refresh")
    local forged={}; for k,v in pairs(r) do forged[k]=v end; forged.points=999
    relay(y,z,a,forged); check(z:Get("Enemy Tester").points==500,"conflicting relay rejected")
    check(x:Withdraw(a,bid),"author withdrawal")
    transfer(x,y); relay(y,z,a,y:Record(a,bid)); check(not z:Get("Enemy Tester"),"offline tombstone applied")
    relay(y,z,a,r); check(not z:Get("Enemy Tester"),"relay cannot resurrect withdrawn offer")
    local direct=x:Encode(x:Record(a,bid)); z.roster[a].online=true
    z:Receive(B.prefix,direct,"GUILD",a); check(not z:Record(a,bid).cached,"direct confirms cached record")
    z.roster[a].online=false; relay(y,z,a,r); check(not z:Get("Enemy Tester"),"direct tombstone survives stale relay")
    local fresh=fixture(officer); fresh.roster[officer]={name="Charlie Tester",rank=1}; fresh.roster[a].online=false; fresh.roster[a].guid="Wrong-GUID"
    relay(y,fresh,a,r); check(not fresh:Record(a,bid),"wrong guild identity rejected")
    fresh.roster[a].guid="Player-A"; fresh.roster[a].online=true; relay(y,fresh,a,r); check(not fresh:Record(a,bid),"online author must send direct")
    fresh.roster[a].online=false; fresh.store.departed={[a]=1000}; relay(y,fresh,a,r); check(fresh:Record(a,bid) and fresh:Record(a,bid).rev==r.rev,"legacy departure cutoff cannot block recovery")
    fresh.store.departed=nil; fresh.store.records[a]=nil; fresh:Changed(); fresh.roster[a]=nil; relay(y,fresh,a,r); check(not fresh:Record(a,bid),"departed author rejected")
    local own=fixture(a); own.roster[a].online=false; own.roster[a].guid="Player-A"; relay(y,own,a,r); check(not own:Record(a,bid),"cannot relay into own namespace")
    -- Recovered, unverified terms can be corrected by the actual author.
    fresh.roster[a]={name="Alpha Tester",online=false,guid="Player-A"}
    relay(y,fresh,a,forged); check(fresh:Get("Enemy Tester").points==999,"cached provenance scenario")
    fresh.roster[a].online=true; fresh:Receive(B.prefix,x:Encode(r),"GUILD",a)
    check(fresh:Get("Enemy Tester").points==500 and not fresh:Record(a,bid).cached,"direct author corrects same revision")
    -- Long claim frame is fragmented and reconstructed without mixing senders.
    local long={kind="C",id="1001.9",rev=1,bowner=a,bid=bid,brev=1,evidence="manual",target=string.rep("E",30).." "..string.rep("T",30),note=string.rep("n",60),zone=string.rep("z",60)}
    z.roster[b].online=false; x.roster[b].online=false
    local lf=x:RelayFrames(b,long); check(#lf>1,"long claim fragmentation")
    z:Receive(B.prefix,lf[2],"GUILD",a); check(not z:Record(b,long.id),"incomplete relay not committed")
    z:Receive(B.prefix,lf[1],"GUILD",a); check(z:Record(b,long.id).zone==long.zone,"out of order fragments reassembled")
    -- Claims and decisions are recovered with their historical points.
    x,y=fixture(a),fixture(b); z=fixture(officer)
    for _,f in ipairs({x,y,z}) do f.roster[officer]={name="Charlie Tester",rank=1,online=true}; f.roster[a].online=true; f.roster[b].online=true end
    check(x:Place("Enemy Tester","Reward",250,false),"historic offer")
    bid=x:Get("Enemy Tester").offers[1].id; transfer(x,y)
    check(y:Claim(a,bid,"kill"),"historic claim"); transfer(y,x)
    local claimid; for id,rec in pairs(x.store.records[b]) do if rec.kind=="C" then claimid=id end end
    check(x:Decide(b,claimid,true),"historic approval"); transfer(x,y)
    z.roster[a].online=false; z.roster[b].online=false
    -- Simulate Bravo's stored claim and Alpha's cached records supplied by a third client.
    for id,rec in pairs(y.store.records[a]) do relay(y,z,a,rec) end
    for id,rec in pairs(x.store.records[b]) do relay(x,z,b,rec) end
    check(z.leaders[b].points==250 and z.leaders[b].cached==1 and not z:Get("Enemy Tester"),"offline claim and award recovery")
    -- Escalation is per character, based on verified deaths, and opt-in.
    x,y=fixture(a),fixture(b)
    local deathDB={}; local clock=2000
    x.RevengeStore=function() return deathDB end
    x.Now=function() return clock end
    x.CurrentGuild=function() return true end
    x.Print=function() end
    local function death() clock=clock+1; x:RememberDeath("Enemy Tester","Player-Enemy") end
    death(); check(x:VerifiedDeaths("Enemy Tester")==1 and not x:Get("Enemy Tester"),"default no automatic posting")
    check(x:SuggestedTier("Enemy Tester")==1,"one death tier")
    x:CheckRevenge("Enemy Tester","Player-Enemy"); check(x:VerifiedDeaths("Enemy Tester")==1 and deathDB["enemy tester"].avenged,"revenge retains death count")
    local prefs=x:ProgressPrefs(true); prefs.autoPost=true
    death(); check(x:Get("Enemy Tester").points==50,"two deaths automatic offer")
    local first=x:Get("Enemy Tester").offers[1].id
    death(); check(x:Get("Enemy Tester").points==100 and not x:Record(a,first).active,"three deaths replaces automatic offer")
    death(); check(x:Get("Enemy Tester").points==100,"no change between thresholds")
    death(); check(x:Get("Enemy Tester").points==250,"five deaths tier")
    for _=6,10 do death() end
    check(x:Get("Enemy Tester").points==500 and x:SuggestedTier("Enemy Tester")==5,"ten deaths highest tier")
    check(not x:Get("Enemy Tester").offers[1].record.repeatable,"automatic offers one-time")
    check(not x:ParseThresholds("1,2,2,5,10") and not x:ParseThresholds("1,2,3,5,1001") and not x:ParseThresholds("1,2,3,5,10,"),"threshold validation")
    prefs.thresholds=x:ParseThresholds("2, 4, 6, 8, 12"); check(prefs.thresholds and x:TierForDeaths(8)==4 and x:TierForDeaths(12)==5,"custom thresholds")
    check(x:Place("Manual Tester","Manual",25,true),"manual fixture")
    x:AutoEscalate("Manual Tester",20); check(x:Get("Manual Tester").points==25,"manual offer not overwritten")
    x:AutoEscalate("Pending Tester",2); local pending=x:Get("Pending Tester").offers[1].id
    transfer(x,y); check(y:Claim(a,pending,"manual"),"pending claim fixture"); transfer(y,x)
    x:AutoEscalate("Pending Tester",12); check(x:Get("Pending Tester").points==25 and x:Record(a,pending).active,"pending claim protected")
    x:AutoEscalate("Too Early",1); check(not x:Get("Too Early"),"custom minimum respected")
    x:AutoEscalate("Bravo Tester",12); check(not x:Get("Bravo Tester"),"guildmate excluded")
    x.CurrentGuild=function() return false end; x:AutoEscalate("Wrong Guild",12); check(not x:Get("Wrong Guild"),"guild identity guard")
    clock=clock+30*86400+1; check(x:VerifiedDeaths("Enemy Tester")==0,"death count expires")
    -- Revenge does not change escalation or claim ownership; exact GUID and one-shot outcomes.
    x=fixture(a); local rd={}; local tick=3000; local notices=0
    x.RevengeStore=function() return rd end; x.Now=function() return tick end
    x.NotifyRevenge=function() notices=notices+1 end
    x:RememberDeath("Enemy Tester","Player-Enemy")
    check(x:PendingRevenge("Enemy Tester","Player-Enemy"),"pending indicator")
    check(not x:PendingRevenge("Enemy Tester","Player-Other"),"pending indicator GUID guard")
    check(x:RevengeStatus("Enemy Tester"):find(T("Revenge pending"),1,true),"outstanding revenge")
    check(not x:CheckRevenge("Enemy Tester","Player-Other"),"wrong GUID cannot avenge")
    check(x:CheckRevenge("Enemy Tester","Player-Enemy") and notices==1,"confirmed revenge")
    check(not x:CheckRevenge("Enemy Tester","Player-Enemy") and notices==1,"no duplicate revenge")
    check(x:RevengeStatus("Enemy Tester"):find(T("Revenge achieved"),1,true),"revenge status achieved")
    tick=tick+1; x:RememberDeath("Enemy Tester","Player-Enemy")
    check(x:CheckRevenge("Enemy Tester","Player-Enemy") and notices==2 and rd["enemy tester"].revengeCount==2,"new death reopens revenge")
    local rp=x:RevengePrefs(true); rp.enabled=false
    x:RememberDeath("Enemy Tester","Player-Enemy")
    check(not x:CheckRevenge("Enemy Tester","Player-Enemy") and x:VerifiedDeaths("Enemy Tester")==3,"tracking disabled preserves escalation")
    rp.enabled=true; x:RememberDeath("Enemy Tester","Player-Enemy"); tick=tick+30*86400+1
    check(not x:CheckRevenge("Enemy Tester","Player-Enemy") and not x:RevengeStatus("Enemy Tester"),"expired revenge")
    x.RevengeCharacter=function() return a end; x.RevengeChannelAvailable=function() return true end
    rp.say=true; rp.party=true; rp.guild=false
    x:QueueRevenge("Enemy Tester",rp); check(#x.revengeQueue==2,"enabled channels queued")
    local msg,ch=x:NextRevengeMessage(); check(msg and ch=="SAY","say dispatch")
    msg,ch=x:NextRevengeMessage(); check(msg and ch=="PARTY" and not x:NextRevengeMessage(),"party dispatch once")
    x:QueueRevenge("Enemy Tester",rp); rp.say=false; rp.party=false; check(not x:NextRevengeMessage(),"disabled channels discarded")
    rp.say=true; x:QueueRevenge("Enemy Tester",rp); tick=tick+121; check(not x:NextRevengeMessage(),"expired chat discarded")
    x:QueueRevenge("Enemy Tester",rp); x:ClearRevengeQueue(); check(not x:NextRevengeMessage(),"world change clears chat")
    check(x:Place("Enemy Tester","Own bounty",25,true),"self bounty fixture")
    check(not x:Claim(a,x:Get("Enemy Tester").offers[1].id,"manual"),"self claim remains prohibited")
    -- Only fresh direct approvals of this character's claims can trigger completion notices.
    x,y=fixture(a),fixture(b); local notices={}; y.sessionStarted=1000
    y.CurrentGuild=function() return true end
    y.NotifyCompletion=function(self,target,points,owner,id) notices[#notices+1]={target=target,points=points,owner=owner,id=id} end
    check(x:Place("Enemy Tester","Reward",100,true),"notice offer"); bid=x:Get("Enemy Tester").offers[1].id; transfer(x,y)
    check(y:Claim(a,bid,"kill"),"notice claim"); transfer(y,x)
    local cid; for id,c in pairs(x.store.records[b]) do if c.kind=="C" then cid=id end end
    check(x:Decide(b,cid,true),"notice approval"); local approval=x.queue[1]; transfer(x,y)
    check(#notices==1 and notices[1].points==100 and notices[1].target=="Enemy Tester","fresh completion notice")
    y:Receive(B.prefix,approval,"GUILD",a); check(#notices==1,"no duplicate completion notice")
    local np=y:ProgressPrefs(true); np.guildAnnouncements=true
    y.completionQueue={{owner=a,id=notices[1].id,scope=y.scope,me=y.me,at=1000}}
    local msg=y:NextCompletionMessage(); check(msg and msg:find(T("Bounty completed! %s defeated by %s - %d bounty points earned."):format("Enemy Tester",y.roster[y.me].name or y.me,100),1,true) and not y:NextCompletionMessage(),"guild message consumed once")
    y.completionQueue={{owner=a,id=notices[1].id,scope="OTHER",me=y.me,at=1000}}
    check(not y:NextCompletionMessage(),"wrong guild announcement discarded")
    np.guildAnnouncements=false; y.completionQueue={{owner=a,id=notices[1].id,scope=y.scope,me=y.me,at=1000}}
    check(not y:NextCompletionMessage(),"disabled announcement discarded")
    check(y:Claim(a,bid,"kill"),"second repeatable claim"); transfer(y,x)
    for id,c in pairs(x.store.records[b]) do if c.kind=="C" and not x.decisions[b.."|"..id] then cid=id end end
    check(x:Decide(b,cid,false),"reject second claim"); transfer(x,y); check(#notices==1,"rejected claim no notice")
    check(y:Claim(a,bid,"kill"),"historical claim"); transfer(y,x)
    for id,c in pairs(x.store.records[b]) do if c.kind=="C" and not x.decisions[b.."|"..id] then cid=id end end
    check(x:Decide(b,cid,true),"historical approval"); y.sessionStarted=1001; transfer(x,y); check(#notices==1,"old approval no notice")
    check(y:Claim(a,bid,"kill"),"cached claim test"); transfer(y,x)
    for id,c in pairs(x.store.records[b]) do if c.kind=="C" and not x.decisions[b.."|"..id] then cid=id end end
    check(x:Decide(b,cid,true),"cached decision fixture"); y.sessionStarted=1000; y.roster[a].online=false
    local cached=x:Decode(x.queue[1]); check(y:Accept(a,cached,true),"cached decision accepted"); check(#notices==1,"cached decision no notice")
    y.roster[a].online=true; transfer(x,y); check(#notices==1,"cached reconciliation no announcement")
    -- Incremental caches must agree with a full rebuild, including missing dependencies.
    x=fixture(a); x:Changed()
    local rebuilds=0; x.BuildDecisions=function(self) rebuilds=rebuilds+1; return B.BuildDecisions(self) end
    for i=1,100 do
      assert(x:Accept(a,{kind="B",id="1000."..i,rev=1,target="Enemy Target"..i,points=i,active=true,repeatable=false,note=""}))
    end
    check(rebuilds==0 and x:RecordCounts().total==100 and x:Get("Enemy Target100").points==100,"bulk offers incremental")
    check(x:Accept(b,{kind="C",id="1001.1",rev=1,bowner=a,bid="1000.1",brev=1,target="Enemy Target1",evidence="manual"}) and rebuilds==0,"pending claim skips rebuild")
    check(x:Accept(a,{kind="D",id="1002.1",rev=1,cowner=b,cid="1001.1",bid="1000.1",brev=1,points=1,approved=true}),"decision rebuild")
    check(rebuilds==1 and not x:Get("Enemy Target1") and x.leaders[b].points==1,"completion invalidates target")
    check(x:Accept(a,{kind="D",id="1002.2",rev=1,cowner=b,cid="1001.2",bid="1000.2",brev=1,points=2,approved=true}),"out of order decision")
    check(x:Get("Enemy Target2")~=nil,"missing claim not approved")
    check(x:Accept(b,{kind="C",id="1001.2",rev=1,bowner=a,bid="1000.2",brev=1,target="Enemy Target2",evidence="kill"}),"late claim accepted")
    check(not x:Get("Enemy Target2") and x.leaders[b].points==3,"late dependency rebuilds")
    check(x:Accept(a,{kind="B",id="1000.3",rev=2,target="Enemy Target3",points=3,active=false,repeatable=false,note=""}),"incremental withdrawal")
    check(not x:Get("Enemy Target3") and x:RecordCounts().total==104,"withdrawal preserves count")
    local snapshot=x.index; x:Changed()
    local same=true; for k,v in pairs(snapshot) do local t=x.index[k]; if not t or t.count~=v.count or t.points~=v.points then same=false end end
    for k in pairs(x.index) do if not snapshot[k] then same=false end end
    check(same and x.leaders[b].points==3 and x:RecordCounts().total==104,"incremental equals full rebuild")
    x.store.records[b]=nil; x.roster[b]=nil; x:Changed()
    check(x:RecordCounts().total==102 and x:Get("Enemy Target1") and not x.leaders[b],"roster invalidates counters and decisions")
    x=fixture(a); x:Changed(); x.roster[b].online=false
    check(x:Accept(b,{kind="B",id="1000.1",rev=1,target="Enemy Old",points=10,active=true,repeatable=false,note=""},true),"cached target fixture")
    x.roster[b].online=true
    check(x:Accept(b,{kind="B",id="1000.1",rev=1,target="Enemy New",points=20,active=true,repeatable=false,note=""}),"author corrects cached target")
    check(not x:Get("Enemy Old") and x:Get("Enemy New").points==20 and x:RecordCounts().total==1,"correction reindexes old and new targets")


  end)
  local message=ok and (count.." assertions passed (isolated guild simulation).") or ("FAIL after "..count..": "..tostring(err))
  if not quiet then self:Print(message) end
  return ok,message
end
