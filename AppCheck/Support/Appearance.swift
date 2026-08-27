import UIKit

/// As barras do sistema (navegação e abas) não passam pelos modificadores do
/// SwiftUI, então a identidade entra nelas por aqui: papel no fundo, serifa
/// no título grande e o lime como cor de seleção.
enum Appearance {

    static func apply() {
        applyNavigationBar()
        applyTabBar()
    }

    private static func applyNavigationBar() {
        // Transparente de propósito: a aurora tem que atravessar a barra.
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundEffect = UIBlurEffect(style: .systemUltraThinMaterial)
        appearance.shadowColor = .clear

        appearance.largeTitleTextAttributes = [
            .font: display(size: 38),
            .foregroundColor: Theme.uiInk,
            .kern: -1.6
        ]
        appearance.titleTextAttributes = [
            .font: display(size: 18),
            .foregroundColor: Theme.uiInk,
            .kern: -0.5
        ]

        let button = UIBarButtonItemAppearance(style: .plain)
        button.normal.titleTextAttributes = [
            .font: mono(size: 13),
            .foregroundColor: Theme.uiLimeInk
        ]
        appearance.buttonAppearance = button
        appearance.doneButtonAppearance = button

        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        UINavigationBar.appearance().compactAppearance = appearance
        UINavigationBar.appearance().tintColor = Theme.uiLimeInk
    }

    private static func applyTabBar() {
        let appearance = UITabBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundEffect = UIBlurEffect(style: .systemUltraThinMaterial)
        appearance.shadowColor = .clear

        for item in [appearance.stackedLayoutAppearance,
                     appearance.inlineLayoutAppearance,
                     appearance.compactInlineLayoutAppearance] {
            item.normal.iconColor = Theme.uiInkFaint
            item.normal.titleTextAttributes = [
                .font: mono(size: 10),
                .foregroundColor: Theme.uiInkFaint
            ]
            item.selected.iconColor = Theme.uiLimeInk
            item.selected.titleTextAttributes = [
                .font: mono(size: 10),
                .foregroundColor: Theme.uiLimeInk
            ]
        }

        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }

    // MARK: - Fontes do sistema em outros desenhos

    private static func display(size: CGFloat) -> UIFont {
        font(size: size, weight: .heavy, design: .default)
    }

    private static func mono(size: CGFloat) -> UIFont {
        font(size: size, weight: .medium, design: .monospaced)
    }

    private static func font(size: CGFloat, weight: UIFont.Weight, design: UIFontDescriptor.SystemDesign) -> UIFont {
        let base = UIFont.systemFont(ofSize: size, weight: weight)
        guard let descriptor = base.fontDescriptor.withDesign(design) else { return base }
        return UIFont(descriptor: descriptor, size: size)
    }
}
