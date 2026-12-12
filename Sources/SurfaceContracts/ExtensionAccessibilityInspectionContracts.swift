import Foundation

/// Privacy-preserving, metadata-only snapshot of the currently focused or visible
/// secure input / OS authentication prompt. Never carries password values or webpage URLs.
public struct HostSecureFieldContext: Codable, Equatable, Sendable {
    public let isActive: Bool
    public let promptKind: String
    public let ownerBundleId: String
    public let ownerAppName: String
    public let ownerPid: Int32
    public let frontmostBundleId: String
    public let frontmostAppName: String
    public let signingKind: String
    public let signingIdentifier: String?
    public let containerRole: String?
    public let crossedWebArea: Bool
    public let webContext: String
    public let extensionOrigin: String?
    public let urlFragment: String?
    public let fieldIdentifier: String?
    public let soleSecureFieldInContainer: Bool
    public let windowTitle: String?
    public let elementRect: SurfaceRect?
    public let osBiometricsAvailable: Bool
    public let osBiometricsSource: String?

    public init(
        isActive: Bool,
        promptKind: String = "none",
        ownerBundleId: String = "",
        ownerAppName: String = "",
        ownerPid: Int32 = 0,
        frontmostBundleId: String = "",
        frontmostAppName: String = "",
        signingKind: String = "unknown",
        signingIdentifier: String? = nil,
        containerRole: String? = nil,
        crossedWebArea: Bool = false,
        webContext: String = "none",
        extensionOrigin: String? = nil,
        urlFragment: String? = nil,
        fieldIdentifier: String? = nil,
        soleSecureFieldInContainer: Bool = false,
        windowTitle: String? = nil,
        elementRect: SurfaceRect? = nil,
        osBiometricsAvailable: Bool = false,
        osBiometricsSource: String? = nil
    ) {
        self.isActive = isActive
        self.promptKind = promptKind
        self.ownerBundleId = ownerBundleId
        self.ownerAppName = ownerAppName
        self.ownerPid = ownerPid
        self.frontmostBundleId = frontmostBundleId
        self.frontmostAppName = frontmostAppName
        self.signingKind = signingKind
        self.signingIdentifier = signingIdentifier
        self.containerRole = containerRole
        self.crossedWebArea = crossedWebArea
        self.webContext = webContext
        self.extensionOrigin = extensionOrigin
        self.urlFragment = urlFragment
        self.fieldIdentifier = fieldIdentifier
        self.soleSecureFieldInContainer = soleSecureFieldInContainer
        self.windowTitle = windowTitle
        self.elementRect = elementRect
        self.osBiometricsAvailable = osBiometricsAvailable
        self.osBiometricsSource = osBiometricsSource
    }

    public func withBiometrics(available: Bool, source: String?) -> HostSecureFieldContext {
        HostSecureFieldContext(
            isActive: isActive,
            promptKind: promptKind,
            ownerBundleId: ownerBundleId,
            ownerAppName: ownerAppName,
            ownerPid: ownerPid,
            frontmostBundleId: frontmostBundleId,
            frontmostAppName: frontmostAppName,
            signingKind: signingKind,
            signingIdentifier: signingIdentifier,
            containerRole: containerRole,
            crossedWebArea: crossedWebArea,
            webContext: webContext,
            extensionOrigin: extensionOrigin,
            urlFragment: urlFragment,
            fieldIdentifier: fieldIdentifier,
            soleSecureFieldInContainer: soleSecureFieldInContainer,
            windowTitle: windowTitle,
            elementRect: elementRect,
            osBiometricsAvailable: available,
            osBiometricsSource: source
        )
    }

