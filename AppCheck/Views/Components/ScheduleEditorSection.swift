import SwiftUI

/// Seção reaproveitada pelos editores: data inicial opcional + prazo final opcional.
/// Só uma data (final) = prazo. As duas = período.
struct ScheduleEditorSection: View {
    @Binding var startDate: Date?
    @Binding var dueDate: Date?

    private var calendar: Calendar { .current }
    private var today: Date { calendar.startOfDay(for: .now) }

    private var hasStart: Binding<Bool> {
        Binding(
            get: { startDate != nil },
            set: { isOn in
                if isOn {
                    startDate = min(today, dueDate ?? today)
                } else {
                    startDate = nil
                }
            }
        )
    }

    private var hasDue: Binding<Bool> {
        Binding(
            get: { dueDate != nil },
            set: { isOn in
                if isOn {
                    dueDate = max(today, startDate ?? today)
                } else {
                    dueDate = nil
                }
            }
        )
    }

    private var startValue: Binding<Date> {
        Binding(
            get: { startDate ?? today },
            set: { newValue in
                let day = calendar.startOfDay(for: newValue)
                startDate = day
                if let due = dueDate, due < day { dueDate = day }
            }
        )
    }

    private var dueValue: Binding<Date> {
        Binding(
            get: { dueDate ?? today },
            set: { newValue in
                let day = calendar.startOfDay(for: newValue)
                dueDate = day
                if let start = startDate, start > day { startDate = day }
            }
        )
    }

    var body: some View {
        Section {
            Toggle("Prazo final", isOn: hasDue)
            if dueDate != nil {
                DatePicker("Vence em", selection: dueValue, displayedComponents: .date)
            }

            Toggle("Data de início", isOn: hasStart)
            if startDate != nil {
                DatePicker("Começa em", selection: startValue, in: ...(dueDate ?? .distantFuture), displayedComponents: .date)
            }
        } header: {
            Text("Datas")
        } footer: {
            Text(footerText)
        }
    }

    private var footerText: String {
        switch (startDate, dueDate) {
        case (nil, nil):
            return "Opcional. Use só o prazo final para uma data limite, ou os dois para um período."
        case (nil, .some(let due)):
            return "Prazo final em \(ScheduleFormatter.longDate(due))."
        case (.some(let start), nil):
            return "Começa em \(ScheduleFormatter.longDate(start)), sem prazo final."
        case (.some(let start), .some(let due)):
            return "Período de \(ScheduleFormatter.longDate(start)) até \(ScheduleFormatter.longDate(due))."
        }
    }
}
