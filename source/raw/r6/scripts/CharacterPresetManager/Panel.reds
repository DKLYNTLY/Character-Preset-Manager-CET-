module CPM
import Codeware.UI.*

public class PanelFrame extends IScriptable {
  private let edges: array<ref<inkRectangle>>;

  public func SetTintColor(color: HDRColor) -> Void {
    let index: Int32 = 0;
    while index < ArraySize(this.edges) {
      this.edges[index].SetTintColor(color);
      index += 1;
    };
  }
  public func SetOpacity(opacity: Float) -> Void {
    let index: Int32 = 0;
    while index < ArraySize(this.edges) {
      this.edges[index].SetOpacity(opacity);
      index += 1;
    };
  }
  public static func Create(parent: ref<inkCompoundWidget>) -> ref<PanelFrame> {
    let frame: ref<PanelFrame> = new PanelFrame();
    let index: Int32 = 0;
    while index < 4 {
      let edge: ref<inkRectangle> = new inkRectangle();
      if index < 2 {
        edge.SetAnchor(index == 0 ? inkEAnchor.TopFillHorizontaly : inkEAnchor.BottomFillHorizontaly);
        edge.SetAnchorPoint(new Vector2(0.0, index == 0 ? 0.0 : 1.0));
        edge.SetHeight(2.0);
      } else {
        edge.SetAnchor(index == 2 ? inkEAnchor.LeftFillVerticaly : inkEAnchor.RightFillVerticaly);
        edge.SetAnchorPoint(new Vector2(index == 2 ? 0.0 : 1.0, 0.0));
        edge.SetWidth(2.0);
      };
      edge.SetInteractive(false);
      edge.Reparent(parent);
      ArrayPush(frame.edges, edge);
      index += 1;
    };
    frame.SetTintColor(HDRColor(1.0, 0.22, 0.20, 1.0));
    frame.SetOpacity(0.55);
    return frame;
  }
}

public class PanelButton extends CustomButton {
  protected let frame: ref<PanelFrame>;
  protected let fill: wref<inkRectangle>;
  protected let style: Int32;
  protected let selected: Bool;

  protected func CreateWidgets() -> Void {
    let root: ref<inkCanvas> = new inkCanvas();
    root.SetSize(270.0, 52.0);
    root.SetInteractive(true);
    root.SetSupportFocus(true);
    let fill: ref<inkRectangle> = new inkRectangle();
    fill.SetAnchor(inkEAnchor.Fill);
    fill.SetTintColor(HDRColor(0.045, 0.008, 0.012, 1.0));
    fill.SetOpacity(0.48);
    fill.Reparent(root);
    let frame: ref<PanelFrame> = PanelFrame.Create(root);
    let label: ref<inkText> = new inkText();
    label.SetAnchor(inkEAnchor.Fill);
    label.SetFontFamily("base\\gameplay\\gui\\fonts\\raj\\raj.inkfontfamily");
    label.SetFontStyle(n"Semi-Bold");
    label.SetFontSize(34);
    label.SetLetterCase(textLetterCase.UpperCase);
    label.SetHorizontalAlignment(textHorizontalAlignment.Center);
    label.SetVerticalAlignment(textVerticalAlignment.Center);
    label.SetTintColor(HDRColor(1.0, 0.24, 0.22, 1.0));
    label.SetText("BUTTON");
    label.Reparent(root);
    this.m_root = root;
    this.m_label = label;
    this.frame = frame;
    this.fill = fill;
    this.SetRootWidget(root);
  }

  protected func ApplyDisabledState() -> Void { this.m_root.SetOpacity(this.m_isDisabled ? 0.45 : 1.0); }
  protected func ApplyHoveredState() -> Void {
    this.frame.SetOpacity(this.m_isHovered && !this.m_isDisabled ? 1.0 : (this.selected ? 0.85 : 0.55));
    this.m_label.SetTintColor(this.m_isHovered || this.selected || this.style == 3
      ? HDRColor(0.22, 0.92, 1.0, 1.0)
      : (this.style == 4 ? HDRColor(1.0, 0.76, 0.20, 1.0) : HDRColor(1.0, 0.24, 0.22, 1.0)));
  }
  protected func ApplyPressedState() -> Void {
    if this.selected {
      this.fill.SetTintColor(HDRColor(0.012, 0.07, 0.08, 1.0));
    } else {
      if this.style == 3 {
        this.fill.SetTintColor(this.m_isPressed ? HDRColor(0.03, 0.16, 0.18, 1.0) : HDRColor(0.015, 0.045, 0.052, 1.0));
      } else {
        this.fill.SetTintColor(this.m_isPressed ? HDRColor(0.26, 0.025, 0.035, 1.0) : HDRColor(0.045, 0.008, 0.012, 1.0));
      };
    };
    this.fill.SetOpacity(this.m_isPressed ? 0.68 : 0.48);
  }
  public func SetSelected(selected: Bool) -> Void {
    this.selected = selected;
    this.frame.SetTintColor(selected ? HDRColor(0.10, 0.72, 0.80, 1.0) : HDRColor(1.0, 0.22, 0.20, 1.0));
    this.frame.SetOpacity(selected ? 0.85 : 0.55);
    this.m_label.SetTintColor(selected ? HDRColor(0.22, 0.92, 1.0, 1.0) : (this.style == 4 ? HDRColor(1.0, 0.76, 0.20, 1.0) : (this.style == 3 ? HDRColor(0.22, 0.92, 1.0, 1.0) : HDRColor(1.0, 0.24, 0.22, 1.0))));
    this.ApplyPressedState();
  }
  public func SetStyle(value: Int32) -> Void {
    this.style = value;
    if value == 4 {
      this.m_label.SetTintColor(HDRColor(1.0, 0.76, 0.20, 1.0));
    } else {
      if value == 3 {
      this.m_label.SetTintColor(HDRColor(0.22, 0.92, 1.0, 1.0));
      } else {
        this.m_label.SetTintColor(HDRColor(1.0, 0.24, 0.22, 1.0));
      };
    };
    this.ApplyPressedState();
  }
  public static func Create(text: String) -> ref<PanelButton> {
    let button: ref<PanelButton> = new PanelButton();
    button.CreateInstance();
    button.SetText(text);
    return button;
  }
}

