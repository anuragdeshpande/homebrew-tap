import Foundation

internal extension ExtensionSDUINode {
    static func decodeHostSlotNode(type: String, id: String, from c: DecodeBox) throws -> ExtensionSDUINode? {
        switch type {
        case "ai_model_card", "aiModelCard":
            let modelId = try c.decode(String.self, forKey: .modelId)
            let title = try c.decodeIfPresent(String.self, forKey: .title)
            let subtitle = try c.decodeIfPresent(String.self, forKey: .subtitle)
            let showDangerZone = try c.decodeIfPresent(Bool.self, forKey: .showDangerZone) ?? true
            let showLogs = try c.decodeIfPresent(Bool.self, forKey: .showLogs) ?? true
            return .aiModelCard(id: id, modelId: modelId, title: title, subtitle: subtitle, showDangerZone: showDangerZone, showLogs: showLogs)

        case "ai_provider_picker", "aiProviderPicker":
            let label = try c.decodeIfPresent(String.self, forKey: .label) ?? "AI Provider"
            let subtitle = try c.decodeIfPresent(String.self, forKey: .subtitle)
            let scope = try c.decodeIfPresent(ExtensionSDUIProviderScope.self, forKey: .scope) ?? .chat
            let selectedProviderId = try c.decodeIfPresent(String.self, forKey: .selectedProviderId)
            let selectedModelId = try c.decodeIfPresent(String.self, forKey: .selectedModelId)
            let allowSystemDefault = try c.decodeIfPresent(Bool.self, forKey: .allowSystemDefault) ?? true
            let actionId = try decodeOptionalString(c, .actionId, .camelActionId) ?? id
            return .aiProviderPicker(id: id, label: label, subtitle: subtitle, scope: scope, selectedProviderId: selectedProviderId, selectedModelId: selectedModelId, allowSystemDefault: allowSystemDefault, actionId: actionId)

        case "calendar_badge", "calendarBadge":
            let payload = try c.decode(ExtensionSDUICalendarBadgePayload.self, forKey: .payload)
            return .calendarBadge(id: id, payload: payload)

        case "calendar_event_banner", "calendarEventBanner":
            let payload = try c.decode(ExtensionSDUICalendarEventBannerPayload.self, forKey: .payload)
            return .calendarEventBanner(id: id, payload: payload)

        case "calendar_month_agenda", "calendarMonthAgenda":
            let payload = try c.decode(ExtensionSDUICalendarMonthAgendaPayload.self, forKey: .payload)
            return .calendarMonthAgenda(id: id, payload: payload)

        case "tool_bar", "toolBar":
            let payload = try c.decode(ExtensionSDUIToolBarPayload.self, forKey: .payload)
            return .toolBar(id: id, payload: payload)

        case "live_timer", "liveTimer":
            let payload = try c.decode(ExtensionSDUILiveTimerPayload.self, forKey: .payload)
            return .liveTimer(id: id, payload: payload)

        case "tool_bar_composer", "toolBarComposer":
            let payload = try c.decode(ExtensionSDUIToolBarComposerPayload.self, forKey: .payload)
            return .toolBarComposer(id: id, payload: payload)

        case "waveform_tile", "waveformTile":
            let payload = try c.decode(ExtensionSDUIWaveformTilePayload.self, forKey: .payload)
            return .waveformTile(id: id, payload: payload)

        case "media_player", "mediaPlayer":
            let payload = try c.decode(ExtensionSDUIMediaPlayerPayload.self, forKey: .payload)
            return .mediaPlayer(id: id, payload: payload)

        case "file_browser", "fileBrowser":
            let payload = try c.decode(ExtensionSDUIFileBrowserPayload.self, forKey: .payload)
            return .fileBrowser(id: id, payload: payload)

        case "phone_control_center", "phoneControlCenter":
            let payload = try c.decode(ExtensionSDUIPhoneControlCenterPayload.self, forKey: .payload)
            return .phoneControlCenter(id: id, payload: payload)

        case "interactive_key_map", "interactiveKeyMap":
            let payload = try c.decode(ExtensionSDUIKeyMapPayload.self, forKey: .payload)
            return .interactiveKeyMap(id: id, payload: payload)

        case "surface_appearance", "surfaceAppearance":
            let surfaceKey = try decodeOptionalString(c, .surfaceKey, .camelSurfaceKey) ?? id
            let surfaceTitle = try decodeOptionalString(c, .surfaceTitle, .camelSurfaceTitle) ?? "Surface"
            let headerTitle = try decodeOptionalString(c, .headerTitle, .camelHeaderTitle)
            return .surfaceAppearance(id: id, surfaceKey: surfaceKey, surfaceTitle: surfaceTitle, headerTitle: headerTitle)

        case "credential_picker", "credentialPicker":
            let payload = try c.decode(ExtensionSDUICredentialPickerPayload.self, forKey: .payload)
            return .credentialPicker(id: id, payload: payload)

        case "visualizer_global_warning", "visualizerGlobalWarning":
            return .visualizerGlobalWarning(id: id)

        case "mini_icon_grid", "miniIconGrid":
            let payload = try c.decode(ExtensionSDUIMiniIconGridPayload.self, forKey: .payload)
            return .miniIconGrid(id: id, payload: payload)

        case "folder_grid", "folderGrid":
            let payload = try c.decode(ExtensionSDUIFolderGridPayload.self, forKey: .payload)
            return .folderGrid(id: id, payload: payload)

        case "metric_sparkline", "metricSparkline":
            let payload = try c.decode(ExtensionSDUIMetricSparklinePayload.self, forKey: .payload)
            return .metricSparkline(id: id, payload: payload)

        case "zone_grid", "zoneGrid":
            let spec = try c.decode(SDUIZoneGridSpec.self, forKey: .payload)
            return .zoneGrid(id: id, spec: spec)

        default:
            return nil
        }
    }
}