    enum CodingKeys: String, CodingKey {
        case isActive = "is_active"
        case camelIsActive = "isActive"
        case promptKind = "prompt_kind"
        case camelPromptKind = "promptKind"
        case ownerBundleId = "owner_bundle_id"
        case camelOwnerBundleId = "ownerBundleId"
        case ownerAppName = "owner_app_name"
        case camelOwnerAppName = "ownerAppName"
        case ownerPid = "owner_pid"
        case camelOwnerPid = "ownerPid"
        case frontmostBundleId = "frontmost_bundle_id"
        case camelFrontmostBundleId = "frontmostBundleId"
        case frontmostAppName = "frontmost_app_name"
        case camelFrontmostAppName = "frontmostAppName"
        case signingKind = "signing_kind"
        case camelSigningKind = "signingKind"
        case signingIdentifier = "signing_identifier"
        case camelSigningIdentifier = "signingIdentifier"
        case containerRole = "container_role"
        case camelContainerRole = "containerRole"
        case crossedWebArea = "crossed_web_area"
        case camelCrossedWebArea = "crossedWebArea"
        case webContext = "web_context"
        case camelWebContext = "webContext"
        case extensionOrigin = "extension_origin"
        case camelExtensionOrigin = "extensionOrigin"
        case urlFragment = "url_fragment"
        case camelUrlFragment = "urlFragment"
        case fieldIdentifier = "field_identifier"
        case camelFieldIdentifier = "fieldIdentifier"
        case soleSecureFieldInContainer = "sole_secure_field_in_container"
        case camelSoleSecureFieldInContainer = "soleSecureFieldInContainer"
        case windowTitle = "window_title"
        case camelWindowTitle = "windowTitle"
        case elementRect = "element_rect"
        case camelElementRect = "elementRect"
        case osBiometricsAvailable = "os_biometrics_available"
        case camelOsBiometricsAvailable = "osBiometricsAvailable"
        case osBiometricsSource = "os_biometrics_source"
        case camelOsBiometricsSource = "osBiometricsSource"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.isActive = try c.decodeIfPresent(Bool.self, forKey: .isActive)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelIsActive) ?? false
        self.promptKind = try c.decodeIfPresent(String.self, forKey: .promptKind)
            ?? c.decodeIfPresent(String.self, forKey: .camelPromptKind) ?? "none"
        self.ownerBundleId = try c.decodeIfPresent(String.self, forKey: .ownerBundleId)
            ?? c.decodeIfPresent(String.self, forKey: .camelOwnerBundleId) ?? ""
        self.ownerAppName = try c.decodeIfPresent(String.self, forKey: .ownerAppName)
            ?? c.decodeIfPresent(String.self, forKey: .camelOwnerAppName) ?? ""
        self.ownerPid = try c.decodeIfPresent(Int32.self, forKey: .ownerPid)
            ?? c.decodeIfPresent(Int32.self, forKey: .camelOwnerPid) ?? 0
        self.frontmostBundleId = try c.decodeIfPresent(String.self, forKey: .frontmostBundleId)
            ?? c.decodeIfPresent(String.self, forKey: .camelFrontmostBundleId) ?? ""
        self.frontmostAppName = try c.decodeIfPresent(String.self, forKey: .frontmostAppName)
            ?? c.decodeIfPresent(String.self, forKey: .camelFrontmostAppName) ?? ""
        self.signingKind = try c.decodeIfPresent(String.self, forKey: .signingKind)
            ?? c.decodeIfPresent(String.self, forKey: .camelSigningKind) ?? "unknown"
        self.signingIdentifier = try c.decodeIfPresent(String.self, forKey: .signingIdentifier)
            ?? c.decodeIfPresent(String.self, forKey: .camelSigningIdentifier)
        self.containerRole = try c.decodeIfPresent(String.self, forKey: .containerRole)
            ?? c.decodeIfPresent(String.self, forKey: .camelContainerRole)
        self.crossedWebArea = try c.decodeIfPresent(Bool.self, forKey: .crossedWebArea)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelCrossedWebArea) ?? false
        self.webContext = try c.decodeIfPresent(String.self, forKey: .webContext)
            ?? c.decodeIfPresent(String.self, forKey: .camelWebContext) ?? "none"
        self.extensionOrigin = try c.decodeIfPresent(String.self, forKey: .extensionOrigin)
            ?? c.decodeIfPresent(String.self, forKey: .camelExtensionOrigin)
        self.urlFragment = try c.decodeIfPresent(String.self, forKey: .urlFragment)
            ?? c.decodeIfPresent(String.self, forKey: .camelUrlFragment)
        self.fieldIdentifier = try c.decodeIfPresent(String.self, forKey: .fieldIdentifier)
            ?? c.decodeIfPresent(String.self, forKey: .camelFieldIdentifier)
        self.soleSecureFieldInContainer = try c.decodeIfPresent(Bool.self, forKey: .soleSecureFieldInContainer)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelSoleSecureFieldInContainer) ?? false
        self.windowTitle = try c.decodeIfPresent(String.self, forKey: .windowTitle)
            ?? c.decodeIfPresent(String.self, forKey: .camelWindowTitle)
        self.elementRect = try c.decodeIfPresent(SurfaceRect.self, forKey: .elementRect)
            ?? c.decodeIfPresent(SurfaceRect.self, forKey: .camelElementRect)
        self.osBiometricsAvailable = try c.decodeIfPresent(Bool.self, forKey: .osBiometricsAvailable)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelOsBiometricsAvailable) ?? false
        self.osBiometricsSource = try c.decodeIfPresent(String.self, forKey: .osBiometricsSource)
            ?? c.decodeIfPresent(String.self, forKey: .camelOsBiometricsSource)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(isActive, forKey: .isActive)
        try c.encode(promptKind, forKey: .promptKind)
        try c.encode(ownerBundleId, forKey: .ownerBundleId)
        try c.encode(ownerAppName, forKey: .ownerAppName)
        try c.encode(ownerPid, forKey: .ownerPid)
        try c.encode(frontmostBundleId, forKey: .frontmostBundleId)
        try c.encode(frontmostAppName, forKey: .frontmostAppName)
        try c.encode(signingKind, forKey: .signingKind)
        try c.encodeIfPresent(signingIdentifier, forKey: .signingIdentifier)
        try c.encodeIfPresent(containerRole, forKey: .containerRole)
        try c.encode(crossedWebArea, forKey: .crossedWebArea)
        try c.encode(webContext, forKey: .webContext)
        try c.encodeIfPresent(extensionOrigin, forKey: .extensionOrigin)
        try c.encodeIfPresent(urlFragment, forKey: .urlFragment)
        try c.encodeIfPresent(fieldIdentifier, forKey: .fieldIdentifier)
        try c.encode(soleSecureFieldInContainer, forKey: .soleSecureFieldInContainer)
        try c.encodeIfPresent(windowTitle, forKey: .windowTitle)
        try c.encodeIfPresent(elementRect, forKey: .elementRect)
        try c.encode(osBiometricsAvailable, forKey: .osBiometricsAvailable)
        try c.encodeIfPresent(osBiometricsSource, forKey: .osBiometricsSource)
    }
}

