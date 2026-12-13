import Foundation

internal extension ExtensionSDUINode {
    static func decodeControlNode(type: String, id: String, from c: DecodeBox) throws -> ExtensionSDUINode? {
        switch type {
        case "toggle":
            let label = try c.decodeIfPresent(String.self, forKey: .label) ?? ""
            let subtitle = try c.decodeIfPresent(String.self, forKey: .subtitle)
            let icon = try c.decodeIfPresent(String.self, forKey: .icon)
            let isOn = try decodeBool(c, .isOn, .camelIsOn, default: false)
            let actionId = try decodeOptionalString(c, .actionId, .camelActionId) ?? id
            let infoText = try decodeOptionalString(c, .infoText, .camelInfoText)
            let isDisabled = try decodeBool(c, .isDisabled, .camelIsDisabled, default: false)
            return .toggle(id: id, label: label, subtitle: subtitle, icon: icon, isOn: isOn, actionId: actionId, infoText: infoText, isDisabled: isDisabled)

        case "segmented_control", "segmentedControl":
            let label = try c.decodeIfPresent(String.self, forKey: .label)
            let subtitle = try c.decodeIfPresent(String.self, forKey: .subtitle)
            let selectedId = try decodeOptionalString(c, .selectedId, .camelSelectedId) ?? ""
            let options = try c.decodeIfPresent([ExtensionSDUISegmentedOption].self, forKey: .options) ?? []
            let actionId = try decodeOptionalString(c, .actionId, .camelActionId) ?? id
            let infoText = try decodeOptionalString(c, .infoText, .camelInfoText)
            let isDisabled = try decodeBool(c, .isDisabled, .camelIsDisabled, default: false)
            let compactLabels = try decodeBool(c, .compactLabels, .camelCompactLabels, default: false)
            return .segmentedControl(id: id, label: label, subtitle: subtitle, selectedId: selectedId, options: options, actionId: actionId, infoText: infoText, isDisabled: isDisabled, compactLabels: compactLabels)

        case "picker":
            let label = try c.decodeIfPresent(String.self, forKey: .label) ?? ""
            let subtitle = try c.decodeIfPresent(String.self, forKey: .subtitle)
            let icon = try c.decodeIfPresent(String.self, forKey: .icon)
            let selectedId = try decodeOptionalString(c, .selectedId, .camelSelectedId) ?? ""
            let options = try c.decodeIfPresent([ExtensionSDUIPickerOption].self, forKey: .options) ?? []
            let pickerStyle = try c.decodeIfPresent(ExtensionSDUIPickerStyle.self, forKey: .pickerStyle)
                ?? c.decodeIfPresent(ExtensionSDUIPickerStyle.self, forKey: .camelPickerStyle)
                ?? .menu
            let actionId = try decodeOptionalString(c, .actionId, .camelActionId) ?? id
            let infoText = try decodeOptionalString(c, .infoText, .camelInfoText)
            let isDisabled = try decodeBool(c, .isDisabled, .camelIsDisabled, default: false)
            return .picker(id: id, label: label, subtitle: subtitle, icon: icon, selectedId: selectedId, options: options, pickerStyle: pickerStyle, actionId: actionId, infoText: infoText, isDisabled: isDisabled)

        case "stepper":
            let label = try c.decodeIfPresent(String.self, forKey: .label) ?? ""
            let subtitle = try c.decodeIfPresent(String.self, forKey: .subtitle)
            let value = try c.decodeIfPresent(Double.self, forKey: .value) ?? 0
            let min = try c.decodeIfPresent(Double.self, forKey: .min) ?? 0
            let max = try c.decodeIfPresent(Double.self, forKey: .max) ?? 100
            let step = try c.decodeIfPresent(Double.self, forKey: .step) ?? 1
            let unit = try c.decodeIfPresent(String.self, forKey: .unit)
            let precision = try c.decodeIfPresent(Int.self, forKey: .precision) ?? 0
            let actionId = try decodeOptionalString(c, .actionId, .camelActionId) ?? id
            let isDisabled = try decodeBool(c, .isDisabled, .camelIsDisabled, default: false)
            return .stepper(id: id, label: label, subtitle: subtitle, value: value, min: min, max: max, step: step, unit: unit, precision: precision, actionId: actionId, isDisabled: isDisabled)

        case "labeled_slider", "labeledSlider":
            let label = try c.decodeIfPresent(String.self, forKey: .label) ?? ""
            let subtitle = try c.decodeIfPresent(String.self, forKey: .subtitle)
            let icon = try c.decodeIfPresent(String.self, forKey: .icon)
            let value = try c.decodeIfPresent(Double.self, forKey: .value) ?? 0
            let min = try c.decodeIfPresent(Double.self, forKey: .min) ?? 0
            let max = try c.decodeIfPresent(Double.self, forKey: .max) ?? 1
            let step = try c.decodeIfPresent(Double.self, forKey: .step)
            let unit = try c.decodeIfPresent(String.self, forKey: .unit)
            let precision = try c.decodeIfPresent(Int.self, forKey: .precision) ?? 1
            let actionId = try decodeOptionalString(c, .actionId, .camelActionId) ?? id
            let infoText = try decodeOptionalString(c, .infoText, .camelInfoText)
            let isDisabled = try decodeBool(c, .isDisabled, .camelIsDisabled, default: false)
            return .labeledSlider(id: id, label: label, subtitle: subtitle, icon: icon, value: value, min: min, max: max, step: step, unit: unit, precision: precision, actionId: actionId, infoText: infoText, isDisabled: isDisabled)

        case "text_input", "textInput":
            let label = try c.decodeIfPresent(String.self, forKey: .label)
            let subtitle = try c.decodeIfPresent(String.self, forKey: .subtitle)
            let text = try c.decodeIfPresent(String.self, forKey: .text)
                ?? c.decodeIfPresent(String.self, forKey: .value)
                ?? ""
            let placeholder = try c.decodeIfPresent(String.self, forKey: .placeholder)
            let multiline = try c.decodeIfPresent(Bool.self, forKey: .multiline) ?? false
            let minLines = try c.decodeIfPresent(Int.self, forKey: .minLines) ?? 3
            let actionId = try decodeOptionalString(c, .actionId, .camelActionId) ?? id
            let triggerOnChange = try c.decodeIfPresent(Bool.self, forKey: .triggerOnChange) ?? false
            let isDisabled = try decodeBool(c, .isDisabled, .camelIsDisabled, default: false)
            let isSecure = try decodeBool(c, .isSecure, .camelIsSecure, default: false)
            return .textInput(id: id, label: label, subtitle: subtitle, text: text, placeholder: placeholder, multiline: multiline, minLines: minLines, actionId: actionId, triggerOnChange: triggerOnChange, isDisabled: isDisabled, isSecure: isSecure)

        case "shortcut_recorder", "shortcutRecorder":
            let label = try c.decodeIfPresent(String.self, forKey: .label) ?? ""
            let subtitle = try c.decodeIfPresent(String.self, forKey: .subtitle)
            let shortcut = try c.decodeIfPresent(ExtensionSDUIShortcutValue.self, forKey: .shortcut)
            let actionId = try decodeOptionalString(c, .actionId, .camelActionId) ?? id
            let allowDoubleTap = try c.decodeIfPresent(Bool.self, forKey: .allowDoubleTap) ?? true
            let allowClear = try c.decodeIfPresent(Bool.self, forKey: .allowClear) ?? true
            let infoText = try decodeOptionalString(c, .infoText, .camelInfoText)
            return .shortcutRecorder(id: id, label: label, subtitle: subtitle, shortcut: shortcut, actionId: actionId, allowDoubleTap: allowDoubleTap, allowClear: allowClear, infoText: infoText)

        case "chip_selector", "chipSelector":
            let label = try c.decodeIfPresent(String.self, forKey: .label)
            let options = try c.decodeIfPresent([ExtensionSDUIChipOption].self, forKey: .options) ?? []
            let selectedIds = try c.decodeIfPresent([String].self, forKey: .selectedIds) ?? []
            let multiSelect = try c.decodeIfPresent(Bool.self, forKey: .multiSelect) ?? true
            let actionId = try decodeOptionalString(c, .actionId, .camelActionId) ?? id
            return .chipSelector(id: id, label: label, options: options, selectedIds: selectedIds, multiSelect: multiSelect, actionId: actionId)

        case "color_picker", "colorPicker":
            let label = try c.decodeIfPresent(String.self, forKey: .label) ?? ""
            let hexColor = try c.decodeIfPresent(String.self, forKey: .hexColor) ?? "#0A84FF"
            let actionId = try decodeOptionalString(c, .actionId, .camelActionId) ?? id
            let supportsOpacity = try c.decodeIfPresent(Bool.self, forKey: .supportsOpacity) ?? false
            return .colorPicker(id: id, label: label, hexColor: hexColor, actionId: actionId, supportsOpacity: supportsOpacity)

        case "file_picker", "filePicker":
            let label = try c.decodeIfPresent(String.self, forKey: .label) ?? ""
            let subtitle = try c.decodeIfPresent(String.self, forKey: .subtitle)
            let path = try c.decodeIfPresent(String.self, forKey: .path)
            let placeholder = try c.decodeIfPresent(String.self, forKey: .placeholder)
            let actionId = try decodeOptionalString(c, .actionId, .camelActionId) ?? id
            let allowedExtensions = try c.decodeIfPresent([String].self, forKey: .allowedExtensions) ?? []
            let selectDirectories = try c.decodeIfPresent(Bool.self, forKey: .selectDirectories) ?? false
            return .filePicker(id: id, label: label, subtitle: subtitle, path: path, placeholder: placeholder, actionId: actionId, allowedExtensions: allowedExtensions, selectDirectories: selectDirectories)

        case "icon_picker", "iconPicker":
            let label = try c.decodeIfPresent(String.self, forKey: .label) ?? ""
            let subtitle = try decodeOptionalString(c, .subtitle, .subtitle)
            let selectedIcon = try decodeOptionalString(c, .selectedIcon, .camelSelectedIcon)
            let placeholder = try c.decodeIfPresent(String.self, forKey: .placeholder)
            let actionId = try decodeOptionalString(c, .actionId, .camelActionId) ?? id
            let isDisabled = try decodeBool(c, .isDisabled, .camelIsDisabled, default: false)
            return .iconPicker(id: id, label: label, subtitle: subtitle, selectedIcon: selectedIcon, placeholder: placeholder, actionId: actionId, isDisabled: isDisabled)

        case "button_group", "buttonGroup":
            let buttons = try c.decodeIfPresent([ExtensionSDUIButtonItem].self, forKey: .buttons) ?? []
            let spacing = try c.decodeIfPresent(Double.self, forKey: .spacing) ?? 8
            let alignment = try c.decodeIfPresent(ExtensionSDUIAlignment.self, forKey: .alignment) ?? .leading
            return .buttonGroup(id: id, buttons: buttons, spacing: spacing, alignment: alignment)

        case "progress":
            let label = try c.decodeIfPresent(String.self, forKey: .label)
            let value = try c.decodeIfPresent(Double.self, forKey: .value)
            let total = try c.decodeIfPresent(Double.self, forKey: .total)
            let subtitle = try c.decodeIfPresent(String.self, forKey: .subtitle)
            let tone = try c.decodeIfPresent(ExtensionSDUITone.self, forKey: .tone) ?? .accent
            return .progress(id: id, label: label, value: value, total: total, subtitle: subtitle, tone: tone)

        case "log_viewer", "logViewer":
            let title = try c.decodeIfPresent(String.self, forKey: .title)
            let lines = try c.decodeIfPresent([String].self, forKey: .lines) ?? []
            let maxHeight = try c.decodeIfPresent(Double.self, forKey: .maxHeight)
                ?? c.decodeIfPresent(Double.self, forKey: .camelMaxHeight)
                ?? 160
            let monospaced = try c.decodeIfPresent(Bool.self, forKey: .monospaced) ?? true
            let ansiColors = try decodeBool(c, .ansiColors, .camelAnsiColors, default: true)
            let showLineNumbers = try decodeBool(c, .showLineNumbers, .camelShowLineNumbers, default: false)
            let searchable = try c.decodeIfPresent(Bool.self, forKey: .searchable) ?? false
            return .logViewer(
                id: id,
                title: title,
                lines: lines,
                maxHeight: maxHeight,
                monospaced: monospaced,
                ansiColors: ansiColors,
                showLineNumbers: showLineNumbers,
                searchable: searchable
            )

        case "timeline_list", "timelineList":
            let items = try c.decodeIfPresent([ExtensionSDUITimelineItem].self, forKey: .items) ?? []
            return .timelineList(id: id, items: items)

        case "test_report_view", "testReportView":
            let payload = try c.decode(ExtensionSDUITestReportPayload.self, forKey: .payload)
            return .testReportView(id: id, payload: payload)

        case "scroll_container", "scrollContainer":
            let maxHeight = try c.decodeIfPresent(Double.self, forKey: .maxHeight)
                ?? c.decodeIfPresent(Double.self, forKey: .camelMaxHeight)
            let children = try c.decodeIfPresent([ExtensionSDUINode].self, forKey: .children) ?? []
            return .scrollContainer(id: id, maxHeight: maxHeight, children: children)

        case "dock_surface_layout", "dockSurfaceLayout":
            let header = try c.decodeIfPresent(ExtensionSDUINode.self, forKey: .header)
            let compactHeader = try c.decodeIfPresent(ExtensionSDUINode.self, forKey: .compactHeader)
                ?? c.decodeIfPresent(ExtensionSDUINode.self, forKey: .camelCompactHeader)
            let body = try c.decodeIfPresent([ExtensionSDUINode].self, forKey: .body) ?? []
            let subNavigation = try c.decodeIfPresent(ExtensionSDUINode.self, forKey: .subNavigation)
                ?? c.decodeIfPresent(ExtensionSDUINode.self, forKey: .camelSubNavigation)
            let navigation = try c.decodeIfPresent(ExtensionSDUINode.self, forKey: .navigation)
            let loadMoreActionId = try decodeOptionalString(c, .loadMoreActionId, .camelLoadMoreActionId)
            let defaultHeaderCondensed = try decodeBool(c, .defaultHeaderCondensed, .camelDefaultHeaderCondensed, default: false)
            return .dockSurfaceLayout(
                id: id,
                header: header,
                compactHeader: compactHeader,
                body: body,
                subNavigation: subNavigation,
                navigation: navigation,
                loadMoreActionId: loadMoreActionId,
                defaultHeaderCondensed: defaultHeaderCondensed
            )

        case "summary_strip", "summaryStrip":
            let items = try c.decodeIfPresent([ExtensionSDUISummaryCellItem].self, forKey: .items) ?? []
            return .summaryStrip(id: id, items: items)

        case "navigation_link", "navigationLink":
            let title = try c.decodeIfPresent(String.self, forKey: .title) ?? ""
            let subtitle = try c.decodeIfPresent(String.self, forKey: .subtitle)
            let icon = try c.decodeIfPresent(String.self, forKey: .icon)
            let tintColor = try decodeOptionalString(c, .tintColor, .camelTintColor)
            let badgeText = try decodeOptionalString(c, .badgeText, .camelBadgeText)
            let badgeIcon = try decodeOptionalString(c, .badgeIcon, .camelBadgeIcon)
            let badgeTone = try c.decodeIfPresent(ExtensionSDUITone.self, forKey: .badgeTone)
                ?? c.decodeIfPresent(ExtensionSDUITone.self, forKey: .camelBadgeTone)
            let destinationTitle = try c.decodeIfPresent(String.self, forKey: .destinationTitle) ?? title
            let destinationNodes = try c.decodeIfPresent([ExtensionSDUINode].self, forKey: .destinationNodes) ?? []
            let toggleValue = try c.decodeIfPresent(Bool.self, forKey: .toggleValue)
            let toggleActionId = try decodeOptionalString(c, .toggleActionId, .camelToggleActionId)
            return .navigationLink(
                id: id,
                title: title,
                subtitle: subtitle,
                icon: icon,
                tintColor: tintColor,
                badgeText: badgeText,
                destinationTitle: destinationTitle,
                destinationNodes: destinationNodes,
                toggleValue: toggleValue,
                toggleActionId: toggleActionId,
                badgeIcon: badgeIcon,
                badgeTone: badgeTone
            )

        case "living_qr", "livingQr":
            let payload = try c.decodeIfPresent(String.self, forKey: .payload) ?? ""
            let theme = try c.decodeIfPresent(ExtensionSDUILivingQRTheme.self, forKey: .theme) ?? .cherryBlossom
            let caption = try c.decodeIfPresent(String.self, forKey: .caption)
            let fallbackCode = try decodeOptionalString(c, .fallbackCode, .camelFallbackCode)
            let defaultExpanded = try decodeBool(c, .defaultExpanded, .camelDefaultExpanded, default: false)
            return .livingQr(
                id: id,
                payload: payload,
                theme: theme,
                caption: caption,
                fallbackCode: fallbackCode,
                defaultExpanded: defaultExpanded
            )

        default:
            return nil
        }
    }
}
