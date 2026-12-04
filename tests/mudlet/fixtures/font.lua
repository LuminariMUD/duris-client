local T=DurisTest
ArjUI.initialDataRequested=true
local output="ArjUI_Console"
local path=getMudletHomeDir().."/arjui_settings.json"
local function saved()
 local f=io.open(path); local text=f and f:read("*a") or ""; if f then f:close() end
 local ok,data=pcall(yajl.to_value,text)
 return ok and type(data)=="table" and data.outputFontSize or nil
end
local function size() return ArjUI.outputFontSize end
local columns={}
local long=string.rep("FONT-WRAP-PROBE ",40)
T.steps({
 {name="default-controls",run=function()
  local f=ArjUI.OUTPUT_FONT
  T.check(size()==f.default and getFontSize(output)==10,"GAME OUTPUT starts at size 10")
  local reset,smaller,larger=ArjUI.resetLayoutButton,ArjUI.fontSmallerButton,ArjUI.fontLargerButton
  T.check(smaller.hidden~=true and larger.hidden~=true,"both text-size buttons are shown")
  T.check(smaller:get_y()==reset:get_y() and larger:get_y()==reset:get_y(),"they sit level with Reset layout")
  T.check(smaller:get_x()==reset:get_x()+reset:get_width()+4 and larger:get_x()==smaller:get_x()+smaller:get_width()+4,
   "smaller then larger follow Reset layout, 4px apart")
  T.check(larger:get_x()+larger:get_width()-ArjUI.panelsButton:get_x()==ArjUI.HEADER_CONTROLS,"HEADER_CONTROLS is the strip's real width")
  T.check(ArjUI.musicFits and ArjUI.musicPrev:get_x()>=larger:get_x()+larger:get_width()+12,"the music strip stays clear of them")
  columns[10]=T.wrapWidth(output)
  feedTriggers(long.."\n")
 end,actions=function() return {T.click(ArjUI.fontLargerButton)} end},
 {name="larger-click",run=function()
  T.check(size()==11 and getFontSize(output)==11,"a real click on A▲ enlarges GAME OUTPUT text by one")
  T.check(saved()==11,"the new size is saved")
  columns[11]=T.wrapWidth(output)
  T.check(columns[11]<columns[10],"a long line wraps into shorter rows at the larger size ("..columns[11].." < "..columns[10]..")")
  T.check(getFontSize("ArjUI_ChatBox")==9,"the chat console keeps its own size")
 end,actions=function() return {T.click(ArjUI.fontSmallerButton),T.click(ArjUI.fontSmallerButton)} end},
 {name="smaller-clicks",run=function()
  T.check(size()==9 and getFontSize(output)==9 and saved()==9,"two real clicks on A▼ reduce it by two and save")
  T.check(T.wrapWidth(output)>columns[10],"a long line wraps into longer rows at the smaller size")
  local f=ArjUI.OUTPUT_FONT
  expandAlias("ui font 99")
  T.check(size()==f.max and getFontSize(output)==f.max,"ui font clamps to the largest size")
  T.check(ArjUI:stepOutputFont(1) and size()==f.max,"A▲ at the largest size changes nothing")
  expandAlias("ui font 1")
  T.check(size()==f.min and getFontSize(output)==f.min,"ui font clamps to the smallest size")
  T.check(ArjUI:stepOutputFont(-1) and size()==f.min,"A▼ at the smallest size changes nothing")
  expandAlias("ui font +"); expandAlias("ui font +"); expandAlias("ui font -")
  T.check(size()==f.min+1,"ui font + and - step by one")
  expandAlias("ui font 14")
  T.check(size()==14 and getFontSize(output)==14 and saved()==14,"ui font <size> sets and saves the size")
  expandAlias("ui font bogus")
  T.check(size()==14 and T.lines(output):find("ui font <7-24> | + | - | reset",1,true),"an unknown argument prints usage and changes nothing")
  expandAlias("ui font")
  T.check(T.lines(output):find("GAME OUTPUT text size: 14",1,true),"ui font alone reports the size")
  local plain=T.wrapWidth(output)
  expandAlias("ui set timestamps on"); expandAlias("ui font 15")
  local stamped=T.wrapWidth(output)
  expandAlias("ui set timestamps off")
  T.check(stamped==T.wrapWidth(output)-13 and stamped<plain-13,"a size change with timestamps shown still leaves room for the time column")
  expandAlias("ui font 14")
  local save=ArjUI.saveSettings
  ArjUI.saveSettings=function() return false end
  T.check(ArjUI:setOutputFontSize(12)==false and size()==14 and getFontSize(output)==14,"a failed save leaves the size as it was")
  ArjUI.saveSettings=save
 end},
 {name="large-text",run=function()
  feedTriggers(long.."\n")
 end},
 {name="reload",run=function()
  ArjUI:kill()
  ArjUI:init(); ArjUI:setupAliases()
  T.check(size()==14 and getFontSize(output)==14,"after a reload GAME OUTPUT is rebuilt at the saved size")
  expandAlias("ui layout reset")
  T.check(size()==14,"Reset layout leaves the text size alone")
  expandAlias("ui font reset")
  T.check(size()==10 and getFontSize(output)==10 and saved()==10,"ui font reset restores size 10")
  for _,bad in ipairs({'"huge"','-3','null','{}'}) do
   local f=assert(io.open(path,"w")); f:write('{"outputFontSize":'..bad..'}'); f:close()
   ArjUI:loadSettings()
   local want=bad=="-3" and ArjUI.OUTPUT_FONT.min or 10
   T.check(size()==want,"a saved size of "..bad.." loads as "..want)
  end
  ArjUI.outputFontSize=10; ArjUI:saveSettings()
 end},
})
