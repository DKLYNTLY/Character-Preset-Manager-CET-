local runtime = assert(require("modules/runtime"),
  "Character Preset Manager runtime did not load")
if setfenv then setfenv(1, runtime) end
local _ENV = runtime
local storage = require("modules/application/storage")
local fileAdapter = require("modules/adapters/files")
local stateModel = require("modules/domain/state")
local libraryModel = require("modules/domain/library")
local names = require("modules/domain/names")
local jsonCodec = require("modules/domain/json")
local acuV2 = require("modules/domain/acu_v2")
local presetCodec = require("modules/domain/preset_codec")
local configCodec = require("modules/domain/config_codec")
local preset9 = require("modules/domain/preset9_codec")
local capture9 = require("modules/adapters/format9_capture")

helpers.capturePreset9 = function(options)
  local contents, count, missing = capture9.capture({
    Game=Game,ToCName=ToCName,NameToString=NameToString,log=log,
    profile=helpers.loadProfile,clock=helpers.loadClock,
  }, options)
  if not contents then return nil end
  local started=helpers.loadProfile and helpers.loadClock()
  local preset = preset9.decode(contents, false)
  if helpers.loadProfile then helpers.loadProfile.add("historyDecode",math.max(0,helpers.loadClock()-started)) end
  return preset, missing
end

local function encodeJsonCodepoint(codepoint)
  if utf8 and utf8.char then return pcall(utf8.char, codepoint) end
  return false, nil
end

local function decodeJsonPreset(contents)
  return jsonCodec.decode(contents, encodeJsonCodepoint)
end

local function readAcuJsonPreset(file, path, metadataOnly)
  local contents = file:read("*a")
  if type(contents) ~= "string" then return nil end
  local decoded = decodeJsonPreset(contents)
  if type(decoded) ~= "table" then
    log(("[FILES] ACU JSON preset could not be read: file='%s'.")
      :format(path), "warn")
    return nil
  end
  return presetCodec.decodeAcuJson(decoded, metadataOnly)
end

function readPresetFile(path, metadataOnly)
  local file = io.open(path, "r")
  if not file then return nil end
  local sizeOk, size = pcall(file.seek, file, "end")
  if not sizeOk or not size or size > MAX_PRESET_BYTES then
    file:close()
    log(("[FILES] Preset rejected because its size is invalid: file='%s' bytes='%s'.")
      :format(path, tostring(size)), "warn")
    return nil
  end
  local rewindOk, rewindResult = pcall(file.seek, file, "set", 0)
  if not rewindOk or rewindResult == nil then file:close(); return nil end
  local firstCharacter
  while true do
    firstCharacter = file:read(1)
    if not firstCharacter or not firstCharacter:match("%s") then break end
  end
  local jsonPreset = firstCharacter == "{" or firstCharacter == "["
  local jsonRewindOk, jsonRewindResult = pcall(file.seek, file, "set", 0)
  if not jsonRewindOk or jsonRewindResult == nil then file:close(); return nil end
  if jsonPreset then
    local preset = readAcuJsonPreset(file, path, metadataOnly)
    file:close()
    return preset
  end
  local contents = file:read("*a")
  file:close()
  local body, header
  if type(contents) == "string" then body, header = acuV2.envelope(contents) end
  if body ~= nil then
    local preset, reason = acuV2.decode(body, header, metadataOnly, encodeJsonCodepoint)
    if not preset then log("[FILES] " .. reason .. " File: " .. tostring(path), "warn") end
    return preset
  end
  local preset, diagnostics = presetCodec.decodeText(contents, path, metadataOnly)
  for _, diagnostic in ipairs(diagnostics) do log(diagnostic.message, diagnostic.level) end
  return preset
end

state.presetEntryCount = function(preset)
  return libraryModel.presetEntryCount(preset)
end

state.hydratePreset = function(preset, path)
  if not preset then return nil end
  if preset.entries then return preset end
  local loaded = readPresetFile(path)
  if not loaded then return nil end
  libraryModel.mergeHydrated(preset, loaded)
  preset.fingerprint = fileFingerprint(path, MAX_PRESET_BYTES)
  preset.lazy = false
  return preset
end

state.dehydratePreset = function(preset)
  return libraryModel.dehydratePreset(preset)
end

