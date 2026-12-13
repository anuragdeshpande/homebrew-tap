import Foundation

internal enum ExtensionSDUINodeCodingKey: String, CodingKey {
    case type, id
    case content, text, style, bold
    case title, subtitle, footer, message, label, unit
    case icon, iconName = "icon_name", camelIconName = "iconName"
    case actionId = "action_id", camelActionId = "actionId"
    case toggleActionId = "toggle_action_id", camelToggleActionId = "toggleActionId"
    case toggleValue = "toggle_value", camelToggleValue = "toggleValue"
    case actionTitle = "action_title", camelActionTitle = "actionTitle"
    case source, width, height, cornerRadius = "corner_radius"
    case axis, alignment, spacing, minLength = "min_length", children
    case value, min, max, step, precision, total, maxValue = "max_value"
    case submitActionId = "submit_action_id", submitButtonTitle = "submit_button_title", fields, submitShortcut = "submit_shortcut"
    case bars, colorMode = "color_mode", barWidth = "bar_width", barSpacing = "bar_spacing", animated
    case tintColor = "tint_color", camelTintColor = "tintColor"
    case isEnabled = "is_enabled", camelIsEnabled = "isEnabled"
    case requiredPermissions = "required_permissions", camelRequiredPermissions = "requiredPermissions"
    case badgeText = "badge_text", camelBadgeText = "badgeText"
    case badgeIcon = "badge_icon", camelBadgeIcon = "badgeIcon"
    case badgeTone = "badge_tone", camelBadgeTone = "badgeTone"
    case statusText = "status_text", camelStatusText = "statusText"
    case statusTone = "status_tone", camelStatusTone = "statusTone"
    case isExpanded = "is_expanded", camelIsExpanded = "isExpanded"
    case tone
    case filledSymbol = "filled_symbol", emptySymbol = "empty_symbol"
    case valueText = "value_text", trailingNodes = "trailing_nodes"
    case leading, trailing
    case tooltip
    case hoverActions = "hover_actions", camelHoverActions = "hoverActions"
    case isOn = "is_on", camelIsOn = "isOn"
    case infoText = "info_text", camelInfoText = "infoText"
    case isDisabled = "is_disabled", camelIsDisabled = "isDisabled"
    case isSecure = "is_secure", camelIsSecure = "isSecure"
    case compactLabels = "compact_labels", camelCompactLabels = "compactLabels"
    case selectedId = "selected_id", camelSelectedId = "selectedId"
    case options
    case pickerStyle = "picker_style", camelPickerStyle = "pickerStyle"
    case placeholder, multiline, minLines = "min_lines"
    case triggerOnChange = "trigger_on_change"
    case shortcut
    case allowDoubleTap = "allow_double_tap", allowClear = "allow_clear"
    case selectedIds = "selected_ids", multiSelect = "multi_select"
    case hexColor = "hex_color", supportsOpacity = "supports_opacity"
    case path, allowedExtensions = "allowed_extensions", selectDirectories = "select_directories"
    case buttons, lines, maxHeight = "max_height", camelMaxHeight = "maxHeight", monospaced
    case ansiColors = "ansi_colors", camelAnsiColors = "ansiColors"
    case showLineNumbers = "show_line_numbers", camelShowLineNumbers = "showLineNumbers"
    case searchable
    case items
    case columns, tileHeight = "tile_height", camelTileHeight = "tileHeight"
    case destinationTitle = "destination_title", destinationNodes = "destination_nodes"
    case header, compactHeader = "compact_header", camelCompactHeader = "compactHeader"
    case body, navigation
    case subNavigation = "sub_navigation", camelSubNavigation = "subNavigation"
    case loadMoreActionId = "load_more_action_id", camelLoadMoreActionId = "loadMoreActionId"
    case defaultHeaderCondensed = "default_header_condensed", camelDefaultHeaderCondensed = "defaultHeaderCondensed"
    case modelId = "model_id", showDangerZone = "show_danger_zone", showLogs = "show_logs"
    case scope, selectedProviderId = "selected_provider_id", selectedModelId = "selected_model_id"
    case allowSystemDefault = "allow_system_default"
    case payload
    case theme, caption
    case fallbackCode = "fallback_code", camelFallbackCode = "fallbackCode"
    case defaultExpanded = "default_expanded", camelDefaultExpanded = "defaultExpanded"
    case surfaceKey = "surface_key", camelSurfaceKey = "surfaceKey"
    case surfaceTitle = "surface_title", camelSurfaceTitle = "surfaceTitle"
    case headerTitle = "header_title", camelHeaderTitle = "headerTitle"
    case selectedIcon = "selected_icon", camelSelectedIcon = "selectedIcon"
}

