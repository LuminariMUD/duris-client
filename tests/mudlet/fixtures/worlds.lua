local T = DurisTest
local originalInfo, originalOpen = getConnectionInfo, openUrl
local host, opened = "mud.duris.sbs.example", {}
getConnectionInfo = function() return host,7777,true end
openUrl = function(url) opened[#opened+1] = url end
local function room(zone)
  T.emit("Room.Info",{num=90010,zone=zone,name="Gate",area="Test area",exits={n=90011}})
end
local function links() return {T.click(ArjUI.globeBtn),T.click(ArjUI.areaLabel)} end
T.steps({
  {name="unknown",run=function()
    raiseEvent("sysConnectionEvent")
    room(9001)
    T.check(ArjUI.gameMode=="auto" and not ArjUI.game,"unknown hostname stays unresolved")
    T.check(T.lines("ArjUI_Console"):find("Type ui game sbs or ui game newduris",1,true),"unknown host names the selection command")
    T.check(ArjUI.state.room=="Gate" and not next(ArjMapper.requests or {}),"room works without website")
  end,actions=links},
  {name="sbs",run=function()
    T.check(#opened==0,"unresolved wiki buttons stay idle")
    host="MUD.DURIS.SBS."
    raiseEvent("sysConnectionEvent")
    T.emit("Char.Status",{name="Birch",level=30,class="Warrior",race="Human"})
    room(9001)
  end,wait=.6,verify=function()
    T.check(ArjUI.game=="sbs" and ArjMapper.state.zoneData[9001].nodes[1].name=="Bronze Gate","SBS graph via normalized host")
  end,actions=links},
  {name="override",run=function()
    T.check(opened[1]=="https://duris.sbs/wiki/map" and opened[2]=="https://duris.sbs/wiki/zones/9001","SBS wiki destinations")
    room(9002)
    T.check(ArjMapper.requests[9002],"SBS download is outstanding")
    room(9001)
    ArjUI.damage.session=75
    expandAlias("ui game newduris")
    T.check(not next(ArjMapper.state.zoneData) and not ArjMapper.requests[9002],"old cache and request retired")
    T.check(ArjUI.playerName=="Birch" and ArjUI.state.charLevel==30 and ArjUI.state.room=="Gate"
      and ArjUI.initialDataRequested and ArjUI.damage.session==75,"override keeps the connected character")
  end,wait=1.3,verify=function()
    T.check(ArjMapper.state.zoneData[9001].nodes[1].name=="New Duris Gate" and not ArjMapper.state.zoneData[9002],"current zone reloads from the selected world; overlapping zone and late download isolated")
  end,actions=links},
  {name="auto-again",run=function()
    T.check(opened[3]=="https://www.newduris.com/wiki/map" and opened[4]=="https://www.newduris.com/wiki/zones/9001","New Duris wiki destinations")
    ArjUI:loadSettings()
    T.check(ArjUI.gameMode=="newduris","override survives settings reload")
    host="mud.newduris.com"
    expandAlias("ui game auto")
    T.check(ArjUI.game=="newduris" and ArjUI.gameReason=="hostname" and ArjMapper.state.zoneData[9001],"same world keeps the graph")
    getConnectionInfo,openUrl=originalInfo,originalOpen
  end},
})
