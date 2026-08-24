# AppCheck

App iOS de checklists e listas rápidas. Escopo inicial (parte 1): criação e
gestão de checklists, grupos, reordenação por drag n' drop, percentual de
conclusão e prazos.

Visual propositalmente **monocromático** (preto e branco / tons de cinza do
sistema), já que ainda não existe identidade visual. Tudo usa cores semânticas
do iOS, então light e dark mode funcionam sem ajuste.

## Como abrir

1. Xcode 16 ou superior (o projeto usa grupos sincronizados com o sistema de
   arquivos, então basta criar arquivos dentro de `AppCheck/` — não precisa
   editar o `.xcodeproj`).
2. Abra `AppCheck.xcodeproj`.
3. Em *Signing & Capabilities*, selecione seu time (o bundle id atual é
   `com.appcheck.AppCheck`, provisório).
4. Rode em um simulador iOS 17+.

No primeiro uso o app cria um conteúdo de exemplo ("Casa" e "Compras no
mercado") para não abrir vazio.

## O que já está implementado

### Checklists
- Criar, editar e excluir listas (título, observações, grupo e datas).
- Adição rápida de itens: campo no fim da lista que mantém o foco para digitar
  vários itens em sequência.
- Marcar/desmarcar item, marcar todos, desmarcar todos.
- Excluir por swipe, por menu de contexto ou pelo modo de edição.

### Grupos
- Criar, renomear e excluir grupos.
- Ao excluir um grupo com listas, o app pergunta: excluir tudo ou manter as
  listas movendo elas para "Sem grupo".
- Mover uma lista entre grupos pelo menu de contexto ("Mover para") ou pelo
  editor da lista.
- Tela "Gerenciar grupos" (menu **+** na home) para reordenar os grupos.

### Drag n' drop
- Reordenação de itens dentro da checklist.
- Reordenação de checklists dentro do grupo (e dentro de "Sem grupo").
- Reordenação dos grupos na tela de gerenciamento.
- A ordem é persistida em `sortIndex` em cada entidade.

### Progresso
- Anel de progresso com percentual em cada linha da home.
- Barra de progresso + "X% concluído · N de M" no detalhe da lista.
- Percentual agregado por grupo no cabeçalho da seção.

### Datas
- Tanto a checklist quanto cada item aceitam **prazo final** e/ou **data de
  início**. Só o prazo = data limite; os dois = período.
- O badge de prazo resume o estado: "Vence hoje", "Vence em 3 dias",
  "Atrasado 2 dias · 12/03", "12/03 → 20/03", "Concluído".
- Como não há cor, o atraso aparece como badge preenchido e em negrito.

## Estrutura

```
AppCheck/
├── AppCheckApp.swift          # entrada do app + ModelContainer
├── Models/
│   ├── Checklist.swift        # checklist + progresso
│   ├── ChecklistGroup.swift   # grupo + progresso agregado
│   ├── ChecklistItem.swift    # item
│   ├── Orderable.swift        # helpers de reordenação (sortIndex)
│   └── Schedule.swift         # formatação e estado dos prazos
├── Data/SampleData.swift      # conteúdo de exemplo do primeiro uso
├── Support/Theme.swift        # tokens visuais monocromáticos
└── Views/
    ├── RootView.swift
    ├── Home/                  # lista de grupos e checklists
    ├── Checklist/             # detalhe da checklist
    ├── Editors/               # sheets de criação/edição
    ├── Groups/                # gerenciamento de grupos
    └── Components/            # anel, barra, badge de prazo, editor de datas
```

Persistência: **SwiftData** (iOS 17+), banco local no dispositivo.

## Decisões e premissas

- A hierarquia é **Grupo → Checklist → Item**. No exemplo do escopo ("grupo
  Casa com limpar banheiro, arrumar quarto"), isso vira o grupo "Casa" com a
  lista "Faxina do fim de semana" e esses itens dentro. Listas sem grupo
  continuam funcionando, então dá para usar o app de forma plana também.
- Drag n' drop faz **reordenação**. Arrastar uma lista de um grupo para outro
  é feito pelo menu "Mover para" — é mais confiável do que arrastar entre
  seções e evita mover a lista errada sem querer.
- Datas são só dia (sem horário) e o prazo é comparado por dia.

## Fora deste escopo (próximas partes)

- Lembretes/notificações locais (a descrição cita lembretes, mas as funções
  desta parte são só de checklist).
- Busca, filtros e ordenação automática (por prazo, por pendentes).
- Itens recorrentes, subitens, anexos.
- Sincronização entre dispositivos (iCloud/CloudKit), widgets, App Icon
  definitivo e identidade visual.