public class PresetPanel extends inkCustomController {
  private let bridge: wref<NativeBridge>;
  private let trashFollowup: Bool;
  private let search: ref<HubTextInput>;
  private let presetName: ref<HubTextInput>;
  private let statusText: ref<inkText>;
  private let statusRail: ref<inkRectangle>;
  private let selectedInfo: ref<inkText>;
  private let openCETAction: ref<PanelButton>;
  private let randomizeAction: ref<PanelButton>;
  private let randomizeSettingsAction: ref<PanelButton>;
  private let refreshAction: ref<PanelButton>;
  private let locationButton: ref<PanelButton>;
  private let saveAction: ref<PanelButton>;
  private let trashAction: ref<PanelButton>;
  private let updateAction: ref<PanelButton>;
  private let renameAction: ref<PanelButton>;
  private let updateArmed: Bool;
  private let undoAction: ref<PanelButton>;
  private let listButtons: array<ref<PanelButton>>;
  private let actionButtons: array<ref<PanelButton>>;
  private let rowKinds: array<String>;
  private let rowValues: array<String>;
  private let rowLabels: array<String>;
  private let saveLocations: array<String>;
  private let saveLocationLabels: array<String>;
  private let historyIndexes: array<String>;
  private let historyLabels: array<String>;
  private let selectedName: String;
  private let selectedInfoValue: String;
  private let selectedSaveLocation: String;
  private let presetNameValue: String;
  private let overwriteArmed: Bool;
  private let scrollOffset: Int32;
  private let scrollTrack: ref<inkRectangle>;
  private let scrollThumb: ref<inkRectangle>;
  private let scrollDragging: Bool;
  private let scrollGrabY: Float;
  private let listHovered: Bool;
  private let listArea: ref<inkRectangle>;
  private let minimized: Bool;
  private let minimizeAction: ref<PanelButton>;
  private let body: ref<inkCanvas>;
  private let surfaceFill: ref<inkRectangle>;
  private let surfaceBorder: ref<inkCanvas>;
  private let sideRail: ref<inkRectangle>;
  private let listTop: Float;
  private let pickerOpen: Bool;
  private let busy: Bool;
  private let mode: Int32;
  private let recoveryAvailable: Bool;

  protected cb func OnCreate() -> Bool {
    let root: ref<inkCanvas> = new inkCanvas();
    root.SetName(n"CharacterPresetManagerPanel");
    root.SetAnchor(inkEAnchor.TopLeft);
    root.SetAnchorPoint(new Vector2(0.0, 0.0));
    root.SetMargin(new inkMargin(32.0, 220.0, 0.0, 0.0));
    root.SetSize(730.0, 1560.0);
    root.SetInteractive(true);
    root.SetSupportFocus(true);
    this.AddSurface(root, 18.0, -20.0, 688.0, 1580.0);
    this.sideRail = new inkRectangle();
    this.sideRail.SetSize(3.0, 1560.0);
    this.sideRail.SetTintColor(HDRColor(1.0, 0.22, 0.20, 1.0));
    this.sideRail.Reparent(root);
    let title: ref<inkText> = this.MakeText("CHARACTER PRESETS", 46, 34.0, -12.0, 480.0, 58.0);
    title.SetTintColor(HDRColor(0.22, 0.92, 1.0, 1.0));
    title.Reparent(root);
    this.minimizeAction = this.AddAction(root, "MINIMIZE", 534.0, -10.0, n"OnToggleMinimize");
    this.minimizeAction.SetWidth(154.0);

    let body: ref<inkCanvas> = new inkCanvas();
    body.SetAnchor(inkEAnchor.TopLeft);
    body.SetSize(730.0, 1560.0);
    body.Reparent(root);
    this.body = body;
    this.AddDivider(body, 56.0);

    this.search = HubTextInput.Create();
    this.search.SetName(n"PresetSearch");
    this.search.SetDefaultText("SEARCH PRESETS");
    this.search.SetWidth(492.0);
    this.search.SetMaxLength(64);
    this.SetInputTransparency(this.search);
    this.CenterInputText(this.search);
    this.search.GetRootWidget().SetMargin(new inkMargin(34.0, 72.0, 0.0, 0.0));
    this.search.RegisterToCallback(n"OnInput", this, n"OnSearchChanged");
    this.search.Reparent(body, this.GetGameController());
    this.refreshAction = this.AddAction(body, "REFRESH", 534.0, 76.0, n"OnRefresh");
    this.refreshAction.SetWidth(154.0);

    this.listTop = 166.0;
    this.listArea = new inkRectangle();
    this.listArea.SetSize(654.0, 484.0);
    this.listArea.SetMargin(new inkMargin(34.0, this.listTop, 0.0, 0.0));
    this.listArea.SetTintColor(HDRColor(0.0, 0.0, 0.0, 1.0));
    this.listArea.SetOpacity(0.01);
    this.listArea.SetInteractive(true);
    this.listArea.Reparent(body);
    this.listArea.RegisterToCallback(n"OnHoverOver", this, n"OnListHoverOver");
    this.listArea.RegisterToCallback(n"OnHoverOut", this, n"OnListHoverOut");
    let index: Int32 = 0;
    while index < 9 {
      let listButton: ref<PanelButton> = PanelButton.Create("");
      listButton.SetPosition(34.0, this.listTop + Cast<Float>(index) * 54.0);
      listButton.SetWidth(622.0);
      listButton.RegisterToCallback(n"OnBtnClick", this, n"OnListClick");
      listButton.GetRootWidget().RegisterToCallback(n"OnHoverOver", this, n"OnListHoverOver");
      listButton.GetRootWidget().RegisterToCallback(n"OnHoverOut", this, n"OnListHoverOut");
      listButton.Reparent(body, this.GetGameController());
      ArrayPush(this.listButtons, listButton);
      index += 1;
    };
    this.scrollTrack = new inkRectangle();
    this.scrollTrack.SetSize(24.0, 484.0);
    this.scrollTrack.SetMargin(new inkMargin(664.0, this.listTop, 0.0, 0.0));
    this.scrollTrack.SetTintColor(HDRColor(0.22, 0.08, 0.09, 1.0));
    this.scrollTrack.SetInteractive(true);
    this.scrollTrack.SetVisible(false);
    this.scrollTrack.Reparent(body);
    this.scrollThumb = new inkRectangle();
    this.scrollThumb.SetTintColor(HDRColor(0.22, 0.92, 1.0, 1.0));
    this.scrollThumb.SetInteractive(true);
    this.scrollThumb.SetVisible(false);
    this.scrollThumb.Reparent(body);
    this.scrollTrack.RegisterToCallback(n"OnHoverOver", this, n"OnListHoverOver");
    this.scrollTrack.RegisterToCallback(n"OnHoverOut", this, n"OnListHoverOut");
    this.scrollThumb.RegisterToCallback(n"OnHoverOver", this, n"OnListHoverOver");
    this.scrollThumb.RegisterToCallback(n"OnHoverOut", this, n"OnListHoverOut");

    this.selectedInfo = this.MakeText("NO PRESET LOADED", 28, 34.0, 660.0, 654.0, 40.0);
    this.selectedInfo.SetHorizontalAlignment(textHorizontalAlignment.Center);
    this.selectedInfo.SetTintColor(HDRColor(0.22, 0.92, 1.0, 1.0));
    this.selectedInfo.Reparent(body);
    this.statusRail = new inkRectangle();
    this.statusRail.SetSize(5.0, 190.0);
    this.statusRail.SetMargin(new inkMargin(34.0, 708.0, 0.0, 0.0));
    this.statusRail.SetTintColor(HDRColor(0.22, 0.92, 1.0, 1.0));
    this.statusRail.Reparent(body);
    this.statusText = this.MakeText("", 26, 52.0, 704.0, 636.0, 200.0);
    this.statusText.SetWrapping(true, 626.0);
    this.statusText.Reparent(body);
    this.ClearStatus();

    this.AddDivider(body, 914.0);
    this.AddLabel(body, "SAVE YOUR LOOK", 924.0);
    this.presetName = HubTextInput.Create();
    this.presetName.SetName(n"PresetName");
    this.presetName.SetDefaultText("TYPE A PRESET NAME");
    this.presetName.SetWidth(654.0);
    this.presetName.SetMaxLength(64);
    this.SetInputTransparency(this.presetName);
    this.CenterInputText(this.presetName);
    this.presetName.GetRootWidget().SetMargin(new inkMargin(34.0, 962.0, 0.0, 0.0));
    this.presetName.RegisterToCallback(n"OnInput", this, n"OnPresetNameChanged");
    this.presetName.Reparent(body, this.GetGameController());
    this.saveAction = this.AddAction(body, "SAVE PRESET", 34.0, 1054.0, n"OnSave");
    this.saveAction.SetWidth(654.0);
    this.locationButton = this.AddAction(body, "SAVE LOCATION: ALL PRESETS", 34.0, 1114.0, n"OnSaveLocation");
    this.locationButton.SetWidth(654.0);
    this.locationButton.SetStyle(3);

    this.AddDivider(body, 1180.0);
    this.AddLabel(body, "LOADED PRESET", 1190.0);
    this.updateAction = this.AddAction(body, "UPDATE", 34.0, 1228.0, n"OnUpdateSelected");
    this.updateAction.SetWidth(209.0);
    this.renameAction = this.AddAction(body, "RENAME", 256.0, 1228.0, n"OnRenameSelected");
    this.renameAction.SetWidth(210.0);
    this.trashAction = this.AddAction(body, "TRASH", 479.0, 1228.0, n"OnMoveToTrash");
    this.trashAction.SetWidth(209.0);
    this.trashAction.SetStyle(2);
    this.undoAction = this.AddAction(body, "UNDO LAST LOAD", 34.0, 1288.0, n"OnRestorePrevious");
    this.undoAction.SetWidth(654.0);
    this.undoAction.SetStyle(4);

    this.AddDivider(body, 1354.0);
    this.randomizeAction = this.AddAction(body, "RANDOMIZE", 34.0, 1370.0, n"OnRandomizeAppearance");
    this.randomizeAction.SetWidth(323.0);
    this.randomizeAction.SetDisabled(true);
    this.randomizeSettingsAction = this.AddAction(body, "RANDOM SETTINGS", 365.0, 1370.0, n"OnRandomizeSettings");
    this.randomizeSettingsAction.SetWidth(323.0);
    this.randomizeSettingsAction.SetDisabled(true);
    this.openCETAction = this.AddAction(body, "ADVANCED PRESET MANAGER", 34.0, 1430.0, n"OnOpenCET");
    this.openCETAction.SetWidth(654.0);
    this.SetRootWidget(root);
    return true;
  }