state.updatePresetLibraryFolder = function(preset, logicalName)
  if not preset then return false, nil end
  if not preset.entries then
    local storage = preset.storage
    if not storage then return false, nil end
    preset = state.hydratePreset(preset, PRESET_DIR .. "/" .. storage .. ".preset")
    if not preset then return false, nil end
  end
  local change = libraryModel.headerChange(preset, logicalName, CURRENT_PRESET_FORMAT)
  if not change then return true, nil end
  libraryModel.applyHeader(preset, logicalName)
  if writePresetPath(PRESET_DIR .. "/" .. preset.storage .. ".preset", preset) then
    return true, change
  end
  libraryModel.restoreHeader(change)
  return false, nil
end

state.restorePresetLibraryFolder = function(change)
  if not change or not change.preset or not change.storage then return true end
  libraryModel.restoreHeader(change)
  return writePresetPath(PRESET_DIR .. "/" .. change.storage .. ".preset", change.preset)
end

function hydrateNamedPreset(name)
  local preset = name and state.library.presets[name]
  if not preset then return nil end
  return state.hydratePreset(preset, presetPath(name))
end

function hydrateNamedPresetMetadata(name)
  local preset = name and state.library.presets[name]
  if not preset then return nil end
  if preset.entries or preset.metadataLoaded == true then return preset end
  local loaded = readPresetFile(presetPath(name), true)
  if not loaded then return nil end
  libraryModel.mergeMetadata(preset, loaded)
  return preset
end

state.invalidatePreflight = function()
  stateModel.invalidatePreflight(state.load)
end

function writePresetContents(path, preset)
  if preset and preset.importKind == "acu-v2" then
    log("[FILES] This ACU preset keeps choice details that the CPM writer cannot safely preserve. Load it, check the appearance, then save a new preset.", "warn")
    return false
  end
  return writeFileSafely(path, "w", function(file)
    local contents, chunks = presetCodec.encode(preset, MOD_NAME)
    if not contents then return false end
    for _, chunk in ipairs(chunks) do
      if not file:write(chunk) then return false end
    end
    return file:flush() ~= nil
  end)
end

function writeLinesIfChanged(path, lines, description, maximumBytes)
  return storage.writeLinesIfChanged({
    read = readBoundedFile,
    atomicReplace = atomicReplace,
    writeBytes = function(temporary, contents) return fileAdapter.writeBytes(io, temporary, contents) end,
  }, path, lines, description, maximumBytes)
end

writeConfig = function()
  local preferences = state.preferences
  local result = atomicReplace(CONFIG_FILE, function(temporary)
    return writeFileSafely(temporary, "wb", function(file)
      return file:write(
        configCodec.encode(preferences)
      ) ~= nil and file:flush() ~= nil
    end)
  end, "config")
  return result
end

readConfig = function()
  local config = configCodec.defaultConfig()
  local file = io.open(CONFIG_FILE, "rb")
  if not file then return config, false end
  local sizeOk, size = pcall(file.seek, file, "end")
  local rewindOk, rewindResult = pcall(file.seek, file, "set", 0)
  if not sizeOk or not size or size > configCodec.MAX_CONFIG_BYTES
      or not rewindOk or rewindResult == nil then
    file:close()
    log("[CONFIG] Config is unreadable or exceeds 16 KB; defaults were used.", "warn")
    return config, false
  end
  local contents = file:read("*a")
  file:close()
  local diagnostics
  config, diagnostics = configCodec.decode(contents)
  for _, diagnostic in ipairs(diagnostics) do log(diagnostic.message, diagnostic.level) end
  return config, true
end

function writePresetPath(path, preset, expectedFingerprint)
  local function unchanged()
    if expectedFingerprint == false then return not fileExists(path) end
    if expectedFingerprint ~= nil then return fileFingerprint(path,MAX_PRESET_BYTES)==expectedFingerprint end
    return true
  end
  if not unchanged() then return false end
  preset.managedByCpm = true
  local wrote = atomicReplace(path, function(temporary)
    if not unchanged() or not writePresetContents(temporary, preset) then return false end
    return unchanged() and presetsMatch(preset, readPresetFile(temporary))
  end, "preset")
  if wrote then preset.fingerprint = fileFingerprint(path, MAX_PRESET_BYTES) end
  return wrote
end