/// Metadata-only result emitted by the interactive element/window picker (`host_element_picked`).
public struct HostElementPickerResult: Codable, Equatable, Sendable {
    public let requestId: String
    public let cancelled: Bool
    public let eligible: Bool
    public let ineligibleReason: String?
    public let ownerBundleId: String?
    public let ownerAppName: String?
    public let ownerPid: Int32?
    public let signingKind: String?
    public let signingIdentifier: String?
    public let containerRole: String?
    public let webContext: String?
    public let extensionOrigin: String?
    public let urlFragment: String?
    public let fieldIdentifier: String?
    public let hasSecureField: Bool
    public let secureFieldCount: Int
    public let inferredSubmitStrategy: String?
    public let windowTitle: String?
    public let elementRect: SurfaceRect?

    public init(
        requestId: String,
        cancelled: Bool = false,
        eligible: Bool = false,
        ineligibleReason: String? = nil,
        ownerBundleId: String? = nil,
        ownerAppName: String? = nil,
        ownerPid: Int32? = nil,
        signingKind: String? = nil,
        signingIdentifier: String? = nil,
        containerRole: String? = nil,
        webContext: String? = nil,
        extensionOrigin: String? = nil,
        urlFragment: String? = nil,
        fieldIdentifier: String? = nil,
        hasSecureField: Bool = false,
        secureFieldCount: Int = 0,
        inferredSubmitStrategy: String? = nil,
        windowTitle: String? = nil,
        elementRect: SurfaceRect? = nil
    ) {
        self.requestId = requestId
        self.cancelled = cancelled
        self.eligible = eligible
        self.ineligibleReason = ineligibleReason
        self.ownerBundleId = ownerBundleId
        self.ownerAppName = ownerAppName
        self.ownerPid = ownerPid
        self.signingKind = signingKind
        self.signingIdentifier = signingIdentifier
        self.containerRole = containerRole
        self.webContext = webContext
        self.extensionOrigin = extensionOrigin
        self.urlFragment = urlFragment
        self.fieldIdentifier = fieldIdentifier
        self.hasSecureField = hasSecureField
        self.secureFieldCount = secureFieldCount
        self.inferredSubmitStrategy = inferredSubmitStrategy
        self.windowTitle = windowTitle
        self.elementRect = elementRect
    }

