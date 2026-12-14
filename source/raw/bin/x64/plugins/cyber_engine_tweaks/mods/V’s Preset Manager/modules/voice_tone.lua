local runtime=assert(require("modules/runtime"),"Character Preset Manager runtime did not load")
if setfenv then setfenv(1,runtime) end
local _ENV=runtime

voiceTone={enabled=true,confirmTarget=nil,pushed=false,pushedBridge=nil,watchTimer=0,seenVoice=nil,seenBody=nil}

local function watchIdentity(elapsed)
  voiceTone.watchTimer=voiceTone.watchTimer+(tonumber(elapsed) or 0)
  if voiceTone.watchTimer<1 then return end
  voiceTone.watchTimer=0
  local ok,voice,body=pcall(function()
    local current=Game.GetCharacterCustomizationSystem():GetState()
    if not current then return nil,nil end
    return current:IsBrainGenderMale(),current:IsBodyGenderMale()
  end)
  if not ok or type(voice)~="boolean" or type(body)~="boolean" then return end
  if voice==voiceTone.seenVoice and body==voiceTone.seenBody then return end
  local first=voiceTone.seenVoice==nil
  voiceTone.seenVoice,voiceTone.seenBody=voice,body
  log(("[VOICE] %s voice=%s body=%s editor=%s."):format(first and "Current character:" or "Character changed:",
    voiceTone.label(voice),voiceTone.label(body),tostring(state.app.inCustomization==true)),"info")
end

voiceTone.sync=function(elapsed)
  watchIdentity(elapsed)
  if bodyType and bodyType.sync then bodyType.sync(elapsed) end
  if bodyType and bodyType.pendingLoad~=nil then
    local ok,player=pcall(Game.GetPlayer)
    if not ok or not player then bodyType.pendingLoad=nil end
  end
  local bridge=state.app.nativeBridge
  if not bridge or (voiceTone.pushed==voiceTone.enabled and voiceTone.pushedBridge==bridge) then return end
  local ok=pcall(function() bridge:SetIdentitySwitching(voiceTone.enabled) end)
  if not ok then return end
  local changed=voiceTone.pushed~=voiceTone.enabled
  voiceTone.pushed,voiceTone.pushedBridge=voiceTone.enabled,bridge
  if not changed then return end
  log(("[VOICE] Voice switching in the editor is %s."):format(voiceTone.enabled and "on" or "off"),"info")
  local busy=state.load.auto or state.load.needsContinue or state.load.pendingChange~=nil
  if state.app.inCustomization and state.editor.activeBodyMorphMenu and not busy then refreshCustomizationUi() end
end

local RESULTS={
  [0]="V now uses the %s voice actor. Save your game, then load that save so every scene picks up the new voice.",
  [1]="V already uses the %s voice actor.",
  [-1]="The voice could not be changed because your character's data was not found. Load a save and try again.",
  [-2]="The game returned an unexpected character type, so nothing was changed.",
  [-3]="This game version stores the voice in a different place. Nothing was changed, and this switch needs an update.",
  [-4]="Use the Voice Tone option in the game's character creation menu instead. This switch works only after the game has started.",
  [-5]="The game refused the voice change. Nothing was changed.",
  [-6]="The body type changed during the voice switch. Load your last save before you keep playing.",
  [-7]="The game was busy updating your character. Wait a moment, then try again.",
  [-8]="The game's voice functions were not found. Nothing was changed.",
}

local function characterState()
  local system=Game.GetCharacterCustomizationSystem()
  return system and system:GetState() or nil
end

local function inScene(player)
  local ok,tier=pcall(function()
    local defs=Game.GetAllBlackboardDefs().PlayerStateMachine
    local board=Game.GetBlackboardSystem():GetLocalInstanced(player:GetEntityID(),defs)
    return board:GetInt(defs.SceneTier)
  end)
  return ok and type(tier)=="number" and tier>1
end

voiceTone.label=function(male) return male and "Male" or "Female" end

voiceTone.current=function()
  local ok,value=pcall(function()
    local current=characterState()
    if not current then return nil end
    return current:IsBrainGenderMale()
  end)
  if ok and type(value)=="boolean" then return value end
  return nil
end

voiceTone.blocker=function()
  if state.app.inCustomization or state.editor.openPending then
    return "The editor is open, so use its Voice Tone selector at the top of the list."
  end
  local ok,player=pcall(Game.GetPlayer)
  if not ok or not player then return "Load a save first. The voice switch needs a game in progress." end
  if inScene(player) then return "Wait until the conversation or scene ends, then try again." end
  if voiceTone.current()==nil then return "Your character's voice setting could not be read." end
  return nil
end

voiceTone.apply=function(male)
  local blocked=voiceTone.blocker()
  if blocked then
    state.status.settings=blocked
    return false
  end
  local ok,result=pcall(function() return characterState():CPMSetVoiceTone(male) end)
  result=ok and tonumber(result) or nil
  local message
  if result==nil then
    message="The voice switch is not available. Make sure RED4ext loaded the Character Preset Manager plugin, then restart the game."
  else
    local template=RESULTS[result]
    message=template and template:format(voiceTone.label(male):lower())
      or ("The voice switch stopped with code %d."):format(result)
  end
  state.status.settings=message
  log(("[VOICE] Requested %s voice: result=%s."):format(voiceTone.label(male),tostring(result)),
    (result==0 or result==1) and "info" or "warn")
  return result==0 or result==1
end

return _ENV
