import Foundation

/// Dinheiro é sempre guardado em centavos (Int). Evita o erro de arredondamento
/// do Double, que numa divisão de conta aparece rápido.
enum Money {
    static var currencyCode: String {
        Locale.current.currency?.identifier ?? "BRL"
    }

    /// "R$ 200,00"
    static func string(_ cents: Int) -> String {
        let value = Decimal(cents) / 100
        return value.formatted(.currency(code: currencyCode))
    }

    static func decimal(_ cents: Int) -> Decimal {
        Decimal(cents) / 100
    }

    static func cents(_ value: Decimal) -> Int {
        let scaled = NSDecimalNumber(decimal: value * 100)
        return Int(scaled.doubleValue.rounded())
    }

    /// Divide `cents` entre `count` pessoas distribuindo a sobra de centavos
    /// para os primeiros — assim a soma das partes bate com o total.
    static func shares(_ cents: Int, among count: Int) -> [Int] {
        guard count > 0 else { return [] }
        let base = cents / count
        let remainder = cents % count
        return (0..<count).map { base + ($0 < remainder ? 1 : 0) }
    }
}
