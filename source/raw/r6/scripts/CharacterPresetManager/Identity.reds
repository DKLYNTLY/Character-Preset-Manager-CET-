module CPM

@addMethod(gameuiICharacterCustomizationState)
public native func CPMSetVoiceTone(male: Bool) -> Int32

@addMethod(characterCreationVoiceOverSwitcher)
public func CPMShowValue(male: Bool) -> Void {
  this.m_isMale = male;
  inkTextRef.SetText(this.m_selectedLabel, male ? "LocKey#43481" : "LocKey#43482");
}

@addField(characterCreationBodyMorphMenu)
private let cpmVoiceCaptured: Bool;

@addField(characterCreationBodyMorphMenu)
private let cpmOriginalVoiceMale: Bool;

@addField(characterCreationBodyMorphMenu)
private let cpmVoiceConfirmed: Bool;

@addMethod(characterCreationBodyMorphMenu)
private func CPMVoiceSwitchingAllowed() -> Bool {
  if !this.m_updatingFinalizedState || !IsDefined(this.m_characterCustomizationState) { return false; };
  let bridge: ref<NativeBridge> = this.CPMGetNativeBridge();
  return IsDefined(bridge) && bridge.IdentitySwitchingAllowed() && !bridge.IsLoadBusy();
}

@addMethod(characterCreationBodyMorphMenu)
private func CPMCaptureVoice() -> Void {
  if this.cpmVoiceCaptured || !IsDefined(this.m_characterCustomizationState) { return; };
  this.cpmOriginalVoiceMale = this.m_characterCustomizationState.IsBrainGenderMale();
  this.cpmVoiceCaptured = true;
}

@addMethod(characterCreationBodyMorphMenu)
private func CPMRestoreVoice() -> Void {
  let customization: ref<gameuiICharacterCustomizationState> = this.m_characterCustomizationState;
  if !this.cpmVoiceCaptured || this.cpmVoiceConfirmed || !IsDefined(customization) { return; };
  if NotEquals(customization.IsBrainGenderMale(), this.cpmOriginalVoiceMale) {
    Print(s"[CPM] Restoring the original voice: result=\(customization.CPMSetVoiceTone(this.cpmOriginalVoiceMale))");
  };
}

@addField(characterCreationBodyMorphMenu)
private let cpmVoiceToRestore: Bool;

@addMethod(characterCreationBodyMorphMenu)
private func CPMMatchVoiceToBody() -> Bool {
  let customization: ref<gameuiICharacterCustomizationState> = this.m_characterCustomizationState;
  if !this.m_updatingFinalizedState || !IsDefined(customization) { return false; };
  let voice: Bool = customization.IsBrainGenderMale();
  let body: Bool = customization.IsBodyGenderMale();
  if Equals(voice, body) { return false; };
  this.CPMCaptureVoice();
  if customization.CPMSetVoiceTone(body) != 0 { return false; };
  this.cpmVoiceToRestore = voice;
  return true;
}

@addMethod(characterCreationBodyMorphMenu)
private func CPMRestoreMatchedVoice() -> Void {
  let restored: Int32 = this.m_characterCustomizationState.CPMSetVoiceTone(this.cpmVoiceToRestore);
  let list: wref<inkCompoundWidget> = inkWidgetRef.Get(this.m_optionsList) as inkCompoundWidget;
  if IsDefined(list) {
    let index: Int32 = 0;
    while index < list.GetNumChildren() {
      let child: wref<inkWidget> = list.GetWidgetByIndex(index);
      let switcher: wref<characterCreationVoiceOverSwitcher> = IsDefined(child) ? child.GetController() as characterCreationVoiceOverSwitcher : null;
      if IsDefined(switcher) { switcher.CPMShowValue(this.cpmVoiceToRestore); };
      index += 1;
    };
  };
  Print(s"[CPM] Built the editor list with the voice matching the body, then restored the voice: result=\(restored)");
}

@wrapMethod(characterCreationBodyMorphMenu)
public final func InitializeList() -> Void {
  let matched: Bool = this.CPMMatchVoiceToBody();
  wrappedMethod();
  if matched { this.CPMRestoreMatchedVoice(); };
}

@wrapMethod(characterCreationBodyMorphMenu)
public final func RefreshList() -> Void {
  let matched: Bool = this.CPMMatchVoiceToBody();
  wrappedMethod();
  if matched { this.CPMRestoreMatchedVoice(); };
}

@wrapMethod(characterCreationBodyMorphMenu)
protected cb func OnVoiceOverSwitched(widget: wref<inkWidget>) -> Bool {
  if !this.CPMVoiceSwitchingAllowed() { return wrappedMethod(widget); };
  let controller: wref<characterCreationVoiceOverSwitcher> = widget.GetController() as characterCreationVoiceOverSwitcher;
  let customization: ref<gameuiICharacterCustomizationState> = this.m_characterCustomizationState;
  if !IsDefined(controller) { return false; };
  let male: Bool = controller.IsBrainGenderMale();
  if Equals(male, customization.IsBrainGenderMale()) { return true; };
  this.CPMCaptureVoice();
  let result: Int32 = customization.CPMSetVoiceTone(male);
  Print(s"[CPM] Voice switch in the editor: male=\(male) result=\(result)");
  if result != 0 {
    controller.CPMShowValue(customization.IsBrainGenderMale());
    return false;
  };
  this.GetCharacterCustomizationSystem().TriggerVoiceToneSample();
  return true;
}

@wrapMethod(characterCreationBodyMorphMenu)
public final func ConfirmBackConfirmation() -> Void {
  this.CPMRestoreVoice();
  wrappedMethod();
}

@wrapMethod(characterCreationBodyMorphMenu)
protected cb func OnReFinalizeComplete(evt: ref<gameuiCharacterCustomizationSystem_OnReFinalizeStateCompleteEvent>) -> Bool {
  if this.cpmVoiceCaptured { this.cpmVoiceConfirmed = true; };
  return wrappedMethod(evt);
}

@wrapMethod(characterCreationBodyMorphMenu)
public final func ConfirmCustomizedCharacter() -> Void {
  if this.cpmVoiceCaptured && this.m_updatingFinalizedState { this.cpmVoiceConfirmed = true; };
  wrappedMethod();
}

@wrapMethod(characterCreationBodyMorphMenu)
protected cb func OnCancelFinalizedStateUpdate(evt: ref<gameuiCharacterCustomizationSystem_OnCancelFinalizedStateUpdateEvent>) -> Bool {
  this.CPMRestoreVoice();
  return wrappedMethod(evt);
}