extension ExtensionSDUINode: Decodable {
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: ExtensionSDUINodeCodingKey.self)
        let type = try container.decode(String.self, forKey: .type)
        let id = try container.decode(String.self, forKey: .id)

        if let node = try Self.decodeCoreNode(type: type, id: id, from: container) {
            self = node
            return
        }
        if let node = try Self.decodeLayoutAndDisplayNode(type: type, id: id, from: container) {
            self = node
            return
        }
        if let node = try Self.decodeControlNode(type: type, id: id, from: container) {
            self = node
            return
        }
        if let node = try Self.decodeHostSlotNode(type: type, id: id, from: container) {
            self = node
            return
        }

        throw DecodingError.dataCorruptedError(
            forKey: .type,
            in: container,
            debugDescription: "Unknown SDUI type: \(type)"
        )
    }
}

internal extension ExtensionSDUINode {
    typealias DecodeBox = KeyedDecodingContainer<ExtensionSDUINodeCodingKey>
    typealias K = ExtensionSDUINodeCodingKey

    static func decodeCoreNode(type: String, id: String, from c: DecodeBox) throws -> ExtensionSDUINode? {
        switch type {
        case "text":
            let content: String = try c.decodeIfPresent(String.self, forKey: .content)
                ?? c.decodeIfPresent(String.self, forKey: .text)
                ?? ""
            let style = try c.decodeIfPresent(ExtensionSDUITextStyle.self, forKey: .style) ?? .body
            let bold = try c.decodeIfPresent(Bool.self, forKey: .bold) ?? false
            return .text(id: id, content: content, style: style, bold: bold)

        case "button":
            let title = try c.decodeIfPresent(String.self, forKey: .title)
            let icon = try c.decodeIfPresent(String.self, forKey: .icon)
            let actionId = try decodeOptionalString(c, .actionId, .camelActionId) ?? id
            let style = try c.decodeIfPresent(ExtensionSDUIButtonStyle.self, forKey: .style) ?? .default
            let tooltip = try c.decodeIfPresent(String.self, forKey: .tooltip)
            let tone = try c.decodeIfPresent(ExtensionSDUITone.self, forKey: .tone)
            return .button(id: id, title: title, icon: icon, actionId: actionId, style: style, tooltip: tooltip, tone: tone)

        case "image":
            let source = try c.decode(ExtensionSDUIImageSource.self, forKey: .source)
            let width = try c.decodeIfPresent(Double.self, forKey: .width)
            let height = try c.decodeIfPresent(Double.self, forKey: .height)
            let cornerRadius = try c.decodeIfPresent(Double.self, forKey: .cornerRadius) ?? 0.0
            return .image(id: id, source: source, width: width, height: height, cornerRadius: cornerRadius)

        case "container":
            let axis = try c.decodeIfPresent(ExtensionSDUIAxis.self, forKey: .axis) ?? .vertical
            let alignment = try c.decodeIfPresent(ExtensionSDUIAlignment.self, forKey: .alignment) ?? .leading
            let spacing = try c.decodeIfPresent(Double.self, forKey: .spacing) ?? 8.0
            let children = try c.decodeIfPresent([ExtensionSDUINode].self, forKey: .children) ?? []
            return .container(id: id, axis: axis, alignment: alignment, spacing: spacing, children: children)

        case "slider":
            let value = try c.decodeIfPresent(Double.self, forKey: .value) ?? 0.0
            let min = try c.decodeIfPresent(Double.self, forKey: .min) ?? 0.0
            let max = try c.decodeIfPresent(Double.self, forKey: .max) ?? 1.0
            let step = try c.decodeIfPresent(Double.self, forKey: .step)
            let actionId = try decodeOptionalString(c, .actionId, .camelActionId)
            return .slider(id: id, value: value, min: min, max: max, step: step, actionId: actionId)

        case "form":
            let submitActionId = try c.decodeIfPresent(String.self, forKey: .submitActionId) ?? "submit"
            let submitButtonTitle = try c.decodeIfPresent(String.self, forKey: .submitButtonTitle) ?? "Submit"
            let fields = try c.decodeIfPresent([ExtensionSDUIFormField].self, forKey: .fields) ?? []
            let submitShortcut = try c.decodeIfPresent(String.self, forKey: .submitShortcut)
            return .form(
                id: id,
                submitActionId: submitActionId,
                submitButtonTitle: submitButtonTitle,
                fields: fields,
                submitShortcut: submitShortcut
            )

        case "waveform":
            let bars = try c.decodeIfPresent([Double].self, forKey: .bars) ?? []
            let colorMode = try c.decodeIfPresent(ExtensionSDUIWaveformColorMode.self, forKey: .colorMode)
                ?? .solid(color: "#007AFF")
            let barWidth = try c.decodeIfPresent(Double.self, forKey: .barWidth)
            let barSpacing = try c.decodeIfPresent(Double.self, forKey: .barSpacing) ?? 2.0
            let cornerRadius = try c.decodeIfPresent(Double.self, forKey: .cornerRadius) ?? 1.5
            let animated = try c.decodeIfPresent(Bool.self, forKey: .animated) ?? true
            return .waveform(
                id: id,
                bars: bars,
                colorMode: colorMode,
                barWidth: barWidth,
                barSpacing: barSpacing,
                cornerRadius: cornerRadius,
                animated: animated
            )

        default:
            return nil
        }
    }

