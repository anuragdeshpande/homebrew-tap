import Foundation

public struct ActionIntentMetricUpdate: Codable, Equatable, Sendable {
    public let intentId: String
    public let title: String
    public let valueText: String
    public let subtitle: String?
    public let metricFraction: Double?
    public let sparkline: [Double]?
    public let accentHex: String?
    public let symbolName: String?
    public let widgetTemplate: ActionIntentWidgetPayload?

    enum CodingKeys: String, CodingKey {
        case title, subtitle, sparkline
        case intentId = "intent_id", camelIntentId = "intentId"
        case valueText = "value_text", camelValueText = "valueText"
        case metricFraction = "metric_fraction", camelMetricFraction = "metricFraction"
        case accentHex = "accent_hex", camelAccentHex = "accentHex"
        case symbolName = "symbol_name", camelSymbolName = "symbolName"
        case widgetTemplate = "widget_template", camelWidgetTemplate = "widgetTemplate"
    }

    public init(
        intentId: String,
        title: String,
        valueText: String,
        subtitle: String? = nil,
        metricFraction: Double? = nil,
        sparkline: [Double]? = nil,
        accentHex: String? = nil,
        symbolName: String? = nil,
        widgetTemplate: ActionIntentWidgetPayload? = nil
    ) {
        self.intentId = intentId
        self.title = title
        self.valueText = valueText
        self.subtitle = subtitle
        self.metricFraction = metricFraction
        self.sparkline = sparkline
        self.accentHex = accentHex
        self.symbolName = symbolName
        self.widgetTemplate = widgetTemplate
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        intentId = try c.decodeIfPresent(String.self, forKey: .intentId)
            ?? c.decode(String.self, forKey: .camelIntentId)
        title = try c.decode(String.self, forKey: .title)
        valueText = try c.decodeIfPresent(String.self, forKey: .valueText)
            ?? c.decodeIfPresent(String.self, forKey: .camelValueText)
            ?? ""
        subtitle = try c.decodeIfPresent(String.self, forKey: .subtitle)
        metricFraction = try c.decodeIfPresent(Double.self, forKey: .metricFraction)
            ?? c.decodeIfPresent(Double.self, forKey: .camelMetricFraction)
        let rawSpark = try c.decodeIfPresent([Double].self, forKey: .sparkline)
        sparkline = rawSpark.map { Array($0.suffix(ActionIntentValidation.maxSparklinePoints)) }
        accentHex = try c.decodeIfPresent(String.self, forKey: .accentHex)
            ?? c.decodeIfPresent(String.self, forKey: .camelAccentHex)
        symbolName = try c.decodeIfPresent(String.self, forKey: .symbolName)
            ?? c.decodeIfPresent(String.self, forKey: .camelSymbolName)
        widgetTemplate = try c.decodeIfPresent(ActionIntentWidgetPayload.self, forKey: .widgetTemplate)
            ?? c.decodeIfPresent(ActionIntentWidgetPayload.self, forKey: .camelWidgetTemplate)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(intentId, forKey: .intentId)
        try c.encode(title, forKey: .title)
        try c.encode(valueText, forKey: .valueText)
        try c.encodeIfPresent(subtitle, forKey: .subtitle)
        try c.encodeIfPresent(metricFraction, forKey: .metricFraction)
        try c.encodeIfPresent(sparkline, forKey: .sparkline)
        try c.encodeIfPresent(accentHex, forKey: .accentHex)
        try c.encodeIfPresent(symbolName, forKey: .symbolName)
        try c.encodeIfPresent(widgetTemplate, forKey: .widgetTemplate)
    }
}

public enum ActionIntentResultKind: String, Codable, Equatable, Hashable, Sendable {
    case completed
    case list
    case metrics
    case openUri = "open_uri"
}

public struct ActionIntentResultItem: Codable, Equatable, Hashable, Sendable, Identifiable {
    public let id: String
    public let title: String
    public let subtitle: String?
    public let accessory: String?
    public let icon: String?
    public let copyText: String?
    public let secondaryActionId: String?
    public let secondaryActionTitle: String?

    enum CodingKeys: String, CodingKey {
        case id, title, subtitle, accessory, icon
        case copyText = "copy_text", camelCopyText = "copyText"
        case secondaryActionId = "secondary_action_id", camelSecondaryActionId = "secondaryActionId"
        case secondaryActionTitle = "secondary_action_title", camelSecondaryActionTitle = "secondaryActionTitle"
    }

    public init(
        id: String,
        title: String,
        subtitle: String? = nil,
        accessory: String? = nil,
        icon: String? = nil,
        copyText: String? = nil,
        secondaryActionId: String? = nil,
        secondaryActionTitle: String? = nil
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.accessory = accessory
        self.icon = icon
        self.copyText = copyText
        self.secondaryActionId = secondaryActionId
        self.secondaryActionTitle = secondaryActionTitle
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        title = try c.decode(String.self, forKey: .title)
        subtitle = try c.decodeIfPresent(String.self, forKey: .subtitle)
        accessory = try c.decodeIfPresent(String.self, forKey: .accessory)
        icon = try c.decodeIfPresent(String.self, forKey: .icon)
        copyText = try c.decodeIfPresent(String.self, forKey: .copyText)
            ?? c.decodeIfPresent(String.self, forKey: .camelCopyText)
        secondaryActionId = try c.decodeIfPresent(String.self, forKey: .secondaryActionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelSecondaryActionId)
        secondaryActionTitle = try c.decodeIfPresent(String.self, forKey: .secondaryActionTitle)
            ?? c.decodeIfPresent(String.self, forKey: .camelSecondaryActionTitle)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(title, forKey: .title)
        try c.encodeIfPresent(subtitle, forKey: .subtitle)
        try c.encodeIfPresent(accessory, forKey: .accessory)
        try c.encodeIfPresent(icon, forKey: .icon)
        try c.encodeIfPresent(copyText, forKey: .copyText)
        try c.encodeIfPresent(secondaryActionId, forKey: .secondaryActionId)
        try c.encodeIfPresent(secondaryActionTitle, forKey: .secondaryActionTitle)
    }
}

