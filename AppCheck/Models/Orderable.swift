import Foundation

/// Qualquer entidade que o usuário possa reordenar com drag n' drop.
protocol Orderable: AnyObject {
    var sortIndex: Int { get set }
}

/// Aplica o resultado de um `.onMove` em uma lista já ordenada,
/// reescrevendo o `sortIndex` de todos os elementos.
func applyMove<T: Orderable>(_ items: [T], from source: IndexSet, to destination: Int) {
    var reordered = items
    reordered.move(fromOffsets: source, toOffset: destination)
    reindex(reordered)
}

/// Normaliza os índices para 0..n-1, na ordem do array recebido.
func reindex<T: Orderable>(_ items: [T]) {
    for (index, item) in items.enumerated() where item.sortIndex != index {
        item.sortIndex = index
    }
}

/// Próximo índice livre para inserir um elemento no fim da lista.
func nextSortIndex<T: Orderable>(in items: [T]) -> Int {
    (items.map(\.sortIndex).max() ?? -1) + 1
}