    enum CodingKeys: String, CodingKey {
        case requestId = "request_id"
        case camelRequestId = "requestId"
        case cancelled
        case eligible
        case ineligibleReason = "ineligible_reason"
        case camelIneligibleReason = "ineligibleReason"
        case ownerBundleId = "owner_bundle_id"
        case camelOwnerBundleId = "ownerBundleId"
        case ownerAppName = "owner_app_name"
        case camelOwnerAppName = "ownerAppName"
        case ownerPid = "owner_pid"
        case camelOwnerPid = "ownerPid"
        case signingKind = "signing_kind"
        case camelSigningKind = "signingKind"
        case signingIdentifier = "signing_identifier"
        case camelSigningIdentifier = "signingIdentifier"
        case containerRole = "container_role"
        case camelContainerRole = "containerRole"
        case webContext = "web_context"
        case camelWebContext = "webContext"
        case extensionOrigin = "extension_origin"
        case camelExtensionOrigin = "extensionOrigin"
        case urlFragment = "url_fragment"
        case camelUrlFragment = "urlFragment"
        case fieldIdentifier = "field_identifier"
        case camelFieldIdentifier = "fieldIdentifier"
        case hasSecureField = "has_secure_field"
        case camelHasSecureField = "hasSecureField"
        case secureFieldCount = "secure_field_count"
        case camelSecureFieldCount = "secureFieldCount"
        case inferredSubmitStrategy = "inferred_submit_strategy"
        case camelInferredSubmitStrategy = "inferredSubmitStrategy"
        case windowTitle = "window_title"
        case camelWindowTitle = "windowTitle"
        case elementRect = "element_rect"
        case camelElementRect = "elementRect"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.requestId = try c.decodeIfPresent(String.self, forKey: .requestId)
            ?? c.decodeIfPresent(String.self, forKey: .camelRequestId) ?? ""
        self.cancelled = try c.decodeIfPresent(Bool.self, forKey: .cancelled) ?? false
        self.eligible = try c.decodeIfPresent(Bool.self, forKey: .eligible) ?? false
        self.ineligibleReason = try c.decodeIfPresent(String.self, forKey: .ineligibleReason)
            ?? c.decodeIfPresent(String.self, forKey: .camelIneligibleReason)
        self.ownerBundleId = try c.decodeIfPresent(String.self, forKey: .ownerBundleId)
            ?? c.decodeIfPresent(String.self, forKey: .camelOwnerBundleId)
        self.ownerAppName = try c.decodeIfPresent(String.self, forKey: .ownerAppName)
            ?? c.decodeIfPresent(String.self, forKey: .camelOwnerAppName)
        self.ownerPid = try c.decodeIfPresent(Int32.self, forKey: .ownerPid)
            ?? c.decodeIfPresent(Int32.self, forKey: .camelOwnerPid)
        self.signingKind = try c.decodeIfPresent(String.self, forKey: .signingKind)
            ?? c.decodeIfPresent(String.self, forKey: .camelSigningKind)
        self.signingIdentifier = try c.decodeIfPresent(String.self, forKey: .signingIdentifier)
            ?? c.decodeIfPresent(String.self, forKey: .camelSigningIdentifier)
        self.containerRole = try c.decodeIfPresent(String.self, forKey: .containerRole)
            ?? c.decodeIfPresent(String.self, forKey: .camelContainerRole)
        self.webContext = try c.decodeIfPresent(String.self, forKey: .webContext)
            ?? c.decodeIfPresent(String.self, forKey: .camelWebContext)
        self.extensionOrigin = try c.decodeIfPresent(String.self, forKey: .extensionOrigin)
            ?? c.decodeIfPresent(String.self, forKey: .camelExtensionOrigin)
        self.urlFragment = try c.decodeIfPresent(String.self, forKey: .urlFragment)
            ?? c.decodeIfPresent(String.self, forKey: .camelUrlFragment)
        self.fieldIdentifier = try c.decodeIfPresent(String.self, forKey: .fieldIdentifier)
            ?? c.decodeIfPresent(String.self, forKey: .camelFieldIdentifier)
        self.hasSecureField = try c.decodeIfPresent(Bool.self, forKey: .hasSecureField)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelHasSecureField) ?? false
        self.secureFieldCount = try c.decodeIfPresent(Int.self, forKey: .secureFieldCount)
            ?? c.decodeIfPresent(Int.self, forKey: .camelSecureFieldCount) ?? 0
        self.inferredSubmitStrategy = try c.decodeIfPresent(String.self, forKey: .inferredSubmitStrategy)
            ?? c.decodeIfPresent(String.self, forKey: .camelInferredSubmitStrategy)
        self.windowTitle = try c.decodeIfPresent(String.self, forKey: .windowTitle)
            ?? c.decodeIfPresent(String.self, forKey: .camelWindowTitle)
        self.elementRect = try c.decodeIfPresent(SurfaceRect.self, forKey: .elementRect)
            ?? c.decodeIfPresent(SurfaceRect.self, forKey: .camelElementRect)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(requestId, forKey: .requestId)
        try c.encode(cancelled, forKey: .cancelled)
        try c.encode(eligible, forKey: .eligible)
        try c.encodeIfPresent(ineligibleReason, forKey: .ineligibleReason)
        try c.encodeIfPresent(ownerBundleId, forKey: .ownerBundleId)
        try c.encodeIfPresent(ownerAppName, forKey: .ownerAppName)
        try c.encodeIfPresent(ownerPid, forKey: .ownerPid)
        try c.encodeIfPresent(signingKind, forKey: .signingKind)
        try c.encodeIfPresent(signingIdentifier, forKey: .signingIdentifier)
        try c.encodeIfPresent(containerRole, forKey: .containerRole)
        try c.encodeIfPresent(webContext, forKey: .webContext)
        try c.encodeIfPresent(extensionOrigin, forKey: .extensionOrigin)
        try c.encodeIfPresent(urlFragment, forKey: .urlFragment)
        try c.encodeIfPresent(fieldIdentifier, forKey: .fieldIdentifier)
        try c.encode(hasSecureField, forKey: .hasSecureField)
        try c.encode(secureFieldCount, forKey: .secureFieldCount)
        try c.encodeIfPresent(inferredSubmitStrategy, forKey: .inferredSubmitStrategy)
        try c.encodeIfPresent(windowTitle, forKey: .windowTitle)
        try c.encodeIfPresent(elementRect, forKey: .elementRect)
    }
}
