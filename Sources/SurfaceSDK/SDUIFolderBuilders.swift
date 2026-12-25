import Foundation
import SurfaceContracts

/// Convenience SDUI v2 builders for `mini_icon_grid`, `folder_grid`, and multi-widget Dock specs.
public extension ExtensionSDUINode {
    static func miniIconGridNode(
        id: String,
        columns: Int = 3,
        cells: [ExtensionSDUIMiniIconCell],
        tintHex: String? = nil,
        emptySymbol: String? = "folder",
        badgeCount: Int? = nil
    ) -> ExtensionSDUINode {
        .miniIconGrid(
            id: id,
            payload: ExtensionSDUIMiniIconGridPayload(
                columns: columns,
                cells: cells,
                tintHex: tintHex,
                emptySymbol: emptySymbol,
                badgeCount: badgeCount
            )
        )
    }

    static func folderGridNode(
        id: String,
        payload: ExtensionSDUIFolderGridPayload
    ) -> ExtensionSDUINode {
        .folderGrid(id: id, payload: payload)
    }
}

public extension ExtensionSDUIImageSource {
    static func fileIcon(path: String) -> ExtensionSDUIImageSource {
        ExtensionSDUIImageSource(kind: "file_icon", name: path, path: path)
    }

    static func sfSymbol(_ name: String) -> ExtensionSDUIImageSource {
        ExtensionSDUIImageSource(kind: "sf_symbol", name: name)
    }
}