public struct ActionIntentResult: Codable, Equatable, Sendable {
    public let requestId: String
    public let ok: Bool
    public let kind: ActionIntentResultKind
    public let title: String?
    public let message: String?
    public let items: [ActionIntentResultItem]
    public let widgetTemplate: ActionIntentWidgetPayload?
    public let openUri: String?
    public let error: String?

    enum CodingKeys: String, CodingKey {
        case ok, kind, title, message, items, error
        case requestId = "request_id", camelRequestId = "requestId"
        case widgetTemplate = "widget_template", camelWidgetTemplate = "widgetTemplate"
        case openUri = "open_uri", camelOpenUri = "openUri"
    }

    public init(
        requestId: String,
        ok: Bool,
        kind: ActionIntentResultKind = .completed,
        title: String? = nil,
        message: String? = nil,
        items: [ActionIntentResultItem] = [],
        widgetTemplate: ActionIntentWidgetPayload? = nil,
        openUri: String? = nil,
        error: String? = nil
    ) {
        self.requestId = requestId
        self.ok = ok
        self.kind = kind
        self.title = title
        self.message = message
        self.items = items
        self.widgetTemplate = widgetTemplate
        self.openUri = openUri
        self.error = error
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        requestId = try c.decodeIfPresent(String.self, forKey: .requestId)
            ?? c.decode(String.self, forKey: .camelRequestId)
        ok = try c.decode(Bool.self, forKey: .ok)
        kind = try c.decodeIfPresent(ActionIntentResultKind.self, forKey: .kind) ?? .completed
        title = try c.decodeIfPresent(String.self, forKey: .title)
        message = try c.decodeIfPresent(String.self, forKey: .message)
        let rawItems = try c.decodeIfPresent([ActionIntentResultItem].self, forKey: .items) ?? []
        items = Array(rawItems.prefix(ActionIntentValidation.maxResultItems))
        widgetTemplate = try c.decodeIfPresent(ActionIntentWidgetPayload.self, forKey: .widgetTemplate)
            ?? c.decodeIfPresent(ActionIntentWidgetPayload.self, forKey: .camelWidgetTemplate)
        openUri = try c.decodeIfPresent(String.self, forKey: .openUri)
            ?? c.decodeIfPresent(String.self, forKey: .camelOpenUri)
        error = try c.decodeIfPresent(String.self, forKey: .error)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(requestId, forKey: .requestId)
        try c.encode(ok, forKey: .ok)
        try c.encode(kind, forKey: .kind)
        try c.encodeIfPresent(title, forKey: .title)
        try c.encodeIfPresent(message, forKey: .message)
        try c.encode(items, forKey: .items)
        try c.encodeIfPresent(widgetTemplate, forKey: .widgetTemplate)
        try c.encodeIfPresent(openUri, forKey: .openUri)
        try c.encodeIfPresent(error, forKey: .error)
    }
}

public struct IntentSubscriptionChangedEvent: Codable, Equatable, Sendable {
    public let activeIntentIds: [String]
    public let subscriberCount: Int

    enum CodingKeys: String, CodingKey {
        case activeIntentIds = "active_intent_ids", camelActiveIntentIds = "activeIntentIds"
        case subscriberCount = "subscriber_count", camelSubscriberCount = "subscriberCount"
    }

    public init(activeIntentIds: [String], subscriberCount: Int) {
        self.activeIntentIds = activeIntentIds
        self.subscriberCount = subscriberCount
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        activeIntentIds = try c.decodeIfPresent([String].self, forKey: .activeIntentIds)
            ?? c.decodeIfPresent([String].self, forKey: .camelActiveIntentIds)
            ?? []
        subscriberCount = try c.decodeIfPresent(Int.self, forKey: .subscriberCount)
            ?? c.decodeIfPresent(Int.self, forKey: .camelSubscriberCount)
            ?? 0
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(activeIntentIds, forKey: .activeIntentIds)
        try c.encode(subscriberCount, forKey: .subscriberCount)
    }
}

/// Public wire representation served by `GET /api/v1/intents`.
public struct PublishedActionIntentDTO: Codable, Equatable, Sendable, Identifiable {
    public var id: String { "\(extensionId):\(intent.id)" }
    public let extensionId: String
    public let extensionName: String
    public let intent: ExtensionActionIntent
    public let latestMetric: ActionIntentMetricUpdate?

    public init(
        extensionId: String,
        extensionName: String,
        intent: ExtensionActionIntent,
        latestMetric: ActionIntentMetricUpdate? = nil
    ) {
        self.extensionId = extensionId
        self.extensionName = extensionName
        self.intent = intent
        self.latestMetric = latestMetric
    }
}
