import Foundation

/// Centralized notification identifiers shared across `SurfaceCore` and `SurfaceUI`.
public extension Notification.Name {
    static let archipelagoMenuBarRequestRefresh = Notification.Name("archipelago.menuBar.requestRefresh")
    static let archipelagoDockWidgetSimulateScroll = Notification.Name("archipelago.dockWidget.simulateScroll")
    static let appleScreenIsLocked = Notification.Name("com.apple.screenIsLocked")
    static let appleScreenIsUnlocked = Notification.Name("com.apple.screenIsUnlocked")
}
