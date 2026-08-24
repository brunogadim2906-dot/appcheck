import Foundation
import UIKit

/// Desenha a "lista dos seus gastos" em PDF A4, em preto e branco.
enum StatementPDF {

    private static let pageSize = CGSize(width: 595, height: 842)
    private static let margin: CGFloat = 48

    static func url(for statement: Statement) throws -> URL {
        let data = render(statement)
        let safeName = statement.personName
            .replacingOccurrences(of: "/", with: "-")
            .replacingOccurrences(of: " ", with: "-")
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("gastos-\(safeName).pdf")
        try data.write(to: url, options: .atomic)
        return url
    }

    static func render(_ statement: Statement) -> Data {
        let renderer = UIGraphicsPDFRenderer(bounds: CGRect(origin: .zero, size: pageSize))

        return renderer.pdfData { context in
            context.beginPage()
            var y = margin

            y = draw(statement.groupName.uppercased(), font: .systemFont(ofSize: 10, weight: .semibold),
                     color: .darkGray, at: y, tracking: 1.4)
            y += 4
            y = draw("Lista de gastos — \(statement.personName)",
                     font: .systemFont(ofSize: 22, weight: .bold), at: y)
            y += 2
            y = draw("Gerado em \(dateFormatter.string(from: statement.generatedAt))",
                     font: .systemFont(ofSize: 10), color: .darkGray, at: y)
            y += 18

            y = rule(context, at: y)
            y += 14

            // Resumo
            y = draw("Resumo", font: .systemFont(ofSize: 12, weight: .semibold), at: y)
            y += 6
            y = drawPair("Total que cabe a você", Money.string(statement.totalShareCents), at: y)
            y = drawPair("Total que você pagou", Money.string(statement.totalPaidCents), at: y)
            y = drawPair(balanceLabel(statement), balanceValue(statement), at: y, bold: true)
            y += 16

            y = rule(context, at: y)
            y += 14

            y = draw("Gastos", font: .systemFont(ofSize: 12, weight: .semibold), at: y)
            y += 8

            for line in statement.lines {
                if y > pageSize.height - margin - 90 {
                    context.beginPage()
                    y = margin
                }
                y = drawLine(line, at: y)
                y += 12
            }

            if statement.lines.isEmpty {
                y = draw("Nenhum gasto vinculado a esta pessoa.",
                         font: .systemFont(ofSize: 11), color: .darkGray, at: y)
            }

            y += 6
            _ = rule(context, at: y)
            y += 12
            _ = draw("Gerado pelo AppCheck", font: .systemFont(ofSize: 9), color: .gray, at: y)
        }
    }

    // MARK: - Desenho

    private static func drawLine(_ line: StatementLine, at y: CGFloat) -> CGFloat {
        var cursor = y
        cursor = drawPair(line.title, Money.string(line.shareCents), at: cursor, bold: true)
        cursor = draw(line.explanation, font: .systemFont(ofSize: 10), color: .darkGray, at: cursor)

        var detail = dateFormatter.string(from: line.date)
        if let paidBy = line.paidByName {
            detail += line.personPaid ? " · pago por você" : " · pago por \(paidBy)"
        }
        if line.shareCents == 0 && line.personPaid {
            detail += " · você não entra na divisão"
        }
        cursor = draw(detail, font: .systemFont(ofSize: 10), color: .gray, at: cursor)
        return cursor
    }

    private static func drawPair(_ label: String, _ value: String, at y: CGFloat, bold: Bool = false) -> CGFloat {
        let font = UIFont.systemFont(ofSize: bold ? 12 : 11, weight: bold ? .semibold : .regular)
        let width = pageSize.width - margin * 2

        let valueAttributes: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: UIColor.black]
        let valueSize = (value as NSString).size(withAttributes: valueAttributes)
        (value as NSString).draw(
            at: CGPoint(x: margin + width - valueSize.width, y: y),
            withAttributes: valueAttributes
        )

        let labelAttributes: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: UIColor.black]
        let labelRect = CGRect(x: margin, y: y, width: width - valueSize.width - 12, height: 40)
        (label as NSString).draw(in: labelRect, withAttributes: labelAttributes)

        return y + max(valueSize.height, font.lineHeight) + 3
    }

    @discardableResult
    private static func draw(
        _ text: String,
        font: UIFont,
        color: UIColor = .black,
        at y: CGFloat,
        tracking: CGFloat = 0
    ) -> CGFloat {
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineBreakMode = .byWordWrapping

        var attributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: color,
            .paragraphStyle: paragraph
        ]
        if tracking > 0 { attributes[.kern] = tracking }

        let width = pageSize.width - margin * 2
        let string = NSAttributedString(string: text, attributes: attributes)
        let bounds = string.boundingRect(
            with: CGSize(width: width, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            context: nil
        )
        string.draw(with: CGRect(x: margin, y: y, width: width, height: ceil(bounds.height)),
                    options: [.usesLineFragmentOrigin, .usesFontLeading], context: nil)
        return y + ceil(bounds.height) + 2
    }

    private static func rule(_ context: UIGraphicsPDFRendererContext, at y: CGFloat) -> CGFloat {
        let path = UIBezierPath()
        path.move(to: CGPoint(x: margin, y: y))
        path.addLine(to: CGPoint(x: pageSize.width - margin, y: y))
        UIColor.lightGray.setStroke()
        path.lineWidth = 0.5
        path.stroke()
        return y
    }

    private static func balanceLabel(_ statement: Statement) -> String {
        if statement.balanceCents > 0 { return "Você tem a receber" }
        if statement.balanceCents < 0 { return "Você tem a pagar" }
        return "Situação"
    }

    private static func balanceValue(_ statement: Statement) -> String {
        if statement.balanceCents == 0 { return "Quite" }
        return Money.string(abs(statement.balanceCents))
    }

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = .current
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()
}