presetsMatch = function(expected, actual)
  if expected and actual and (tonumber(expected.format) == 9 or tonumber(actual.format) == 9) then
    if tonumber(expected.format) ~= 9 or tonumber(actual.format) ~= 9 then return false end
    local contents = preset9.encode(expected, MOD_NAME)
    return contents ~= nil and contents == preset9.encode(actual, MOD_NAME)
  end
  local expectedEntries = expected and expected.entries or {}
  local actualEntries = actual and actual.entries or {}
  if expected and actual and expected.fingerprint and actual.fingerprint then
    return expected.fingerprint == actual.fingerprint
  end
  if state.presetEntryCount(expected) ~= state.presetEntryCount(actual) then return false end
  if (tonumber(expected and expected.format) or 4) >= 5 then
    for _, key in ipairs({ "format", "source", "created", "modified", "notes", "tags", "favorite" }) do
      if tostring(expected[key] or "") ~= tostring(actual and actual[key] or "") then
        return false
      end
    end
    if (tonumber(expected and expected.format) or 4) >= CURRENT_PRESET_FORMAT then
      if expected.managedByCpm ~= actual.managedByCpm
          or tostring(expected.presetName or "")
            ~= tostring(actual.presetName or "")
          or tostring(expected.libraryFolder or "")
            ~= tostring(actual.libraryFolder or "") then return false end
    end
  end
  if not expected or not actual or not expected.entries or not actual.entries then
    return true
  end
  for index, entry in ipairs(expectedEntries) do
    local other = actualEntries[index]
    if not other
        or tostring(entry.key) ~= tostring(other.key)
        or (tonumber(entry.index) or 0) ~= (tonumber(other.index) or 0) then
      return false
    end
    if (tonumber(expected and expected.format) or 4) >= 6
        and tostring(entry.slot or "") ~= tostring(other.slot or "") then return false end
    if (tonumber(expected and expected.format) or 4) >= 7
        and tostring(entry.choice or "") ~= tostring(other.choice or "") then return false end
  end
  return true
end

function readVerifiedPresetCopy(expected, path)
  local copy = readPresetFile(path)
  if not copy or not presetsMatch(expected, copy) then return nil end
  copy.fingerprint = fileFingerprint(path, MAX_PRESET_BYTES)
  return copy
end

function cleanupFailureMessage(paths, cleanedMessage, leftoverMessage)
  return removeFileList(paths) and cleanedMessage or leftoverMessage
end

function uniquePresetCopyName(sourceName)
  return names.uniquePresetCopyName(sourceName, state.library.presets)
end

function findExistingFolderName(name, excludeName)
  return names.findExistingFolderName(name, excludeName, state.library.folders)
end

function folderNameExists(name)
  return names.folderNameExists(name, state.library.folders)
end

function uniqueFolderCopyName(sourceName)
  return names.uniqueFolderCopyName(sourceName, state.library.folders)
end

function findPresetSaveTarget(name)
  if state.library.presets[name] then return name end
  local lower, match = name:lower(), nil
  for existing in pairs(state.library.presets) do
    if existing:lower() == lower then
      if match then return nil, true end
      match = existing
    end
  end
  return match
end

