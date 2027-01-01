import Foundation

public indirect enum ExtensionSDUINode: Equatable, Identifiable, Sendable {
    // Existing primitives (associated value signatures preserved for backward compatibility)
    case text(id: String, content: String, style: ExtensionSDUITextStyle, bold: Bool)
    case button(id: String, title: String?, icon: String?, actionId: String, style: ExtensionSDUIButtonStyle, tooltip: String? = nil, tone: ExtensionSDUITone? = nil)
    case image(id: String, source: ExtensionSDUIImageSource, width: Double?, height: Double?, cornerRadius: Double)
    case container(id: String, axis: ExtensionSDUIAxis, alignment: ExtensionSDUIAlignment, spacing: Double, children: [ExtensionSDUINode])
    case slider(id: String, value: Double, min: Double, max: Double, step: Double?, actionId: String?)
    case form(id: String, submitActionId: String, submitButtonTitle: String, fields: [ExtensionSDUIFormField], submitShortcut: String? = nil)
    case waveform(
        id: String,
        bars: [Double],
        colorMode: ExtensionSDUIWaveformColorMode,
        barWidth: Double? = nil,
        barSpacing: Double,
        cornerRadius: Double,
        animated: Bool
    )

    // Layout & Structural primitives
    case section(id: String, title: String?, subtitle: String?, footer: String?, children: [ExtensionSDUINode])
    case extensionHeader(
        id: String,
        title: String,
        subtitle: String,
        iconName: String,
        tintColor: String,
        isEnabled: Bool,
        actionId: String,
        requiredPermissions: [ExtensionSDUIPermissionItem],
        statusText: String? = nil,
        statusTone: ExtensionSDUITone? = nil
    )
    case disclosureGroup(
        id: String,
        title: String,
        subtitle: String?,
        icon: String?,
        tintColor: String?,
        badgeText: String?,
        isExpanded: Bool,
        toggleValue: Bool?,
        toggleActionId: String?,
        actionId: String?,
        children: [ExtensionSDUINode]
    )
    case callout(
        id: String,
        title: String?,
        message: String,
        icon: String?,
        tone: ExtensionSDUITone,
        actionTitle: String?,
        actionId: String?
    )
    case divider(id: String, style: ExtensionSDUIDividerStyle)
    case spacer(id: String, minLength: Double?)

    // Display primitives
    case badge(id: String, label: String, icon: String?, tone: ExtensionSDUITone)
    case infoPopover(id: String, title: String?, message: String?, icon: String?, content: [ExtensionSDUINode])
    case ratingScale(
        id: String,
        label: String?,
        value: Int,
        maxValue: Int,
        filledSymbol: String,
        emptySymbol: String,
        tone: ExtensionSDUITone
    )
    case metricRow(
        id: String,
        label: String,
        valueText: String?,
        badgeText: String?,
        icon: String?,
        tone: ExtensionSDUITone?,
        trailingNodes: [ExtensionSDUINode]
    )
    case listRow(
        id: String,
        title: String,
        subtitle: String?,
        icon: String?,
        tintColor: String?,
        leading: [ExtensionSDUINode],
        trailing: [ExtensionSDUINode],
        actionId: String?,
        hoverActions: [ExtensionSDUIButtonItem] = []
    )
    case photoGrid(
        id: String,
        columns: Int,
        spacing: Double,
        tileHeight: Double,
        items: [ExtensionSDUIPhotoGridItem]
    )

    // Immediate interactive controls
    case toggle(
        id: String,
        label: String,
        subtitle: String?,
        icon: String?,
        isOn: Bool,
        actionId: String,
        infoText: String?,
        isDisabled: Bool
    )
    case segmentedControl(
        id: String,
        label: String?,
        subtitle: String?,
        selectedId: String,
        options: [ExtensionSDUISegmentedOption],
        actionId: String,
        infoText: String?,
        isDisabled: Bool,
        compactLabels: Bool = false
    )
    case picker(
        id: String,
        label: String,
        subtitle: String?,
        icon: String?,
        selectedId: String,
        options: [ExtensionSDUIPickerOption],
        pickerStyle: ExtensionSDUIPickerStyle,
        actionId: String,
        infoText: String?,
        isDisabled: Bool
    )
    case stepper(
        id: String,
        label: String,
        subtitle: String?,
        value: Double,
        min: Double,
        max: Double,
        step: Double,
        unit: String?,
        precision: Int,
        actionId: String,
        isDisabled: Bool
    )
    case labeledSlider(
        id: String,
        label: String,
        subtitle: String?,
        icon: String?,
        value: Double,
        min: Double,
        max: Double,
        step: Double?,
        unit: String?,
        precision: Int,
        actionId: String,
        infoText: String?,
        isDisabled: Bool
    )
    case textInput(
        id: String,
        label: String?,
        subtitle: String?,
        text: String,
        placeholder: String?,
        multiline: Bool,
        minLines: Int,
        actionId: String,
        triggerOnChange: Bool,
        isDisabled: Bool,
        isSecure: Bool = false
    )
    case shortcutRecorder(
        id: String,
        label: String,
        subtitle: String?,
        shortcut: ExtensionSDUIShortcutValue?,
        actionId: String,
        allowDoubleTap: Bool,
        allowClear: Bool,
        infoText: String?
    )
    case chipSelector(
        id: String,
        label: String?,
        options: [ExtensionSDUIChipOption],
        selectedIds: [String],
        multiSelect: Bool,
        actionId: String
    )
    case colorPicker(id: String, label: String, hexColor: String, actionId: String, supportsOpacity: Bool)
    case filePicker(
        id: String,
        label: String,
        subtitle: String?,
        path: String?,
        placeholder: String?,
        actionId: String,
        allowedExtensions: [String],
        selectDirectories: Bool
    )
    case buttonGroup(
        id: String,
        buttons: [ExtensionSDUIButtonItem],
        spacing: Double,
        alignment: ExtensionSDUIAlignment
    )
    case progress(id: String, label: String?, value: Double?, total: Double?, subtitle: String?, tone: ExtensionSDUITone)
    case logViewer(
        id: String,
        title: String?,
        lines: [String],
        maxHeight: Double,
        monospaced: Bool,
        ansiColors: Bool = true,
        showLineNumbers: Bool = false,
        searchable: Bool = false
    )
    case timelineList(id: String, items: [ExtensionSDUITimelineItem])
    case testReportView(id: String, payload: ExtensionSDUITestReportPayload)
    case scrollContainer(id: String, maxHeight: Double?, children: [ExtensionSDUINode])
    case dockSurfaceLayout(
        id: String,
        header: ExtensionSDUINode?,
        compactHeader: ExtensionSDUINode?,
        body: [ExtensionSDUINode],
        subNavigation: ExtensionSDUINode?,
        navigation: ExtensionSDUINode?,
        loadMoreActionId: String? = nil,
        defaultHeaderCondensed: Bool = false
    )
    case summaryStrip(id: String, items: [ExtensionSDUISummaryCellItem])
    case navigationLink(
        id: String,
        title: String,
        subtitle: String?,
        icon: String?,
        tintColor: String?,
        badgeText: String?,
        destinationTitle: String,
        destinationNodes: [ExtensionSDUINode],
        toggleValue: Bool? = nil,
        toggleActionId: String? = nil,
        badgeIcon: String? = nil,
        badgeTone: ExtensionSDUITone? = nil
    )
    case livingQr(
        id: String,
        payload: String,
        theme: ExtensionSDUILivingQRTheme = .cherryBlossom,
        caption: String? = nil,
        fallbackCode: String? = nil,
        defaultExpanded: Bool = false
    )

    // Declarative host-bound slots (rendered natively by Core)
    case aiModelCard(id: String, modelId: String, title: String?, subtitle: String?, showDangerZone: Bool, showLogs: Bool)
    case aiProviderPicker(
        id: String,
        label: String,
        subtitle: String?,
        scope: ExtensionSDUIProviderScope,
        selectedProviderId: String?,
        selectedModelId: String?,
        allowSystemDefault: Bool,
        actionId: String
    )
    case calendarBadge(id: String, payload: ExtensionSDUICalendarBadgePayload)
    case calendarEventBanner(id: String, payload: ExtensionSDUICalendarEventBannerPayload)
    case calendarMonthAgenda(id: String, payload: ExtensionSDUICalendarMonthAgendaPayload)
    case toolBar(id: String, payload: ExtensionSDUIToolBarPayload)
    case liveTimer(id: String, payload: ExtensionSDUILiveTimerPayload)
    case toolBarComposer(id: String, payload: ExtensionSDUIToolBarComposerPayload)
    case waveformTile(id: String, payload: ExtensionSDUIWaveformTilePayload)
    case mediaPlayer(id: String, payload: ExtensionSDUIMediaPlayerPayload)
    case fileBrowser(id: String, payload: ExtensionSDUIFileBrowserPayload)
    case phoneControlCenter(id: String, payload: ExtensionSDUIPhoneControlCenterPayload)
    case interactiveKeyMap(id: String, payload: ExtensionSDUIKeyMapPayload)
    case surfaceAppearance(id: String, surfaceKey: String, surfaceTitle: String, headerTitle: String?)
    case credentialPicker(id: String, payload: ExtensionSDUICredentialPickerPayload)
    case visualizerGlobalWarning(id: String)
    case miniIconGrid(id: String, payload: ExtensionSDUIMiniIconGridPayload)
    case folderGrid(id: String, payload: ExtensionSDUIFolderGridPayload)
    case metricSparkline(id: String, payload: ExtensionSDUIMetricSparklinePayload)
    case zoneGrid(id: String, spec: SDUIZoneGridSpec)
    case iconPicker(
        id: String,
        label: String,
        subtitle: String?,
        selectedIcon: String?,
        placeholder: String?,
        actionId: String,
        isDisabled: Bool = false
    )

    public var id: String {
        switch self {
        case .text(let id, _, _, _): return id
        case .button(let id, _, _, _, _, _, _): return id
        case .image(let id, _, _, _, _): return id
        case .container(let id, _, _, _, _): return id
        case .slider(let id, _, _, _, _, _): return id
        case .form(let id, _, _, _, _): return id
        case .waveform(let id, _, _, _, _, _, _): return id
        case .section(let id, _, _, _, _): return id
        case .extensionHeader(let id, _, _, _, _, _, _, _, _, _): return id
        case .disclosureGroup(let id, _, _, _, _, _, _, _, _, _, _): return id
        case .callout(let id, _, _, _, _, _, _): return id
        case .divider(let id, _): return id
        case .spacer(let id, _): return id
        case .badge(let id, _, _, _): return id
        case .infoPopover(let id, _, _, _, _): return id
        case .ratingScale(let id, _, _, _, _, _, _): return id
        case .metricRow(let id, _, _, _, _, _, _): return id
        case .listRow(let id, _, _, _, _, _, _, _, _): return id
        case .photoGrid(let id, _, _, _, _): return id
        case .toggle(let id, _, _, _, _, _, _, _): return id
        case .segmentedControl(let id, _, _, _, _, _, _, _, _): return id
        case .picker(let id, _, _, _, _, _, _, _, _, _): return id
        case .stepper(let id, _, _, _, _, _, _, _, _, _, _): return id
        case .labeledSlider(let id, _, _, _, _, _, _, _, _, _, _, _, _): return id
        case .textInput(let id, _, _, _, _, _, _, _, _, _, _): return id
        case .shortcutRecorder(let id, _, _, _, _, _, _, _): return id
        case .chipSelector(let id, _, _, _, _, _): return id
        case .colorPicker(let id, _, _, _, _): return id
        case .filePicker(let id, _, _, _, _, _, _, _): return id
        case .buttonGroup(let id, _, _, _): return id
        case .progress(let id, _, _, _, _, _): return id
        case .logViewer(let id, _, _, _, _, _, _, _): return id
        case .timelineList(let id, _): return id
        case .testReportView(let id, _): return id
        case .scrollContainer(let id, _, _): return id
        case .dockSurfaceLayout(let id, _, _, _, _, _, _, _): return id
        case .summaryStrip(let id, _): return id
        case .navigationLink(let id, _, _, _, _, _, _, _, _, _, _, _): return id
        case .livingQr(let id, _, _, _, _, _): return id
        case .aiModelCard(let id, _, _, _, _, _): return id
        case .aiProviderPicker(let id, _, _, _, _, _, _, _): return id
        case .calendarBadge(let id, _): return id
        case .calendarEventBanner(let id, _): return id
        case .calendarMonthAgenda(let id, _): return id
        case .toolBar(let id, _): return id
        case .liveTimer(let id, _): return id
        case .toolBarComposer(let id, _): return id
        case .waveformTile(let id, _): return id
        case .mediaPlayer(let id, _): return id
        case .fileBrowser(let id, _): return id
        case .phoneControlCenter(let id, _): return id
        case .interactiveKeyMap(let id, _): return id
        case .surfaceAppearance(let id, _, _, _): return id
        case .credentialPicker(let id, _): return id
        case .visualizerGlobalWarning(let id): return id
        case .miniIconGrid(let id, _): return id
        case .folderGrid(let id, _): return id
        case .metricSparkline(let id, _): return id
        case .zoneGrid(let id, _): return id
        case .iconPicker(let id, _, _, _, _, _, _): return id
        }
    }
}
