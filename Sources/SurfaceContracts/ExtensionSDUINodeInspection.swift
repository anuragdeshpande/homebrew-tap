import Foundation

public extension ExtensionSDUINode {
    var nodeTypeName: String {
        switch self {
        case .text: return "text"
        case .button: return "button"
        case .image: return "image"
        case .container: return "container"
        case .slider: return "slider"
        case .form: return "form"
        case .waveform: return "waveform"
        case .section: return "section"
        case .extensionHeader: return "extension_header"
        case .disclosureGroup: return "disclosure_group"
        case .callout: return "callout"
        case .divider: return "divider"
        case .spacer: return "spacer"
        case .badge: return "badge"
        case .infoPopover: return "info_popover"
        case .ratingScale: return "rating_scale"
        case .metricRow: return "metric_row"
        case .listRow: return "list_row"
        case .photoGrid: return "photo_grid"
        case .toggle: return "toggle"
        case .segmentedControl: return "segmented_control"
        case .picker: return "picker"
        case .stepper: return "stepper"
        case .labeledSlider: return "labeled_slider"
        case .textInput: return "text_input"
        case .shortcutRecorder: return "shortcut_recorder"
        case .chipSelector: return "chip_selector"
        case .colorPicker: return "color_picker"
        case .filePicker: return "file_picker"
        case .buttonGroup: return "button_group"
        case .progress: return "progress"
        case .logViewer: return "log_viewer"
        case .timelineList: return "timeline_list"
        case .testReportView: return "test_report_view"
        case .scrollContainer: return "scroll_container"
        case .dockSurfaceLayout: return "dock_surface_layout"
        case .summaryStrip: return "summary_strip"
        case .navigationLink: return "navigation_link"
        case .livingQr: return "living_qr"
        case .aiModelCard: return "ai_model_card"
        case .aiProviderPicker: return "ai_provider_picker"
        case .calendarBadge: return "calendar_badge"
        case .calendarEventBanner: return "calendar_event_banner"
        case .calendarMonthAgenda: return "calendar_month_agenda"
        case .toolBar: return "tool_bar"
        case .liveTimer: return "live_timer"
        case .toolBarComposer: return "tool_bar_composer"
        case .waveformTile: return "waveform_tile"
        case .mediaPlayer: return "media_player"
        case .fileBrowser: return "file_browser"
        case .phoneControlCenter: return "phone_control_center"
        case .interactiveKeyMap: return "interactive_key_map"
        case .surfaceAppearance: return "surface_appearance"
        case .credentialPicker: return "credential_picker"
        case .visualizerGlobalWarning: return "visualizer_global_warning"
        case .miniIconGrid: return "mini_icon_grid"
        case .folderGrid: return "folder_grid"
        case .metricSparkline: return "metric_sparkline"
        case .zoneGrid: return "zone_grid"
        case .iconPicker: return "icon_picker"
        }
    }

    var directChildNodes: [ExtensionSDUINode] {
        switch self {
        case .container(_, _, _, _, let children),
             .section(_, _, _, _, let children),
             .disclosureGroup(_, _, _, _, _, _, _, _, _, _, let children),
             .scrollContainer(_, _, let children):
            return children
        case .dockSurfaceLayout(_, let header, let compactHeader, let body, let subNavigation, let navigation, _, _):
            return [header, compactHeader].compactMap { $0 } + body + [subNavigation, navigation].compactMap { $0 }
        case .infoPopover(_, _, _, _, let content):
            return content
        case .metricRow(_, _, _, _, _, _, let trailingNodes):
            return trailingNodes
        case .listRow(_, _, _, _, _, let leading, let trailing, _, _):
            return leading + trailing
        case .navigationLink(_, _, _, _, _, _, _, let destinationNodes, _, _, _, _):
            return destinationNodes
        case .segmentedControl(_, _, _, _, let options, _, _, _, _):
            return options.flatMap { $0.popoverNodes ?? [] }
        case .timelineList(_, let items):
            return items.flatMap(\.children)
        case .interactiveKeyMap(_, let payload):
            return payload.controls.flatMap { ($0.popoverTabs ?? []).flatMap(\.nodes) }
        default:
            return []
        }
    }

    var allDescendantsCount: Int {
        var count = 1
        for child in directChildNodes {
            count += child.allDescendantsCount
        }
        return count
    }

    func collectNodeTypes() -> [String] {
        var types = [nodeTypeName]
        for child in directChildNodes {
            types.append(contentsOf: child.collectNodeTypes())
        }
        return types
    }

    func collectSectionTitles() -> [String] {
        var titles: [String] = []
        if case .section(_, let title, _, _, _) = self, let title, !title.isEmpty {
            titles.append(title)
        }
        for child in directChildNodes {
            titles.append(contentsOf: child.collectSectionTitles())
        }
        return titles
    }

    var actionIdentifier: String? {
        switch self {
        case .button(_, _, _, let actionId, _, _, _),
             .extensionHeader(_, _, _, _, _, _, let actionId, _, _, _),
             .toggle(_, _, _, _, _, let actionId, _, _),
             .segmentedControl(_, _, _, _, _, let actionId, _, _, _),
             .picker(_, _, _, _, _, _, _, let actionId, _, _),
             .stepper(_, _, _, _, _, _, _, _, _, let actionId, _),
             .labeledSlider(_, _, _, _, _, _, _, _, _, _, let actionId, _, _),
             .textInput(_, _, _, _, _, _, _, let actionId, _, _, _),
             .shortcutRecorder(_, _, _, _, let actionId, _, _, _),
             .chipSelector(_, _, _, _, _, let actionId),
             .colorPicker(_, _, _, let actionId, _),
             .filePicker(_, _, _, _, _, let actionId, _, _),
             .iconPicker(_, _, _, _, _, let actionId, _),
             .aiProviderPicker(_, _, _, _, _, _, _, let actionId):
            return actionId
        case .slider(_, _, _, _, _, let actionId),
             .callout(_, _, _, _, _, _, let actionId),
             .listRow(_, _, _, _, _, _, _, let actionId, _),
             .disclosureGroup(_, _, _, _, _, _, _, _, _, let actionId, _):
            return actionId
        case .form(_, let submitActionId, _, _, _):
            return submitActionId
        case .dockSurfaceLayout(_, _, _, _, _, _, let loadMoreActionId, _):
            return loadMoreActionId
        case .credentialPicker(_, let payload):
            return payload.selectActionId
        case .zoneGrid(_, let spec):
            return spec.actionId
        default:
            return nil
        }
    }

    func findNode(id targetId: String) -> ExtensionSDUINode? {
        if id == targetId { return self }
        for child in directChildNodes {
            if let match = child.findNode(id: targetId) {
                return match
            }
        }
        return nil
    }
}