    static func decodeLayoutAndDisplayNode(type: String, id: String, from c: DecodeBox) throws -> ExtensionSDUINode? {
        switch type {
        case "section":
            let title = try c.decodeIfPresent(String.self, forKey: .title)
            let subtitle = try c.decodeIfPresent(String.self, forKey: .subtitle)
            let footer = try c.decodeIfPresent(String.self, forKey: .footer)
            let children = try c.decodeIfPresent([ExtensionSDUINode].self, forKey: .children) ?? []
            return .section(id: id, title: title, subtitle: subtitle, footer: footer, children: children)

        case "extension_header", "extensionHeader":
            let perms = try c.decodeIfPresent([ExtensionSDUIPermissionItem].self, forKey: .requiredPermissions)
                ?? c.decodeIfPresent([ExtensionSDUIPermissionItem].self, forKey: .camelRequiredPermissions)
                ?? []
            let title = try c.decodeIfPresent(String.self, forKey: .title) ?? ""
            let subtitle = try c.decodeIfPresent(String.self, forKey: .subtitle) ?? ""
            let iconName = try decodeOptionalString(c, .iconName, .camelIconName) ?? "puzzlepiece.extension"
            let tintColor = try decodeOptionalString(c, .tintColor, .camelTintColor) ?? "#0A84FF"
            let isEnabled = try decodeBool(c, .isEnabled, .camelIsEnabled, default: true)
            let actionId = try decodeOptionalString(c, .actionId, .camelActionId) ?? "\(id)_enabled"
            let statusText = try decodeOptionalString(c, .statusText, .camelStatusText)
            let statusTone = try c.decodeIfPresent(ExtensionSDUITone.self, forKey: .statusTone)
                ?? c.decodeIfPresent(ExtensionSDUITone.self, forKey: .camelStatusTone)
            return .extensionHeader(
                id: id,
                title: title,
                subtitle: subtitle,
                iconName: iconName,
                tintColor: tintColor,
                isEnabled: isEnabled,
                actionId: actionId,
                requiredPermissions: perms,
                statusText: statusText,
                statusTone: statusTone
            )

        case "disclosure_group", "disclosureGroup":
            let title = try c.decodeIfPresent(String.self, forKey: .title) ?? ""
            let subtitle = try c.decodeIfPresent(String.self, forKey: .subtitle)
            let icon = try c.decodeIfPresent(String.self, forKey: .icon)
            let tintColor = try decodeOptionalString(c, .tintColor, .camelTintColor)
            let badgeText = try decodeOptionalString(c, .badgeText, .camelBadgeText)
            let isExpanded = try decodeBool(c, .isExpanded, .camelIsExpanded, default: false)
            let toggleValue = try c.decodeIfPresent(Bool.self, forKey: .toggleValue)
                ?? c.decodeIfPresent(Bool.self, forKey: .camelToggleValue)
            let toggleActionId = try decodeOptionalString(c, .toggleActionId, .camelToggleActionId)
            let actionId = try decodeOptionalString(c, .actionId, .camelActionId)
            let children = try c.decodeIfPresent([ExtensionSDUINode].self, forKey: .children) ?? []
            return .disclosureGroup(
                id: id,
                title: title,
                subtitle: subtitle,
                icon: icon,
                tintColor: tintColor,
                badgeText: badgeText,
                isExpanded: isExpanded,
                toggleValue: toggleValue,
                toggleActionId: toggleActionId,
                actionId: actionId,
                children: children
            )

        case "callout":
            let title = try c.decodeIfPresent(String.self, forKey: .title)
            let message = try c.decodeIfPresent(String.self, forKey: .message) ?? ""
            let icon = try c.decodeIfPresent(String.self, forKey: .icon)
            let tone = try c.decodeIfPresent(ExtensionSDUITone.self, forKey: .tone) ?? .neutral
            let actionTitle = try decodeOptionalString(c, .actionTitle, .camelActionTitle)
            let actionId = try decodeOptionalString(c, .actionId, .camelActionId)
            return .callout(id: id, title: title, message: message, icon: icon, tone: tone, actionTitle: actionTitle, actionId: actionId)

        case "divider":
            let style = try c.decodeIfPresent(ExtensionSDUIDividerStyle.self, forKey: .style) ?? .fullWidth
            return .divider(id: id, style: style)

        case "spacer":
            let minLength = try c.decodeIfPresent(Double.self, forKey: .minLength)
            return .spacer(id: id, minLength: minLength)

        case "badge":
            let label = try c.decodeIfPresent(String.self, forKey: .label)
                ?? c.decodeIfPresent(String.self, forKey: .text)
                ?? ""
            let icon = try c.decodeIfPresent(String.self, forKey: .icon)
            let tone = try c.decodeIfPresent(ExtensionSDUITone.self, forKey: .tone) ?? .neutral
            return .badge(id: id, label: label, icon: icon, tone: tone)

        case "info_popover", "infoPopover":
            let title = try c.decodeIfPresent(String.self, forKey: .title)
            let message = try c.decodeIfPresent(String.self, forKey: .message)
                ?? c.decodeIfPresent(String.self, forKey: .text)
            let icon = try c.decodeIfPresent(String.self, forKey: .icon)
            let content = try c.decodeIfPresent([ExtensionSDUINode].self, forKey: .children) ?? []
            return .infoPopover(id: id, title: title, message: message, icon: icon, content: content)

        case "rating_scale", "ratingScale":
            let label = try c.decodeIfPresent(String.self, forKey: .label)
            let value = try c.decodeIfPresent(Int.self, forKey: .value) ?? 0
            let maxValue = try c.decodeIfPresent(Int.self, forKey: .maxValue) ?? 5
            let filledSymbol = try c.decodeIfPresent(String.self, forKey: .filledSymbol) ?? "circle.fill"
            let emptySymbol = try c.decodeIfPresent(String.self, forKey: .emptySymbol) ?? "circle"
            let tone = try c.decodeIfPresent(ExtensionSDUITone.self, forKey: .tone) ?? .accent
            return .ratingScale(id: id, label: label, value: value, maxValue: maxValue, filledSymbol: filledSymbol, emptySymbol: emptySymbol, tone: tone)

        case "metric_row", "metricRow":
            let label = try c.decodeIfPresent(String.self, forKey: .label) ?? ""
            let valueText = try c.decodeIfPresent(String.self, forKey: .valueText)
            let badgeText = try decodeOptionalString(c, .badgeText, .camelBadgeText)
            let icon = try c.decodeIfPresent(String.self, forKey: .icon)
            let tone = try c.decodeIfPresent(ExtensionSDUITone.self, forKey: .tone)
            let trailingNodes = try c.decodeIfPresent([ExtensionSDUINode].self, forKey: .trailingNodes) ?? []
            return .metricRow(id: id, label: label, valueText: valueText, badgeText: badgeText, icon: icon, tone: tone, trailingNodes: trailingNodes)

        case "list_row", "listRow":
            let title = try c.decodeIfPresent(String.self, forKey: .title) ?? ""
            let subtitle = try c.decodeIfPresent(String.self, forKey: .subtitle)
            let icon = try c.decodeIfPresent(String.self, forKey: .icon)
            let tintColor = try decodeOptionalString(c, .tintColor, .camelTintColor)
            let leading = try c.decodeIfPresent([ExtensionSDUINode].self, forKey: .leading) ?? []
            let trailing = try c.decodeIfPresent([ExtensionSDUINode].self, forKey: .trailing) ?? []
            let actionId = try decodeOptionalString(c, .actionId, .camelActionId)
            let hoverActions = try c.decodeIfPresent([ExtensionSDUIButtonItem].self, forKey: .hoverActions)
                ?? c.decodeIfPresent([ExtensionSDUIButtonItem].self, forKey: .camelHoverActions)
                ?? []
            return .listRow(id: id, title: title, subtitle: subtitle, icon: icon, tintColor: tintColor, leading: leading, trailing: trailing, actionId: actionId, hoverActions: hoverActions)

        case "photo_grid", "photoGrid":
            let columns = max(1, min(6, try c.decodeIfPresent(Int.self, forKey: .columns) ?? 3))
            let spacing = max(0, try c.decodeIfPresent(Double.self, forKey: .spacing) ?? 6.0)
            let tileHeight = max(24.0, try c.decodeIfPresent(Double.self, forKey: .tileHeight)
                ?? c.decodeIfPresent(Double.self, forKey: .camelTileHeight)
                ?? 72.0)
            let items = try c.decodeIfPresent([ExtensionSDUIPhotoGridItem].self, forKey: .items) ?? []
            return .photoGrid(id: id, columns: columns, spacing: spacing, tileHeight: tileHeight, items: items)

        default:
            return nil
        }
    }

    static func decodeOptionalString(_ c: DecodeBox, _ primary: K, _ fallback: K) throws -> String? {
        if let value = try c.decodeIfPresent(String.self, forKey: primary) {
            return value
        }
        return try c.decodeIfPresent(String.self, forKey: fallback)
    }

    static func decodeBool(_ c: DecodeBox, _ primary: K, _ fallback: K, default defaultValue: Bool) throws -> Bool {
        if let value = try c.decodeIfPresent(Bool.self, forKey: primary) {
            return value
        }
        return try c.decodeIfPresent(Bool.self, forKey: fallback) ?? defaultValue
    }
}
