local runtime=assert(require("modules/runtime"),"Character Preset Manager runtime did not load")
if setfenv then setfenv(1,runtime) end
local _ENV=runtime

bodyType={enabled=false,confirmTarget=nil,pendingLoad=nil,lastBlocker=nil,queued=nil,settle=0}

local RESULTS={
  [0]="V's body is now set to %s for the next load. Save your game now, then load that save. V looks the same until you do.",
  [1]="V's body is already set to %s.",
  [-1]="Your character's data was not found. Load a save and try again.",
  [-2]="The game returned an unexpected character type, so nothing was changed.",
  [-3]="This game version stores the body type in a different place. Nothing was changed, and this switch needs an update.",
  [-4]="Use the game's character creation menu instead. This switch works only after the game has started.",
  [-5]="The game refused the body change. Nothing was changed.",
  [-6]="V's voice changed during the body switch. Load your last save before you keep playing.",
  [-7]="The game was busy updating your character. Wait a moment, then try again.",
  [-8]="The game's body functions were not found. Nothing was changed.",
  [-9]="V's saved player data was not found. Nothing was changed.",
  [-10]="V's saved gender has a value this switch does not recognize. Nothing was changed.",
}

bodyType.label=function(male) return male and "Masculine" or "Feminine" end

local function characterState()
  local system=Game.GetCharacterCustomizationSystem()
  return system and system:GetState() or nil
end

bodyType.current=function()
  local ok,value=pcall(function()
    local current=characterState()
    if not current then return nil end
    return current:IsBodyGenderMale()
  end)
  if ok and type(value)=="boolean" then return value end
  return nil
end

bodyType.inEditor=function()
  return state.app.inCustomization==true or state.editor.openPending==true
end

bodyType.blocker=function()
  if bodyType.inEditor() then
    return "Close the editor first. The body switch takes effect when you load a save."
  end
  local ok,player=pcall(Game.GetPlayer)
  if not ok or not player then return "Load a save first. The body switch needs a game in progress." end
  local busyOk,busy=pcall(function()
    local defs=Game.GetAllBlackboardDefs().PlayerStateMachine
    local board=Game.GetBlackboardSystem():GetLocalInstanced(player:GetEntityID(),defs)
    return board:GetInt(defs.SceneTier)>1 or player:IsInCombat()
  end)
  if busyOk and busy then return "Wait until the scene or fight ends, then try again." end
  if bodyType.current()==nil then return "Your character's body setting could not be read." end
  return nil
end

bodyType.watchBlocker=function(blocked)
  if blocked==bodyType.lastBlocker then return end
  bodyType.lastBlocker=blocked
  log(blocked and ("[BODY] Switch unavailable: "..blocked) or "[BODY] Switch is ready.","info")
end

bodyType.apply=function(male)
  local blocked=bodyType.blocker()
  if blocked then
    state.status.settings=blocked
    return false
  end
  local ok,result=pcall(function()
    return characterState():CPMSwitchSavedBody(male,Game.GetPlayer():GetPS())
  end)
  result=ok and tonumber(result) or nil
  local message
  if result==nil then
    message="The body switch is not available. Make sure RED4ext loaded the V's Preset Manager plugin, then restart the game."
  else
    local template=RESULTS[result]
    message=template and template:format(bodyType.label(male):lower())
      or ("The body switch stopped with code %d."):format(result)
  end
  if result==0 then bodyType.pendingLoad=male end
  state.status.settings=message
  log(("[BODY] Requested %s body: result=%s."):format(bodyType.label(male),tostring(result)),
    (result==0 or result==1) and "info" or "warn")
  return result==0 or result==1
end

bodyType.request=function(male)
  local ok,player=pcall(Game.GetPlayer)
  if bodyType.inEditor() and ok and player then
    bodyType.queued=male
    bodyType.settle=0
    state.status.settings=("V's body will switch to %s as soon as you leave the editor. Then save your game and load that save."):format(bodyType.label(male):lower())
    log(("[BODY] Queued %s body until the editor closes."):format(bodyType.label(male)),"info")
    return true
  end
  return bodyType.apply(male)
end

bodyType.sync=function(elapsed)
  if bodyType.queued==nil then return end
  local ok,player=pcall(Game.GetPlayer)
  if not ok or not player then
    bodyType.queued=nil
    state.status.settings="The body switch was canceled because no game is loaded."
    log("[BODY] Canceled the queued body switch because no game is loaded.","warn")
    return
  end
  if bodyType.blocker() then
    bodyType.settle=0
    return
  end
  bodyType.settle=bodyType.settle+(tonumber(elapsed) or 0)
  if bodyType.settle<2 then return end
  bodyType.settle=0
  local male=bodyType.queued
  bodyType.queued=nil
  bodyType.apply(male)
end

return _ENV