function savePreset(confirmOverwrite)
  helpers.auditSection("CREATE PRESET")
  log(("[PRESET] Create requested: enteredName='%s' overwriteConfirmed=%s")
    :format(tostring(state.library.newName), tostring(confirmOverwrite == true)), "info")
  local _, options, optionsError = getOptions()
  if helpers.appearanceTrace then helpers.appearanceTrace("source", options) end
  if not options then
    setStatus("create", "Open new-game creation, the full editor, a mirror, or a supported ripperdoc.", true)
    log("[create] " .. tostring(optionsError), "warn")
    return
  end
  local leafName, nameError = validatedPresetName(state.library.newName)
  if not leafName then setStatus("create", nameError, true); return end
  local name = joinFolder(state.library.selectedFolder, leafName)
  local enteredName = name
  local armedOverwriteName = state.library.pendingOverwriteName
  local armedOverwriteFingerprint = state.library.pendingOverwriteFingerprint
  local armedOverwritePath = state.library.pendingOverwritePath
  cancelConfirmations()
  resetLoadState()

  local collision, ambiguous = findPresetSaveTarget(name)
  if ambiguous then
    setStatus("create", "More than one preset matches that name. Enter the exact name.", true)
    return
  end
  local previousPreset
  if collision then
    name = collision
    local path = presetPath(name)
    local currentFingerprint = fileFingerprint(path)
    local loaded = currentFingerprint and readPresetFile(path)
    if not loaded or fileFingerprint(path) ~= currentFingerprint then
      setStatus("create", "The existing preset could not be checked safely. Refresh the library and try again.", true)
      return
    end
    if loaded.importKind == "acu-v2" then
      setStatus("create", "Save the appearance under a new name to keep the ACU file unchanged.", true)
      return
    end
    if not confirmOverwrite or armedOverwriteName ~= name or armedOverwritePath ~= path
        or armedOverwriteFingerprint ~= currentFingerprint then
      state.library.pendingOverwriteName = name
      state.library.pendingOverwritePath = path
      state.library.pendingOverwriteFingerprint = currentFingerprint
      local displayName = name == baseName(name) and (name .. " in All Presets") or name
      local renameNote = enteredName ~= name
        and (' and rename it to "%s". Type the exact name to keep its current capitalization')
          :format(baseName(enteredName)) or ""
      local message = confirmOverwrite and armedOverwriteName == name
        and ('"%s" changed since you last checked it. Review it and select Confirm Overwrite again.')
          :format(displayName)
        or ('Select Confirm Overwrite to replace "%s"%s.'):format(displayName, renameNote)
      setStatus("create", message, false)
      return
    end
    previousPreset = {storage = state.library.presets[name].storage}
    libraryModel.mergeHydrated(previousPreset, loaded)
  end

  local captureOk, captured, missing = pcall(helpers.capturePreset9, options)
  if not captureOk or not captured or not captured.entries or #captured.entries == 0 then
    setStatus("create", "The current appearance could not be captured safely.", true)
    return
  end
  local entries = captured.entries
  if missing and missing > 0 then
    log(("[SNAPSHOT] %d editable choices have no verified identity. Those records will not request a change.")
      :format(missing), "warn")
  end

  local storage = previousPreset and previousPreset.storage
    or uniqueStorageName(leafName)
  if not storage then
    setStatus("create", "The mod could not create a safe file name for this preset.", true)
    return
  end
  local created = previousPreset and previousPreset.created or logTimestamp()
  local modified = logTimestamp()
  local newPreset = libraryModel.newSavedPreset(previousPreset, entries, name, storage,
    created, modified, CURRENT_PRESET_FORMAT, MOD_NAME)
  newPreset.format9Rows = captured.format9Rows
  newPreset.sourceBody, newPreset.sourceVoice = captured.sourceBody, captured.sourceVoice
  local storagePath = PRESET_DIR .. "/" .. storage .. ".preset"
  local expectedFingerprint = previousPreset and armedOverwriteFingerprint or false
  if not writePresetPath(storagePath, newPreset, expectedFingerprint) then
    setStatus("create", "Could not write " .. storagePath .. ".", true)
    return
  end
  state.library.presets[name] = newPreset
  if not writeCatalog(state.library.presets, state.library.folders, state.library.manualFolders,
      state.library.ignoredPhysicalFolders) then
    local rolledBack = true
    if previousPreset then
      rolledBack = writePresetPath(storagePath, previousPreset)
      state.library.presets[name] = previousPreset
    else
      rolledBack = removeFileList({ storagePath })
      state.library.presets[name] = nil
    end
    setStatus("create", rolledBack
      and "The preset's folder could not be recorded, so the preset was not saved."
      or "The folder list could not be saved. The preset file could not be put back as it was before.", true)
    return
  end
  state.library.selected = name
  state.library.presetNotes = newPreset.notes or ""
  state.library.presetTags = newPreset.tags or ""
  invalidateViewCache()
  state.library.renameName = ""
  state.library.newName = ""
  resetLoadState()
  log(("Created preset '%s': format=%d orderedOptions=%d")
    :format(name, CURRENT_PRESET_FORMAT, #entries), "info")
  if writeInventory(state.library.presets, state.library.folders) then
    setStatus("create", ("Saved \"%s\" with %d options.")
      :format(name, #entries), false, "success")
  else
    setStatus("create", ("Saved \"%s\", but the preset file list could not be updated.")
      :format(name), false, "warning")
  end
  if previousPreset and enteredName ~= name then
    state.library.renameName = baseName(enteredName)
    renamePreset()
    local renameStatus = state.status.sections.rename
    if renameStatus.error then
      setStatus("create", ("Saved \"%s\", but its capitalization could not be changed: %s")
        :format(name, tostring(renameStatus.message or "")), false, "warning")
    else
      setStatus("create", ("Saved and renamed \"%s\" to \"%s\" with %d options.")
        :format(name, enteredName, #entries), false, "success")
    end
  end
end

function renamePreset()
  helpers.auditSection("RENAME PRESET")
  if not state.library.selected or not state.library.presets[state.library.selected] then
    setStatus("rename", "Select a preset before renaming it.", true)
    return
  end
  local newLeafName, nameError = validatedPresetName(state.library.renameName)
  if not newLeafName then setStatus("rename", nameError, true); return end
  local old = state.library.selected
  local newName = libraryModel.renameTarget(old, newLeafName)
  if newName == old then setStatus("rename", "The preset already has this name."); return end
  local collision = findPresetCollision(newName, old)
  if collision then
    setStatus("rename", ("A preset named \"%s\" already exists."):format(collision), true)
    return
  end
  local preset = state.library.presets[old]
  local oldStorage = preset.storage
  local newStorage = libraryModel.renameStorageTarget(oldStorage, newLeafName)
  local oldPath = PRESET_DIR .. "/" .. oldStorage .. ".preset"
  local newPath = PRESET_DIR .. "/" .. newStorage .. ".preset"
  local physicalRenameNeeded = newStorage ~= oldStorage
  local caseOnlyStorage = newStorage ~= oldStorage and newStorage:lower() == oldStorage:lower()
  if physicalRenameNeeded and not caseOnlyStorage and fileExists(newPath) then
    setStatus("rename", "A shareable preset file with that name already exists.", true)
    return
  end
  local renamePlan = {
    storage = oldStorage,
    destinationStorage = newStorage,
    name = old,
  }
  if physicalRenameNeeded then
    if not writeTransaction("prepared", "rename", { renamePlan }) then
    setStatus("rename", "The recovery record for this rename could not be created.", true)
      return
    end
    local renamed, renameError = renameFile(oldPath, newPath)
    if not renamed then
      deleteFile(TRANSACTION_FILE)
      setStatus("rename", "The shareable preset file could not be renamed: " ..
        tostring(renameError), true)
      return
    end
    preset.storage = newStorage
  end
  state.library.presets[old] = nil
  state.library.presets[newName] = preset
  local persisted = persistVirtualState(state.library.presets, state.library.folders, state.library.manualFolders,
      state.library.ignoredPhysicalFolders)
  local transactionCompleted = persisted and (not physicalRenameNeeded
    or completeTransaction("rename", { renamePlan }))
  if not transactionCompleted then
    state.library.presets[newName] = nil
    state.library.presets[old] = preset
    if physicalRenameNeeded then
      local rolledBack = renameFile(newPath, oldPath) ~= nil
      preset.storage = rolledBack and oldStorage or newStorage
      if not rolledBack then
        local repaired = writeCatalog(state.library.presets, state.library.folders, state.library.manualFolders,
          state.library.ignoredPhysicalFolders)
        setStatus("rename", repaired
          and "The library name could not be changed, and the file could not be moved back. The folder list now uses the new filename."
          or "The library name could not be changed. The file could not be moved back, and its folder list could not be repaired.", true)
        return
      end
      deleteFile(TRANSACTION_FILE)
    end
    if persisted then
      writeCatalog(state.library.presets, state.library.folders, state.library.manualFolders,
        state.library.ignoredPhysicalFolders)
      writeInventory(state.library.presets, state.library.folders)
    end
    setStatus("rename", "The folder list or recovery record could not be saved, so the preset was not renamed.", true)
    return
  end
  state.library.selected = newName
  invalidateViewCache()
  state.library.renameName = ""
  cancelConfirmations()
  resetLoadState()
  setStatus("rename", "Renamed \"" .. old .. "\" to \"" .. newName .. "\".",
    false, "success")
  log(("[PRESET] Display and physical rename completed: '%s' -> '%s' storage='%s'.")
    :format(old, newName, preset.storage), "complete")
end

function movePresetToSelectedFolder()
  clearStatus("folder")
  helpers.auditSection("MOVE PRESET")
  if not state.library.selected or not state.library.presets[state.library.selected] then
    setStatus("folder", "Select a preset before moving it.", true); return false
  end
  local old = state.library.selected
  local newName = libraryModel.moveTarget(old, state.library.selectedFolder)
  if newName == old then
    setStatus("folder", "The preset is already in the selected folder."); return false
  end
  local collision = findPresetCollision(newName, old)
  if collision then
    setStatus("folder",
      ("A preset named \"%s\" already exists there."):format(baseName(collision)), true); return false
  end
  local preset = state.library.presets[old]
  local folderUpdated, folderChange = state.updatePresetLibraryFolder(preset, newName)
  if not folderUpdated then
    setStatus("folder", "The preset's saved folder could not be updated, so the preset was not moved.", true)
    return false
  end
  state.library.presets[old] = nil
  state.library.presets[newName] = preset
  if not persistVirtualState(state.library.presets, state.library.folders, state.library.manualFolders,
      state.library.ignoredPhysicalFolders) then
    state.library.presets[newName] = nil
    state.library.presets[old] = preset
    local folderRestored = state.restorePresetLibraryFolder(folderChange)
    setStatus("folder",
      folderRestored
        and "The folder list could not be saved, so the preset was not moved."
        or "The folder list could not be saved. The preset's stored folder could not be put back as it was before.",
      true); return false
  end
  state.library.selected = newName
  invalidateViewCache()
  cancelConfirmations()
  resetLoadState()
  setStatus("folder",
    ("Moved \"%s\" to %s."):format(baseName(newName),
      state.library.selectedFolder == "" and "All Presets" or state.library.selectedFolder), false, "success")
  log(("[PRESET] Virtual move completed: '%s' -> '%s' storage='%s'.")
    :format(old, newName, preset.storage), "complete")
  return true, newName
end

function moveSelectedBulkPresetsToFolder()
  clearStatus("bulk")
  helpers.auditSection("BULK MOVE PRESETS")
  local names = selectedBulkPresetNames()
  if #names == 0 then
    setStatus("bulk", "Select at least one preset before moving.", true)
    return false
  end
  local target = state.trash.bulkTargetFolder or ""
  if target ~= "" and not state.library.folders[target] then
    setStatus("bulk", "Choose an available destination folder.", true)
    return false
  end
  local destinations = {}
  for _, name in ipairs(names) do
    local destination = libraryModel.moveTarget(name, target)
    local lowered = destination:lower()
    local collision = findPresetCollision(destination, name)
    if destination == name then
      setStatus("bulk", ("\"%s\" is already in that folder."):format(baseName(name)), true)
      return false
    end
    if collision or destinations[lowered] then
      setStatus("bulk", ("The destination already has, or would receive, more than one preset named \"%s\".")
        :format(baseName(name)), true)
      return false
    end
    destinations[lowered] = true
  end
  local previousSelected = state.library.selected
  local movedNames = {}
  state.library.selectedFolder = target
  for _, name in ipairs(names) do
    state.library.selected = name
    local moved, newName = movePresetToSelectedFolder()
    if not moved then
      setStatus("bulk", ("Bulk move stopped after %d of %d presets. Review the folder list before trying again.")
        :format(#movedNames, #names), true)
      invalidateBulkSelectionCache()
      return false
    end
    table.insert(movedNames, newName)
    state.trash.bulkSelected[name] = nil
    state.trash.bulkSelected[newName] = true
  end
  if previousSelected and state.library.presets[previousSelected] then
    state.library.selected = previousSelected
  else
    state.library.selected = movedNames[#movedNames]
  end
  invalidateBulkSelectionCache()
  setStatus("bulk", ("Moved %d preset%s to %s.")
    :format(#movedNames, #movedNames == 1 and "" or "s",
      target == "" and "All Presets" or target), false, "success")
  return true
end

function savePresetMetadata()
  if not state.library.selected or not state.library.presets[state.library.selected] then
    setStatus("rename", "Select a preset before saving its details.", true); return
  end
  local preset = hydrateNamedPreset(state.library.selected)
  if not preset then
    setStatus("rename", "The selected preset could not be read safely.", true)
    return
  end
  if preset.importKind == "acu-v2" then
    setStatus("rename", "This ACU file keeps extra choice details. Load it, check the appearance, then save a new preset before editing notes or tags.", true)
    return
  end
  local previous = libraryModel.beginMetadata(preset, state.library.presetNotes, state.library.presetTags)
  libraryModel.finishMetadata(preset, state.library.selected, logTimestamp(), MOD_NAME, preset.format == 9 and 9 or 8)
  if not writePresetPath(presetPath(state.library.selected), preset) then
    libraryModel.restoreMetadata(preset, previous)
    setStatus("rename", "Preset details could not be saved safely.", true)
    return
  end
  state.library.presetNotes = preset.notes
  state.library.presetTags = preset.tags
  invalidateViewCache()
  local inventorySaved = writeInventory(state.library.presets, state.library.folders)
  setStatus("rename", "Saved details for \"" .. state.library.selected .. "\"." ..
    (inventorySaved and "" or " The preset file list could not be updated."),
    false, inventorySaved and "success" or "warning")
end

function toggleSelectedPresetFavorite()
  local name = state.library.selected
  local preset = name and hydrateNamedPreset(name)
  if not preset then
    setStatus("load", "Select a preset before changing its favorite status.", true)
    return false
  end
  if preset.importKind == "acu-v2" then
    setStatus("load", "Favorites would rewrite this ACU file. Save the checked appearance as a new preset first.", true)
    return false
  end
  local previous = libraryModel.beginFavorite(preset)
  libraryModel.finishFavorite(preset, name, logTimestamp())
  if not writePresetPath(presetPath(name), preset) then
    libraryModel.restoreFavorite(preset, previous)
    setStatus("load", "The favorite setting could not be saved safely.", true)
    return false
  end
  invalidateViewCache()
  local inventorySaved = writeInventory(state.library.presets, state.library.folders)
  setStatus("load", (preset.favorite and "Added \"%s\" to Favorites."
      or "Removed \"%s\" from Favorites."):format(name) ..
    (inventorySaved and "" or " The preset file list could not be updated."),
    false, inventorySaved and "success" or "warning")
  return true
end

function duplicatePreset()
  helpers.auditSection("DUPLICATE PRESET")
  if not state.library.selected or not state.library.presets[state.library.selected] then
    setStatus("rename", "Select a preset before duplicating it.", true); return
  end
  local source = state.library.selected
  local destination = uniquePresetCopyName(source)
  if not destination then
    setStatus("rename", "No unused name could be found for the copy.", true); return
  end
  local sourcePreset = hydrateNamedPreset(source)
  if not sourcePreset then
    setStatus("rename", "The selected preset could not be read safely.", true)
    return
  end
  local storage = uniqueStorageName(baseName(destination))
  if not storage then
    setStatus("rename", "The mod could not create a safe file name for the copy.", true); return
  end
  local destinationPath = PRESET_DIR .. "/" .. storage .. ".preset"
  if not copyFile(presetPath(source), destinationPath) then
    setStatus("rename", cleanupFailureMessage({ destinationPath },
      "The duplicate could not be written.",
      "Copying failed. The unfinished file could not be removed."), true); return
  end
  local duplicate = readVerifiedPresetCopy(sourcePreset, destinationPath)
  if not duplicate then
    setStatus("rename", cleanupFailureMessage({ destinationPath },
      "The duplicate could not be verified.",
      "The copy failed its check. Its file could not be removed."), true); return
  end
  duplicate.storage = storage
  state.library.presets[destination] = duplicate
  if not persistVirtualState(state.library.presets, state.library.folders, state.library.manualFolders,
      state.library.ignoredPhysicalFolders) then
    state.library.presets[destination] = nil
    setStatus("rename", cleanupFailureMessage({ destinationPath },
      "The folder list could not be saved, so the copy was removed.",
      "The folder list could not be saved, and the copied file could not be removed."), true)
    return
  end
  state.library.selected = destination
  invalidateViewCache()
  state.library.renameName = ""
  cancelConfirmations()
  resetLoadState()
  setStatus("rename", ("Duplicated \"%s\" as \"%s\"."):format(source, destination),
    false, "success")
  log(("[PRESET] Duplicate completed: source='%s' destination='%s' storage='%s'.")
    :format(source, destination, storage), "complete")
end

local saveWithExistingBehavior = savePreset
function savePreset(confirmOverwrite)
  if helpers.appearanceTrace then helpers.appearanceTrace("begin", "save", state.library.newName, CURRENT_PRESET_FORMAT) end
  local ok, result = pcall(saveWithExistingBehavior, confirmOverwrite)
  if helpers.appearanceTrace then helpers.appearanceTrace("after", "save", ok and "returned" or "error") end
  if not ok then error(result, 0) end
end

return _ENV