  protected cb func OnInitialize() -> Bool {
    this.RegisterToGlobalInputCallback(n"OnPostOnRelease", this, n"OnGlobalRelease");
    this.RegisterToGlobalInputCallback(n"OnPostOnRelative", this, n"OnScrollDrag");
    this.RegisterToGlobalInputCallback(n"OnPostOnPress", this, n"OnScrollPress");
    this.RegisterToGlobalInputCallback(n"OnPostOnAxis", this, n"OnPanelScroll");
    if IsDefined(this.bridge) {
      this.bridge.RegisterPanel(this);
      this.bridge.Request("open", "");
      if !this.bridge.IsLuaReady() { this.SetStatus("Connecting to the preset library.", false); };
    };
    return true;
  }
  protected cb func OnUninitialize() -> Bool {
    this.UnregisterFromGlobalInputCallback(n"OnPostOnRelease", this, n"OnGlobalRelease");
    this.UnregisterFromGlobalInputCallback(n"OnPostOnRelative", this, n"OnScrollDrag");
    this.UnregisterFromGlobalInputCallback(n"OnPostOnPress", this, n"OnScrollPress");
    this.UnregisterFromGlobalInputCallback(n"OnPostOnAxis", this, n"OnPanelScroll");
    if IsDefined(this.bridge) { this.bridge.UnregisterPanel(this); };
    return true;
  }

