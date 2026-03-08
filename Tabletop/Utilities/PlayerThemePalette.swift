import Foundation

enum PlayerThemePalette {
    static func theme(at index: Int) -> PlayerTheme {
        let themes = PlayerTheme.allCases
        guard !themes.isEmpty else { return .cobalt }
        return themes[index % themes.count]
    }
}
