import Foundation

public enum SelectionActionKind: String, Codable, Equatable, Sendable {
    case action
    case group
}

public struct SelectionAction: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public var title: String
    public var icon: String?
    public var actionId: String?
    public var kind: SelectionActionKind
    public var children: [SelectionAction]?

    public var isGroup: Bool {
        kind == .group || !(children ?? []).isEmpty
    }

    public init(
        id: String,
        title: String,
        icon: String? = nil,
        actionId: String? = nil,
        kind: SelectionActionKind = .action,
        children: [SelectionAction]? = nil
    ) {
        self.id = id
        self.title = title
        self.icon = icon
        self.actionId = actionId
        self.kind = (children?.isEmpty == false) ? .group : kind
        self.children = children?.map { $0.asLeafAction() }
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case title
        case icon
        case actionId
        case kind
        case children
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.title = try container.decode(String.self, forKey: .title)
        self.icon = try container.decodeIfPresent(String.self, forKey: .icon)
        self.actionId = try container.decodeIfPresent(String.self, forKey: .actionId)
        let decodedChildren = try container.decodeIfPresent([SelectionAction].self, forKey: .children)
        let decodedKind = try container.decodeIfPresent(SelectionActionKind.self, forKey: .kind) ?? .action
        self.kind = (decodedChildren?.isEmpty == false) ? .group : decodedKind
        self.children = decodedChildren?.map { $0.asLeafAction() }
    }

    /// Returns a leaf-only copy, stripping any nested children to enforce max 1 level of group nesting.
    public func asLeafAction() -> SelectionAction {
        SelectionAction(
            id: id,
            title: title,
            icon: icon,
            actionId: actionId,
            kind: .action,
            children: nil
        )
    }

    /// Sanitizes an action list so action groups contain only leaf actions (max 1 level deep).
    public static func sanitizeGroupHierarchy(_ actions: [SelectionAction]) -> [SelectionAction] {
        actions.map { action in
            guard let children = action.children, !children.isEmpty else {
                return action
            }
            return SelectionAction(
                id: action.id,
                title: action.title,
                icon: action.icon,
                actionId: action.actionId,
                kind: .group,
                children: children.map { $0.asLeafAction() }
            )
        }
    }
}

public enum SelectionHUDNavigationLevel: Codable, Equatable, Sendable {
    case rootPill
    case subOptions(
        parentId: String,
        title: String,
        icon: String?,
        actions: [SelectionAction],
        allowsCustomPrompt: Bool
    )
    case resultCard(
        parentId: String,
        title: String,
        icon: String?,
        body: String,
        canCopy: Bool
    )
    case aiRewriteResult(
        parentId: String,
        title: String,
        originalText: String,
        rewrittenText: String
    )
}

public struct SelectionHUDContent: Codable, Equatable, Sendable {
    public var isEnabled: Bool
    public var aiRewriteEnabled: Bool
    public var favoriteRewriteStyle: AIRewriteStyle
    public var isOpen: Bool
    public var selectedText: String?
    public var targetRect: SurfaceRect?
    public var isEditableTarget: Bool
    public var supportsRichText: Bool
    public var autoFocusFirstOption: Bool
    public var rimBlurEnabled: Bool
    public var actions: [SelectionAction]
    public var navigationStack: [SelectionHUDNavigationLevel]
    public var customPromptText: String
    public var isProcessingAI: Bool
    public var autoDetectEnabled: Bool
    public var disabledDetectorIds: [String]
    public var detectorPatternOverrides: [String: String]
    public var customTriggers: [SelectionMatchTrigger]
    public var primaryTooltip: PrimaryTooltipMatch?
    public var activeLifecyclePolicy: TooltipLifecyclePolicy
    public var usesCustomActions: Bool

    public var currentLevel: SelectionHUDNavigationLevel {
        navigationStack.last ?? .rootPill
    }

    public var isAtRoot: Bool {
        navigationStack.isEmpty
    }

    public var stackDepth: Int {
        navigationStack.count
    }