  private func MakeText(text: String, size: Int32, x: Float, y: Float, width: Float, height: Float) -> ref<inkText> {
    let widget: ref<inkText> = new inkText();
    widget.SetFontFamily("base\\gameplay\\gui\\fonts\\raj\\raj.inkfontfamily");
    widget.SetFontStyle(n"Medium");
    widget.SetFontSize(size);
    widget.SetText(text);
    widget.SetMargin(new inkMargin(x, y, 0.0, 0.0));
    widget.SetSize(width, height);
    widget.SetTintColor(HDRColor(0.882353, 0.913725, 0.901961, 1.0));
    return widget;
  }
  private func SetInputTransparency(input: ref<HubTextInput>) -> Void {
    let root: ref<inkCompoundWidget> = input.GetRootWidget() as inkCompoundWidget;
    if IsDefined(root) {
      let background: ref<inkWidget> = root.GetWidgetByPathName(n"theme/bg");
      if IsDefined(background) { background.SetOpacity(0.0); };
      let fill: ref<inkRectangle> = new inkRectangle();
      fill.SetAnchor(inkEAnchor.Fill);
      fill.SetTintColor(HDRColor(0.045, 0.008, 0.012, 1.0));
      fill.SetOpacity(0.48);
      fill.Reparent(root, 0);
      PanelFrame.Create(root);
    };
  }
  private func CenterInputText(input: ref<HubTextInput>) -> Void {
    let root: ref<inkCompoundWidget> = input.GetRootWidget() as inkCompoundWidget;
    if IsDefined(root) {
      let content: ref<inkWidget> = root.GetWidgetByPathName(n"viewport/content");
      if IsDefined(content) { content.SetHAlign(inkEHorizontalAlign.Center); };
    };
  }
  private func AddDivider(parent: ref<inkCanvas>, y: Float) -> Void {
    let divider: ref<inkRectangle> = new inkRectangle();
    divider.SetSize(654.0, 2.0);
    divider.SetMargin(new inkMargin(34.0, y, 0.0, 0.0));
    divider.SetTintColor(HDRColor(1.0, 0.22, 0.20, 1.0));
    divider.SetOpacity(0.32);
    divider.Reparent(parent);
  }
  private func AddLabel(parent: ref<inkCanvas>, text: String, y: Float) -> Void {
    let label: ref<inkText> = this.MakeText(text, 26, 34.0, y, 654.0, 34.0);
    label.SetTintColor(HDRColor(0.22, 0.92, 1.0, 1.0));
    label.SetOpacity(0.8);
    label.Reparent(parent);
  }
  private func AddSurface(parent: ref<inkCanvas>, x: Float, y: Float, width: Float, height: Float) -> Void {
    let fill: ref<inkRectangle> = new inkRectangle();
    fill.SetSize(width, height);
    fill.SetMargin(new inkMargin(x, y, 0.0, 0.0));
    fill.SetTintColor(HDRColor(0.045, 0.008, 0.012, 1.0));
    fill.SetOpacity(0.48);
    fill.Reparent(parent);
    let border: ref<inkCanvas> = new inkCanvas();
    border.SetSize(width, height);
    border.SetMargin(new inkMargin(x, y, 0.0, 0.0));
    border.Reparent(parent);
    PanelFrame.Create(border);
    this.surfaceFill = fill;
    this.surfaceBorder = border;
  }
  private func AddAction(parent: ref<inkCanvas>, text: String, x: Float, y: Float, callback: CName) -> ref<PanelButton> {
    let button: ref<PanelButton> = PanelButton.Create(text);
    button.SetPosition(x, y);
    button.SetWidth(270.0);
    button.SetStyle(1);
    button.RegisterToCallback(n"OnBtnClick", this, callback);
    button.Reparent(parent, this.GetGameController());
    ArrayPush(this.actionButtons, button);
    return button;
  }
  private func SetStatus(message: String, isError: Bool) -> Void {
    this.statusText.SetVisible(true);
    this.statusRail.SetVisible(true);
    this.statusText.SetText(message);
    this.statusText.SetTintColor(isError ? HDRColor(1.0, 0.32, 0.26, 1.0) : HDRColor(0.94, 0.97, 1.0, 1.0));
    this.statusRail.SetTintColor(isError ? HDRColor(1.0, 0.24, 0.22, 1.0) : HDRColor(0.22, 0.92, 1.0, 1.0));
  }
  private func ClearStatus() -> Void {
    this.statusText.SetVisible(true);
    this.statusRail.SetVisible(true);
    this.statusText.SetText("Click a preset to load it. To save your look, type a name and select Save Preset.");
    this.statusText.SetTintColor(HDRColor(0.94, 0.97, 1.0, 0.7));
    this.statusRail.SetTintColor(HDRColor(0.22, 0.92, 1.0, 0.5));
  }
  private func ReleaseButtonFocus() -> Void {
    this.GetGameController().RequestSetFocus(null);
  }

  protected cb func OnSearchChanged(widget: wref<inkWidget>) -> Bool {
    if this.mode != 0 { return true; };
    this.scrollOffset = 0;
    this.bridge.Request("list", this.search.GetText());
    return true;
  }
  protected cb func OnRefresh(widget: wref<inkWidget>) -> Bool {
    if this.mode != 0 {
      this.mode = 0;
      this.scrollOffset = 0;
      this.UpdateMode();
      this.UpdateRows();
    } else {
      this.bridge.Request("refresh", "");
    };
    this.ReleaseButtonFocus();
    return true;
  }
  protected cb func OnRandomizeAppearance(widget: wref<inkWidget>) -> Bool {
    this.bridge.Request("randomize", "");
    this.ReleaseButtonFocus();
    return true;
  }
  protected cb func OnRandomizeSettings(widget: wref<inkWidget>) -> Bool {
    this.bridge.Request("randomize_settings", "");
    this.ReleaseButtonFocus();
    return true;
  }
  public func UpdateRandomizerAvailability(available: Bool) -> Void {
    this.randomizeAction.SetDisabled(this.busy || !available);
    this.randomizeSettingsAction.SetDisabled(this.busy || !available);
  }

  public func SetTrashFollowup(active: Bool) -> Void {
    this.trashFollowup = active;
    if IsDefined(this.openCETAction) { this.openCETAction.SetStyle(active ? 4 : 1); };
  }

  protected cb func OnOpenCET(widget: wref<inkWidget>) -> Bool {
    this.bridge.Request("open_advanced", "");
    this.ReleaseButtonFocus();
    return true;
  }
  protected cb func OnListClick(target: wref<inkWidget>) -> Bool {
    let index: Int32 = 0;
    while index < ArraySize(this.listButtons) {
      if this.listButtons[index].GetRootWidget() == target {
        let absolute: Int32 = this.scrollOffset + index;
        if this.mode == 1 && absolute < ArraySize(this.saveLocations) {
          this.selectedSaveLocation = this.saveLocations[absolute];
          this.mode = 0;
          this.scrollOffset = 0;
          this.UpdateSaveLocation();
          this.UpdateMode();
          this.UpdateRows();
          this.bridge.Request("save_location", this.selectedSaveLocation);
          this.ReleaseButtonFocus();
          return true;
        };
        if this.mode == 2 && absolute < ArraySize(this.historyIndexes) {
          this.mode = 0;
          this.scrollOffset = 0;
          this.UpdateMode();
          this.UpdateRows();
          this.bridge.Request("restore_history", this.historyIndexes[absolute]);
          this.ReleaseButtonFocus();
          return true;
        };
        if absolute < ArraySize(this.rowKinds) {
          if Equals(this.rowKinds[absolute], "FOLDER") || Equals(this.rowKinds[absolute], "SUBFOLDER") {
            this.bridge.Request("toggle_folder", this.rowValues[absolute]);
            this.ReleaseButtonFocus();
          } else {
            if Equals(this.rowKinds[absolute], "PRESET") {
              let clickedName: String = this.rowValues[absolute];
              this.trashAction.SetText("TRASH");
              this.selectedName = clickedName;
              this.SetStatus(clickedName + " loading started.", false);
              this.UpdateRows();
              this.bridge.Request("select_load", clickedName);
              this.ReleaseButtonFocus();
            };
          };
        };
        return true;
      };
      index += 1;
    };
    return false;
  }
  private func SetOverwriteArmed(armed: Bool) -> Void {
    this.overwriteArmed = armed;
    this.saveAction.SetText(armed ? "CONFIRM OVERWRITE" : "SAVE PRESET");
  }

