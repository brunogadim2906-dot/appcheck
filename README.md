# AppCheck

App iOS de checklists e lembretes rápidos.

- **Parte 1** — checklists, grupos, drag n' drop, percentual de conclusão e prazos.
- **Parte 2** — lembretes rápidos com notificações locais.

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

No primeiro uso o app cria checklists de exemplo ("Casa" e "Compras no
mercado") para não abrir vazio. Lembretes não são criados de exemplo — eles
agendariam notificações que o usuário não pediu.

O app tem duas abas: **Listas** e **Lembretes**.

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

### Lembretes
- Criação em dois toques: um campo "Lembrar de…" fixo no topo e atalhos de
  **5 / 10 / 15 / 30 min e 1 h**. Escreveu, tocou no atalho, está agendado.
- O atalho usado por último fica preenchido e é o que a tecla **return**
  dispara — repetir o mesmo tipo de lembrete custa um toque.
- "Data e hora" abre um editor com atalhos ("Em 1 hora", "Hoje 18:00",
  "Amanhã 09:00", "Em 1 semana") antes do seletor de data.
- Editar, concluir, adiar (5 min a 1 h) e excluir; lista agrupada em
  Atrasados / Hoje / Amanhã / Próximos / Concluídos.
- O rodapé do editor diz em texto quais avisos vão sair, para não ter surpresa.

### Notificações
Cada lembrete gera até três avisos locais:

| Quando | Texto |
| --- | --- |
| X min antes | `[nome]` · "Faltam 15 minutos!" |
| Às 8h do dia (se for para outro dia) | `[nome]` · "É hoje às 14:30" |
| No horário | `[nome]` · "É agora! (14:30)" |

- A antecedência é escolhida sozinha pelo app conforme a distância do lembrete
  (nada de "faltam 15 minutos" num lembrete de 5 minutos), e pode ser trocada
  no editor.
- Segurando a notificação aparecem as ações **Adiar 10 min** e **Concluir**,
  que já atualizam o lembrete sem abrir o app.
- A permissão é pedida no primeiro lembrete criado, não na abertura do app. Se
  for negada, a lista mostra um aviso com atalho para os Ajustes.
- Na abertura, o app reagenda o que está pendente (cobre restauração de backup
  ou permissão concedida depois).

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
│   ├── Reminder.swift         # lembrete + formatação de horário
│   ├── Orderable.swift        # helpers de reordenação (sortIndex)
│   └── Schedule.swift         # formatação e estado dos prazos
├── Data/SampleData.swift      # conteúdo de exemplo do primeiro uso
├── Support/
│   ├── Theme.swift            # tokens visuais monocromáticos
│   └── Notifications/         # agendamento e ações das notificações
└── Views/
    ├── RootView.swift         # abas Listas / Lembretes
    ├── Home/                  # lista de grupos e checklists
    ├── Checklist/             # detalhe da checklist
    ├── Reminders/             # lembretes + compositor rápido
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
- Datas de checklist são só dia (sem horário) e o prazo é comparado por dia.
  Lembrete é o contrário: tem hora e minuto, porque é o que define o aviso.
- Lembretes são entidades independentes das checklists. Amarrar um lembrete a
  um item é fácil de acrescentar depois, mas mistura duas ideias que hoje
  funcionam bem separadas.
- O aviso "É hoje às xx:xx" sai às 8h. Se o lembrete for antes das 8h30, esse
  aviso é pulado (não faz sentido avisar quase em cima da hora).

## Fora deste escopo (próximas partes)

- Lembretes recorrentes (todo dia, toda segunda) e som/tom customizado.
- Notificação para prazos de checklist e de item — hoje só lembretes notificam.
- Busca, filtros e ordenação automática (por prazo, por pendentes).
- Itens recorrentes, subitens, anexos.
- Sincronização entre dispositivos (iCloud/CloudKit), widgets, App Icon
  definitivo e identidade visual.