    public init(
        isEnabled: Bool = true,
        aiRewriteEnabled: Bool = false,
        favoriteRewriteStyle: AIRewriteStyle = .rewrite,
        isOpen: Bool = false,
        selectedText: String? = nil,
        targetRect: SurfaceRect? = nil,
        isEditableTarget: Bool = false,
        supportsRichText: Bool = false,
        autoFocusFirstOption: Bool = false,
        rimBlurEnabled: Bool = true,
        actions: [SelectionAction] = [],
        navigationStack: [SelectionHUDNavigationLevel] = [],
        customPromptText: String = "",
        isProcessingAI: Bool = false,
        autoDetectEnabled: Bool = true,
        disabledDetectorIds: [String] = [],
        detectorPatternOverrides: [String: String] = [:],
        customTriggers: [SelectionMatchTrigger] = [],
        primaryTooltip: PrimaryTooltipMatch? = nil,
        activeLifecyclePolicy: TooltipLifecyclePolicy = .defaultSelection,
        usesCustomActions: Bool = false
    ) {
        self.isEnabled = isEnabled
        self.aiRewriteEnabled = aiRewriteEnabled
        self.favoriteRewriteStyle = favoriteRewriteStyle
        self.isOpen = isOpen
        self.selectedText = selectedText
        self.targetRect = targetRect
        self.isEditableTarget = isEditableTarget
        self.supportsRichText = supportsRichText
        self.autoFocusFirstOption = autoFocusFirstOption
        self.rimBlurEnabled = rimBlurEnabled
        self.actions = SelectionAction.sanitizeGroupHierarchy(actions)
        self.navigationStack = navigationStack
        self.customPromptText = customPromptText
        self.isProcessingAI = isProcessingAI
        self.autoDetectEnabled = autoDetectEnabled
        self.disabledDetectorIds = disabledDetectorIds
        self.detectorPatternOverrides = detectorPatternOverrides
        self.customTriggers = customTriggers
        self.primaryTooltip = primaryTooltip
        self.activeLifecyclePolicy = activeLifecyclePolicy
        self.usesCustomActions = usesCustomActions
    }

    private enum CodingKeys: String, CodingKey {
        case isEnabled
        case aiRewriteEnabled
        case favoriteRewriteStyle
        case isOpen
        case selectedText
        case targetRect
        case isEditableTarget
        case supportsRichText
        case autoFocusFirstOption
        case rimBlurEnabled
        case actions
        case navigationStack
        case customPromptText
        case isProcessingAI
        case autoDetectEnabled
        case disabledDetectorIds
        case detectorPatternOverrides
        case customTriggers
        case primaryTooltip
        case activeLifecyclePolicy
        case usesCustomActions
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.isEnabled = try container.decodeIfPresent(Bool.self, forKey: .isEnabled) ?? true
        self.aiRewriteEnabled = try container.decodeIfPresent(Bool.self, forKey: .aiRewriteEnabled) ?? false
        self.favoriteRewriteStyle = try container.decodeIfPresent(AIRewriteStyle.self, forKey: .favoriteRewriteStyle) ?? .rewrite
        self.isOpen = try container.decodeIfPresent(Bool.self, forKey: .isOpen) ?? false
        self.selectedText = try container.decodeIfPresent(String.self, forKey: .selectedText)
        self.targetRect = try container.decodeIfPresent(SurfaceRect.self, forKey: .targetRect)
        self.isEditableTarget = try container.decodeIfPresent(Bool.self, forKey: .isEditableTarget) ?? false
        self.supportsRichText = try container.decodeIfPresent(Bool.self, forKey: .supportsRichText) ?? false
        self.autoFocusFirstOption = try container.decodeIfPresent(Bool.self, forKey: .autoFocusFirstOption) ?? false
        self.rimBlurEnabled = try container.decodeIfPresent(Bool.self, forKey: .rimBlurEnabled) ?? true
        let decodedActions = try container.decodeIfPresent([SelectionAction].self, forKey: .actions) ?? []
        self.actions = SelectionAction.sanitizeGroupHierarchy(decodedActions)
        self.navigationStack = try container.decodeIfPresent([SelectionHUDNavigationLevel].self, forKey: .navigationStack) ?? []
        self.customPromptText = try container.decodeIfPresent(String.self, forKey: .customPromptText) ?? ""
        self.isProcessingAI = try container.decodeIfPresent(Bool.self, forKey: .isProcessingAI) ?? false
        self.autoDetectEnabled = try container.decodeIfPresent(Bool.self, forKey: .autoDetectEnabled) ?? true
        self.disabledDetectorIds = try container.decodeIfPresent([String].self, forKey: .disabledDetectorIds) ?? []
        self.detectorPatternOverrides = try container.decodeIfPresent([String: String].self, forKey: .detectorPatternOverrides) ?? [:]
        self.customTriggers = try container.decodeIfPresent([SelectionMatchTrigger].self, forKey: .customTriggers) ?? []
        self.primaryTooltip = try container.decodeIfPresent(PrimaryTooltipMatch.self, forKey: .primaryTooltip)
        self.activeLifecyclePolicy = try container.decodeIfPresent(TooltipLifecyclePolicy.self, forKey: .activeLifecyclePolicy) ?? .defaultSelection
        self.usesCustomActions = try container.decodeIfPresent(Bool.self, forKey: .usesCustomActions) ?? false
    }
}