  protected cb func OnSave(widget: wref<inkWidget>) -> Bool {
    let currentValue = this.presetName.GetText();
    let confirm = this.overwriteArmed && Equals(currentValue, this.presetNameValue);
    this.presetNameValue = currentValue;
    this.bridge.Request(confirm ? "confirm_overwrite" : "save", currentValue);
    this.ReleaseButtonFocus();
    return true;
  }
  protected cb func OnPresetNameChanged(widget: wref<inkWidget>) -> Bool {
    let currentValue: String = this.presetName.GetText();
    if Equals(currentValue, this.presetNameValue) { return true; };
    this.presetNameValue = currentValue;
    this.SetOverwriteArmed(false);
    this.SetUpdateArmed(false);
    this.saveAction.SetStyle(StrLen(currentValue) > 0 ? 4 : 1);
    this.bridge.Request("cancel_save_confirmation", "");
    return true;
  }
  private func SetUpdateArmed(armed: Bool) -> Void {
    this.updateArmed = armed;
    this.updateAction.SetText(armed ? "CONFIRM" : "UPDATE");
    this.updateAction.SetStyle(armed ? 4 : 1);
  }
  protected cb func OnUpdateSelected(widget: wref<inkWidget>) -> Bool {
    this.bridge.Request("update_selected", "");
    this.ReleaseButtonFocus();
    return true;
  }
  protected cb func OnRenameSelected(widget: wref<inkWidget>) -> Bool {
    let newName: String = this.presetName.GetText();
    if StrLen(newName) == 0 {
      this.SetStatus("Type the new name in the preset name box, then select Rename.", false);
    } else {
      this.bridge.Request("rename", newName);
    };
    this.ReleaseButtonFocus();
    return true;
  }
  protected cb func OnMoveToTrash(widget: wref<inkWidget>) -> Bool { this.bridge.Request("delete", ""); this.ReleaseButtonFocus(); return true; }

  protected cb func OnRestorePrevious(widget: wref<inkWidget>) -> Bool {
    this.bridge.Request("restore_previous", "");
    this.ReleaseButtonFocus();
    return true;
  }
  protected cb func OnHistory(widget: wref<inkWidget>) -> Bool {
    if this.mode == 2 {
      this.mode = 0;
      this.scrollOffset = 0;
      this.UpdateMode();
      this.UpdateRows();
    } else {
      this.bridge.Request("history", "");
    };
    this.ReleaseButtonFocus();
    return true;
  }
  private func UpdateActionAvailability() -> Void {
    this.saveAction.SetDisabled(this.busy || this.mode != 0);
    this.trashAction.SetDisabled(this.busy || this.mode != 0 || StrLen(this.selectedName) == 0);
    this.updateAction.SetDisabled(this.busy || this.mode != 0 || StrLen(this.selectedName) == 0);
    this.renameAction.SetDisabled(this.busy || this.mode != 0 || StrLen(this.selectedName) == 0);
    this.undoAction.SetDisabled(this.busy || this.mode != 0 || !this.recoveryAvailable);
    this.refreshAction.SetDisabled(this.busy);
    this.locationButton.SetDisabled(this.busy);
    this.search.GetRootWidget().SetInteractive(!this.busy && this.mode == 0);
    this.presetName.GetRootWidget().SetInteractive(!this.busy && this.mode == 0);
  }
  protected cb func OnSaveLocation(widget: wref<inkWidget>) -> Bool {
    this.mode = this.mode == 1 ? 0 : 1;
    this.scrollOffset = 0;
    this.SetOverwriteArmed(false);
    this.trashAction.SetText("TRASH");
    this.UpdateMode();
    this.UpdateRows();
    this.ReleaseButtonFocus();
    return true;
  }

  protected cb func OnToggleMinimize(widget: wref<inkWidget>) -> Bool {
    this.ApplyMinimized(!this.minimized);
    this.bridge.Request("set_minimized", this.minimized ? "1" : "0");
    this.ReleaseButtonFocus();
    return true;
  }
  private func ApplyMinimized(minimized: Bool) -> Void {
    this.minimized = minimized;
    this.scrollDragging = false;
    let height: Float = minimized ? 60.0 : 1560.0;
    this.body.SetVisible(!minimized);
    this.GetRootWidget().SetSize(730.0, height);
    this.sideRail.SetHeight(height);
    this.surfaceFill.SetHeight(height + 20.0);
    this.surfaceBorder.SetHeight(height + 20.0);
    this.minimizeAction.SetText(minimized ? "SHOW" : "MINIMIZE");
  }

  public func SetColorPickerOpen(open: Bool) -> Void {
    if Equals(this.pickerOpen, open) { return; };
    this.pickerOpen = open;
    this.scrollDragging = false;
    if open { this.ReleaseButtonFocus(); };
    this.GetRootWidget().SetVisible(!open);
  }

  private func ScrollMaximum() -> Int32 {
    let count: Int32 = ArraySize(this.rowKinds);
    if this.mode == 1 { count = ArraySize(this.saveLocations); };
    if this.mode == 2 { count = ArraySize(this.historyIndexes); };
    return Max(0, count - ArraySize(this.listButtons));
  }

  private func ScrollThumbHeight(maximum: Int32) -> Float {
    let rows: Float = Cast<Float>(ArraySize(this.listButtons));
    return MaxF(30.0, 484.0 * rows / (rows + Cast<Float>(maximum)));
  }

  private func SetScrollFromPointer(y: Float) -> Void {
    let maximum = this.ScrollMaximum();
    if maximum <= 0 { return; };
    let travel = 484.0 - this.ScrollThumbHeight(maximum);
    let progress = ClampF((y - this.scrollGrabY) / travel, 0.0, 1.0);
    this.scrollOffset = RoundF(progress * Cast<Float>(maximum));
    this.UpdateRows();
  }

  protected cb func OnScrollPress(evt: ref<inkPointerEvent>) -> Bool {
    let maximum = this.ScrollMaximum();
    if this.pickerOpen || this.busy || this.minimized || maximum <= 0 || !evt.IsAction(n"click") { return false; };
    if !this.IsScrollWidget(evt.GetTarget()) { return false; };
    let point: Vector2 = WidgetUtils.GlobalToLocal(this.scrollTrack, evt.GetScreenSpacePosition());
    let y: Float = point.Y;
    let height = this.ScrollThumbHeight(maximum);
    let top = (484.0 - height) * Cast<Float>(this.scrollOffset) / Cast<Float>(maximum);
    this.scrollGrabY = y >= top && y <= top + height ? y - top : height * 0.5;
    this.scrollDragging = true;
    this.SetScrollFromPointer(y);
    evt.Handle();
    return true;
  }

  protected cb func OnListHoverOver(evt: ref<inkPointerEvent>) -> Bool {
    this.listHovered = true;
    return false;
  }
  protected cb func OnListHoverOut(evt: ref<inkPointerEvent>) -> Bool {
    this.listHovered = false;
    return false;
  }
  private func WheelScroll(evt: ref<inkPointerEvent>, action: CName) -> Bool {
    if this.pickerOpen || this.busy || this.minimized { return false; };
    if !evt.IsAction(action) { return false; };
    if !this.listHovered && !this.IsPanelWidget(evt.GetTarget()) && !this.IsPointerOverPanel(evt) { return false; };
    let amount: Float = evt.GetAxisData();
    if amount == 0.0 { return false; };
    this.ScrollBy(amount > 0.0 ? -3 : 3);
    evt.Handle();
    return true;
  }
  protected cb func OnScrollDrag(evt: ref<inkPointerEvent>) -> Bool {
    if this.WheelScroll(evt, n"mouse_wheel") { return true; };
    if !this.scrollDragging || this.pickerOpen || this.busy { return false; };
    let point: Vector2 = WidgetUtils.GlobalToLocal(this.scrollTrack, evt.GetScreenSpacePosition());
    let y: Float = point.Y;
    this.SetScrollFromPointer(y);
    return true;
  }

