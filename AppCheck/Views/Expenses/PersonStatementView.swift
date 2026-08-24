import SwiftUI
import SwiftData

/// A "lista dos seus gastos": o que a pessoa deve e, principalmente, por quê.
/// A tela mostra o mesmo conteúdo que vai para o PDF.
struct PersonStatementView: View {
    @Environment(\.dismiss) private var dismiss

    let person: Person
    let group: ExpenseGroup

    @State private var pdfURL: URL?
    @State private var exportFailed = false

    private var statement: Statement {
        Statement.build(for: person, in: group)
    }

    var body: some View {
        let statement = self.statement

        List {
            Section {
                VStack(alignment: .leading, spacing: 6) {
                    Text(group.name.uppercased())
                        .font(.caption2)
                        .tracking(1.2)
                        .foregroundStyle(Theme.inkSoft)
                    Text("Lista de gastos — \(person.displayName)")
                        .font(.title3)
                        .fontWeight(.bold)
                }
                .padding(.vertical, 4)
            }

            Section {
                LabeledContent("Total que cabe a você", value: Money.string(statement.totalShareCents))
                    .monospacedDigit()
                LabeledContent("Total que você pagou", value: Money.string(statement.totalPaidCents))
                    .monospacedDigit()
                HStack {
                    Text(statement.balanceCents < 0 ? "Tem a pagar" : (statement.balanceCents > 0 ? "Tem a receber" : "Situação"))
                        .fontWeight(.semibold)
                    Spacer()
                    Text(statement.balanceCents == 0 ? "Quite" : Money.string(abs(statement.balanceCents)))
                        .fontWeight(.semibold)
                        .monospacedDigit()
                }
            } header: {
                Text("Resumo")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(Theme.ink)
            }
            .textCase(nil)

            Section {
                if statement.lines.isEmpty {
                    Text("Nenhum gasto vinculado a \(person.displayName).")
                        .font(.footnote)
                        .foregroundStyle(Theme.inkSoft)
                }

                ForEach(statement.lines) { line in
                    VStack(alignment: .leading, spacing: 5) {
                        HStack(alignment: .firstTextBaseline) {
                            Text(line.title)
                                .font(.body)
                                .fontWeight(.medium)
                            Spacer(minLength: 8)
                            Text(Money.string(line.shareCents))
                                .font(.body)
                                .fontWeight(.semibold)
                                .monospacedDigit()
                        }

                        Text(line.explanation)
                            .font(.caption)
                            .monospacedDigit()
                            .foregroundStyle(Theme.inkSoft)

                        Text(detail(for: line))
                            .font(.caption2)
                            .foregroundStyle(Theme.inkSoft)
                    }
                    .padding(.vertical, 3)
                }
            } header: {
                Text("Gastos")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(Theme.ink)
            }
            .textCase(nil)

            Section {
                if let pdfURL {
                    ShareLink(item: pdfURL) {
                        Label("Compartilhar PDF", systemImage: "square.and.arrow.up")
                    }
                } else if exportFailed {
                    Label("Não foi possível gerar o PDF", systemImage: "exclamationmark.triangle")
                        .foregroundStyle(Theme.inkSoft)
                } else {
                    HStack(spacing: 8) {
                        ProgressView()
                        Text("Gerando PDF…")
                            .foregroundStyle(Theme.inkSoft)
                    }
                }
            } footer: {
                Text("O PDF tem exatamente o que está nesta tela, em A4 preto e branco.")
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Lista de gastos")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Concluído") { dismiss() }
            }
        }
        .task {
            await generatePDF()
        }
    }

    private func detail(for line: StatementLine) -> String {
        var parts = [ScheduleFormatter.longDate(line.date)]
        if let paidBy = line.paidByName {
            parts.append(line.personPaid ? "pago por você" : "pago por \(paidBy)")
        }
        if line.shareCents == 0 && line.personPaid {
            parts.append("você não entra na divisão")
        }
        return parts.joined(separator: " · ")
    }

    private func generatePDF() async {
        let statement = self.statement
        do {
            pdfURL = try StatementPDF.url(for: statement)
        } catch {
            exportFailed = true
        }
    }
}