  private func IsScrollWidget(widget: wref<inkWidget>) -> Bool {
    return IsDefined(widget) && (widget == this.scrollTrack || widget == this.scrollThumb);
  }
  protected cb func OnPanelScroll(evt: ref<inkPointerEvent>) -> Bool {
    return this.WheelScroll(evt, n"right_stick_y");
  }
  protected cb func OnGlobalRelease(evt: ref<inkPointerEvent>) -> Bool {
    if this.scrollDragging && evt.IsAction(n"click") {
      this.scrollDragging = false;
      evt.Handle();
      return true;
    };
    if this.pickerOpen || this.busy || this.minimized || !this.IsPanelWidget(evt.GetTarget()) { return false; };
    if evt.IsAction(n"navigate_down") {
      this.ScrollBy(1);
      evt.Handle();
      return true;
    };
    if evt.IsAction(n"navigate_up") {
      this.ScrollBy(-1);
      evt.Handle();
      return true;
    };
    return false;
  }
  private func IsPanelWidget(widget: wref<inkWidget>) -> Bool {
    while IsDefined(widget) {
      if widget == this.GetRootWidget() { return true; };
      widget = widget.GetParentWidget();
    };
    return false;
  }
  private func IsPointerOverPanel(evt: ref<inkPointerEvent>) -> Bool {
    let root: ref<inkWidget> = this.GetRootWidget();
    if !IsDefined(root) || !root.IsVisible() { return false; };
    let point: Vector2 = WidgetUtils.GlobalToLocal(root, evt.GetScreenSpacePosition());
    let size: Vector2 = root.GetSize();
    return point.X >= 0.0 && point.Y >= -20.0 && point.X <= size.X && point.Y <= size.Y;
  }
  private func ScrollBy(amount: Int32) -> Void {
    this.scrollOffset = Max(0, Min(this.ScrollMaximum(), this.scrollOffset + amount));
    this.UpdateRows();
  }

  public func OnBusyChanged(isBusy: Bool, message: String, isError: Bool) -> Void {
    this.busy = isBusy;
    let index: Int32 = 0;
    while index < ArraySize(this.actionButtons) {
      this.actionButtons[index].SetDisabled(isBusy);
      index += 1;
    };
    this.minimizeAction.SetDisabled(false);
    this.UpdateRows();
    this.UpdateActionAvailability();
    if StrLen(message) > 0 { this.SetStatus(message, isError); };
  }
  public func OnBridgeResponse(kind: String, payload: String, isBusy: Bool) -> Void {
    this.OnBusyChanged(isBusy, "", false);
    if Equals(kind, "list") { this.ReadPresetList(payload); return; };
    if Equals(kind, "history") { this.ReadHistory(payload); return; };
    if Equals(kind, "confirm_state") {
      if Equals(payload, "SAVE\t0") { this.SetOverwriteArmed(false); this.SetUpdateArmed(false); };
      if Equals(payload, "TRASH\t0") { this.trashAction.SetText("TRASH"); };
      return;
    };
    this.SetStatus(payload, Equals(kind, "error"));
  }
  private func ReadPresetList(payload: String) -> Void {
    ArrayClear(this.rowKinds);
    ArrayClear(this.rowValues);
    ArrayClear(this.rowLabels);
    ArrayClear(this.saveLocations);
    ArrayClear(this.saveLocationLabels);
    let lines: array<String> = StrSplit(payload, "\n", false);
    let index: Int32 = 0;
    while index < ArraySize(lines) {
      let fields: array<String> = StrSplit(lines[index], "\t", true);
      if ArraySize(fields) > 3 && Equals(fields[0], "ROW") {
        ArrayPush(this.rowKinds, fields[1]);
        ArrayPush(this.rowValues, fields[2]);
        ArrayPush(this.rowLabels, fields[3]);
      };
      if ArraySize(fields) > 2 && Equals(fields[0], "LOCATION") {
        ArrayPush(this.saveLocations, fields[1]);
        ArrayPush(this.saveLocationLabels, fields[2]);
      };
      if ArraySize(fields) > 1 && Equals(fields[0], "SELECTED_LOCATION") {
        this.selectedSaveLocation = fields[1];
      };
      if ArraySize(fields) > 2 && Equals(fields[0], "STATUS") {
        if StrLen(fields[2]) > 0 { this.SetStatus(fields[2], Equals(fields[1], "1")); }
        else { this.ClearStatus(); };
      };
      if ArraySize(fields) > 2 && Equals(fields[0], "CONFIRM") {
        if Equals(fields[1], "SAVE") { this.SetOverwriteArmed(Equals(fields[2], "1")); };
        if Equals(fields[1], "UPDATE") { this.SetUpdateArmed(Equals(fields[2], "1")); };
        if Equals(fields[1], "TRASH") { this.trashAction.SetText(Equals(fields[2], "1") && StrLen(this.selectedName) > 0 ? "CONFIRM TRASH" : "TRASH"); };
      };
      if ArraySize(fields) > 7 && Equals(fields[0], "SELECTED") {
        this.selectedName = fields[1];
        if StrLen(this.selectedName) == 0 {
          this.selectedInfoValue = "NO PRESET LOADED";
          this.openCETAction.SetText("ADVANCED PRESET MANAGER");
          this.openCETAction.SetStyle(this.trashFollowup ? 4 : 1);
        } else {
          this.openCETAction.SetText("ADVANCED PRESET MANAGER");
          this.openCETAction.SetStyle(this.trashFollowup ? 4 : 1);
          let selectedLine: String = "LOADED: " + this.selectedName;
          this.selectedInfoValue = StrLen(selectedLine) > 46 ? StrLeft(selectedLine, 43) + "..." : selectedLine;
        };
      };
      if ArraySize(fields) > 2 && Equals(fields[0], "PANEL") && Equals(fields[1], "MINIMIZED") {
        let savedMinimized: Bool = Equals(fields[2], "1");
        if !Equals(savedMinimized, this.minimized) { this.ApplyMinimized(savedMinimized); };
      };
      if ArraySize(fields) > 1 && Equals(fields[0], "RECOVERY") {
        this.recoveryAvailable = Equals(fields[1], "1");
      };
      index += 1;
    };
    this.UpdateSaveLocation();
    this.UpdateMode();
    this.UpdateActionAvailability();
    this.ScrollBy(0);
  }
  private func ReadHistory(payload: String) -> Void {
    ArrayClear(this.historyIndexes);
    ArrayClear(this.historyLabels);
    let lines: array<String> = StrSplit(payload, "\n", false);
    let index: Int32 = 0;
    while index < ArraySize(lines) {
      let fields: array<String> = StrSplit(lines[index], "\t", true);
      if ArraySize(fields) > 4 && Equals(fields[0], "HISTORY") {
        ArrayPush(this.historyIndexes, fields[1]);
        ArrayPush(this.historyLabels, fields[2] + " | " + fields[3] + " OPTIONS | " + fields[4]);
      };
      if ArraySize(fields) > 1 && Equals(fields[0], "EMPTY") {
        this.SetStatus(fields[1], false);
      };
      index += 1;
    };
    this.mode = 2;
    this.scrollOffset = 0;
    this.UpdateMode();
    this.UpdateRows();
  }
  private func UpdateSaveLocation() -> Void {
    let label: String = StrLen(this.selectedSaveLocation) > 0 ? this.selectedSaveLocation : "ALL PRESETS";
    if this.mode != 1 {
      this.locationButton.SetText("SAVE LOCATION: " + (StrLen(label) > 48 ? StrLeft(label, 45) + "..." : label));
    };
  }
  private func UpdateMode() -> Void {
    this.refreshAction.SetText(this.mode == 0 ? "REFRESH" : "BACK");
    if this.mode == 1 {
      this.locationButton.SetText("CANCEL LOCATION PICKER");
      this.selectedInfo.SetText("CHOOSE A SAVE LOCATION");
    } else {
      if this.mode == 2 {
        this.selectedInfo.SetText("RECOVERY HISTORY - NEWEST FIRST");
      } else {
        this.selectedInfo.SetText(this.selectedInfoValue);
      };
      this.UpdateSaveLocation();
    };
    this.UpdateActionAvailability();
  }
  private func UpdateRows() -> Void {
    let count: Int32 = ArraySize(this.rowKinds);
    if this.mode == 1 { count = ArraySize(this.saveLocations); };
    if this.mode == 2 { count = ArraySize(this.historyIndexes); };
    let maximum = this.ScrollMaximum();
    this.scrollOffset = Min(this.scrollOffset, maximum);
    this.scrollTrack.SetVisible(maximum > 0);
    this.scrollThumb.SetVisible(maximum > 0);
    if maximum > 0 {
      let height = this.ScrollThumbHeight(maximum);
      let top = (484.0 - height) * Cast<Float>(this.scrollOffset) / Cast<Float>(maximum);
      this.scrollThumb.SetSize(16.0, height);
      this.scrollThumb.SetMargin(new inkMargin(668.0, this.listTop + top, 0.0, 0.0));
    } else {
      this.scrollDragging = false;
    };
    let index: Int32 = 0;
    while index < ArraySize(this.listButtons) {
      let absolute: Int32 = this.scrollOffset + index;
      let visible: Bool = absolute < count;
      this.listButtons[index].GetRootWidget().SetVisible(visible);
      this.listButtons[index].SetDisabled(this.busy || !visible);
      if visible {
        let label: String;
        let kind: String;
        let value: String;
        if this.mode == 1 {
          label = this.saveLocationLabels[absolute];
          kind = "LOCATION";
          value = this.saveLocations[absolute];
        } else {
          if this.mode == 2 {
            label = this.historyLabels[absolute];
            kind = "HISTORY";
            value = this.historyIndexes[absolute];
          } else {
            label = this.rowLabels[absolute];
            kind = this.rowKinds[absolute];
            value = this.rowValues[absolute];
          };
        };
        this.listButtons[index].SetText(StrLen(label) > 50 ? StrLeft(label, 47) + "..." : label);
        this.listButtons[index].SetStyle(Equals(kind, "SUBFOLDER") ? 4 : (Equals(kind, "FOLDER") || Equals(kind, "HEADING") || Equals(kind, "LOCATION") || Equals(kind, "HISTORY") ? 3 : 0));
        this.listButtons[index].SetSelected((Equals(kind, "PRESET") && Equals(value, this.selectedName)) || (Equals(kind, "LOCATION") && Equals(value, this.selectedSaveLocation)));
      };
      index += 1;
    };
  }

  public static func Create(bridge: ref<NativeBridge>) -> ref<PresetPanel> {
    let panel: ref<PresetPanel> = new PresetPanel();
    panel.bridge = bridge;
    panel.CreateInstance();
    return panel;
  }
  public func Detach() -> Void {
    if IsDefined(this.bridge) { this.bridge.UnregisterPanel(this); };
    let root: ref<inkWidget> = this.GetRootWidget();
    let parent: ref<inkCompoundWidget> = root.GetParentWidget() as inkCompoundWidget;
    if IsDefined(parent) { parent.RemoveChild(root); };
  }
}

@addField(characterCreationBodyMorphMenu)
private let cpmPresetPanel: ref<PresetPanel>;

@addMethod(characterCreationBodyMorphMenu)
public func CPMGetNativeBridge() -> ref<NativeBridge> {
  return GameInstance.GetScriptableSystemsContainer(GetGameInstance()).Get(n"CPM.NativeBridge") as NativeBridge;
}

@wrapMethod(characterCreationBodyMorphMenu)
protected cb func OnInitialize() -> Bool {
  wrappedMethod();
  this.CPMInitializePresetPanel();
}

@addMethod(characterCreationBodyMorphMenu)
private func CPMInitializePresetPanel() -> Void {
  let bridge: ref<NativeBridge> = this.CPMGetNativeBridge();
  if IsDefined(bridge) {
    this.cpmPresetPanel = PresetPanel.Create(bridge);
    this.cpmPresetPanel.Reparent(this.GetRootCompoundWidget(), this);
    let settings: ref<inkWidget> = inkWidgetRef.Get(this.m_randomizationSettingsWidget);
    if IsDefined(settings) {
      settings.Reparent(this.GetRootCompoundWidget());
      settings.SetTranslation(new Vector2(0.0, 0.0));
      settings.SetAnchor(inkEAnchor.TopLeft);
      settings.SetAnchorPoint(new Vector2(0.0, 0.0));
      settings.SetMargin(new inkMargin(772.0, 220.0, 0.0, 0.0));
    };
    inkWidgetRef.SetVisible(this.m_presetsLabel, false);
    inkWidgetRef.SetVisible(this.m_preset1, false);
    inkWidgetRef.SetVisible(this.m_preset2, false);
    inkWidgetRef.SetVisible(this.m_preset3, false);
    inkWidgetRef.SetVisible(this.m_preset1Group, false);
    inkWidgetRef.SetVisible(this.m_preset2Group, false);
    inkWidgetRef.SetVisible(this.m_preset3Group, false);
    inkWidgetRef.SetInteractive(this.m_preset1, false);
    inkWidgetRef.SetInteractive(this.m_preset2, false);
    inkWidgetRef.SetInteractive(this.m_preset3, false);
  };
}

@wrapMethod(characterCreationBodyMorphMenu)
protected cb func OnUninitialize() -> Bool {
  this.CPMTeardownPresetPanel();
  wrappedMethod();
}

@addMethod(characterCreationBodyMorphMenu)
private func CPMTeardownPresetPanel() -> Void {
  if IsDefined(this.cpmPresetPanel) {
    this.cpmPresetPanel.Detach();
    this.cpmPresetPanel = null;
  };
}

@addMethod(characterCreationBodyMorphMenu)
public func CPMCanRandomize() -> Bool {
  let bridge: ref<NativeBridge> = this.CPMGetNativeBridge();
  return IsDefined(bridge) && !bridge.IsBusy() && !this.m_inputDisabled
    && this.m_introComplete && Equals(this.m_busySwitchingAppearance, BusySwitchingReason.AVAILABLE)
    && IsDefined(this.m_randomizationSettingsController)
    && IsDefined(inkWidgetRef.Get(this.m_randomizationSettingsWidget))
    && !inkWidgetRef.IsVisible(this.m_backConfirmation)
    && !inkWidgetRef.IsVisible(this.m_colorPicker);
}

@addMethod(characterCreationBodyMorphMenu)
public func CPMRandomize() -> Bool {
  if !this.CPMCanRandomize() { return false; };
  this.GetCharacterCustomizationSystem().RandomizeOptions(this.m_randomizationSettingsController.GetRandomizerData());
  this.GetTelemetrySystem().LogInitialChoicePresetSelected(n"random");
  inkWidgetRef.SetState(this.m_randomize, n"Disabled");
  this.m_busySwitchingAppearance = BusySwitchingReason.RANDOMIZING;
  return true;
}

@addMethod(characterCreationBodyMorphMenu)
public func CPMRandomizeSettings() -> Bool {
  if !this.CPMCanRandomize() { return false; };
  let visible: Bool = !inkWidgetRef.IsVisible(this.m_randomizationSettingsWidget);
  inkWidgetRef.SetVisible(this.m_randomizationSettingsWidget, visible);
  if visible { this.ClearRandomizerNavOverride(); }
  else { this.ResetRandomizerNavOverride(); };
  this.DisablePresetsBelowRandomizerSettings(visible);
  this.CPMUpdateRandomizerControls();
  return true;
}

@addMethod(characterCreationBodyMorphMenu)
public func CPMUpdateRandomizerControls() -> Void {
  let bridge: ref<NativeBridge> = this.CPMGetNativeBridge();
  let ready: Bool = IsDefined(this.cpmPresetPanel) && IsDefined(bridge) && bridge.IsLuaReady()
    && IsDefined(this.m_randomizationSettingsController)
    && IsDefined(inkWidgetRef.Get(this.m_randomizationSettingsWidget));
  inkWidgetRef.SetVisible(this.m_randomizeGroup, !ready);
  inkWidgetRef.SetVisible(this.m_randomize, !ready);
  inkWidgetRef.SetVisible(this.m_randomizationSettingsButton, !ready);
  inkWidgetRef.SetInteractive(this.m_randomize, !ready && !this.m_inputDisabled);
  inkWidgetRef.SetInteractive(this.m_randomizationSettingsButton, !ready && !this.m_inputDisabled);
  if IsDefined(this.m_randomizationNavController) { this.m_randomizationNavController.SetNavigable(!ready); };
  if IsDefined(this.m_randomizationSettingsNavController) { this.m_randomizationSettingsNavController.SetNavigable(!ready); };
  if IsDefined(this.cpmPresetPanel) { this.cpmPresetPanel.UpdateRandomizerAvailability(ready && this.CPMCanRandomize()); };
}

@wrapMethod(characterCreationBodyMorphMenu)
protected cb func OnRandomize(e: ref<inkPointerEvent>) -> Bool {
  let bridge: ref<NativeBridge> = this.CPMGetNativeBridge();
  if IsDefined(bridge) && bridge.IsBusy() { return false; };
  return wrappedMethod(e);
}

@wrapMethod(characterCreationBodyMorphMenu)
protected cb func OnButtonRelease(evt: ref<inkPointerEvent>) -> Bool {
  if IsDefined(this.cpmPresetPanel) && !evt.IsHandled() && evt.IsAction(n"back")
      && !inkWidgetRef.IsVisible(this.m_colorPicker)
      && inkWidgetRef.IsVisible(this.m_randomizationSettingsWidget) {
    this.CPMRandomizeSettings();
    evt.Handle();
    return true;
  };
  let result: Bool = wrappedMethod(evt);
  this.CPMSyncColorPicker();
  return result;
}

// Re-show the preset panel if the game closed the color picker without HideColorPicker.
@addMethod(characterCreationBodyMorphMenu)
private func CPMSyncColorPicker() -> Void {
  if IsDefined(this.cpmPresetPanel) {
    this.cpmPresetPanel.SetColorPickerOpen(inkWidgetRef.IsVisible(this.m_colorPicker));
  };
}

@wrapMethod(characterCreationBodyMorphMenu)
protected cb func OnColorPickerTriggered(widget: wref<inkWidget>) -> Bool {
  let result = wrappedMethod(widget);
  this.CPMSyncColorPicker();
  return result;
}

@wrapMethod(characterCreationBodyMorphMenu)
public final func HideColorPicker(index: Int32) -> Void {
  wrappedMethod(index);
  this.CPMSyncColorPicker();
}

@addMethod(characterCreationBodyMorphMenu)
public func CPMRandomizerLocksForTrace() -> String {
  if !IsDefined(this.m_randomizationSettingsController) { return "category=unknown locked=unknown"; };
  let data: ref<gameuiCharacterRandomizationParametersData> = this.m_randomizationSettingsController.GetRandomizerData();
  if !IsDefined(data) { return "category=unknown locked=unknown"; };
  let categories: ref<CharacterRandomizationCategoriesList_Record> = TweakDBInterface.GetCharacterRandomizationCategoriesListRecord(t"CharacterRandomization.CharacterRandomizationCategories");
  if !IsDefined(categories) { return "category=unknown locked=unknown"; };
  let result: String = "";
  let index: Int32 = 0;
  let category: ref<CharacterRandomizationCategoryUI_Record>;
  while index < categories.GetListCount() && index < 32 {
    category = categories.GetListItem(index);
    if IsDefined(category) && IsDefined(category.CategoryType()) {
      result += "category=" + EnumValueToString("gamedataCharacterRandomizationCategory", Cast<Int64>(EnumInt(category.CategoryType().Type()))) + " locked=" + ToString(data.IsCategoryLocked(category.CategoryType().Type())) + "; ";
    };
    index += 1;
  };
  return result;
}
