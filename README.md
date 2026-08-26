# AppCheck

App iOS de checklists e lembretes rápidos.

- **Parte 1** — checklists, grupos, drag n' drop, percentual de conclusão e prazos.
- **Parte 2** — lembretes rápidos com notificações locais.
- **Parte 3** — organizador de gastos com divisão entre pessoas e PDF por pessoa.

## Identidade visual (temporária)

Direção: **marca-texto**. Tinta quase preta sobre papel frio, e o lime
**`#A7F176`** — o verde do rebrand da Affinity — usado como um marcador que
passa por cima do que importa. Nada de cor chapada em tela inteira: o lime é
sempre um **bloco**, e o que está escrito em cima dele é escuro. No tema
escuro o papel vira noite e o lime ganha permissão de ser texto — é a única
coisa que brilha ali.

| Token | Claro | Escuro | Uso |
| --- | --- | --- | --- |
| `lime` | `#A7F176` | `#A7F176` | o marcador: blocos, barras, seleção |
| `onLime` | `#0F150D` | `#0A0E08` | o que se escreve em cima do lime |
| `limeInk` | `#2E6211` | `#A7F176` | lime como texto e ícone |
| `limeWash` | `#E8FAD6` | lime 13% | campo em foco |
| `ground` | `#F1F3EA` | `#0A0E08` | papel |
| `panel` | `#FFFFFF` | `#121A0F` | cartões e linhas |
| `ink` | `#0F150D` | `#F0F5EA` | texto |
| `inkSoft` | `#59634E` | `#9FAC95` | texto secundário |
| `rule` | `#DCE1D2` | `#232E1E` | fios e trilhos |
| `danger` | `#C3362A` | `#FF7B69` | atraso e exclusão |

Os neutros têm viés verde de propósito — cinza puro ao lado do lime fica
sujo. Vermelho só aparece como estado, nunca como acento.

### Tipografia em três vozes

| Voz | App | Web | Onde |
| --- | --- | --- | --- |
| display | New York (serifa do sistema) | Instrument Serif | títulos de tela, números grandes |
| interface | SF Pro | Manrope | linhas de lista, corpo |
| dados | SF Mono | DM Mono | dinheiro, datas, percentuais, rótulos |

Rótulo de seção é mono em caixa alta, bem espaçado, com um fio que corre até
a borda — não um título em negrito. Número é sempre mono, para alinhar em
coluna. Título de tela é serifa grande, e é ela que dá o tom editorial.

### Forma e movimento

- Cartões com raio 22, controles 14, chips e botões em cápsula.
- Barra de progresso desenhada como passada de marcador: torta meio grau,
  cantos irregulares. O anel usa ponta reta, não arredondada.
- `timingCurve(.2,.7,.3,1)` em mudança de estado; mola com overshoot
  (`response .36 / damping .55`) no "pop" de marcar item.
- Na web, a carga da tela tem revelação escalonada e o fundo tem grão e um
  brilho lime no topo. Tudo respeita "reduzir movimento".

Os tokens vivem em `AppCheck/Support/Theme.swift`, a escala tipográfica em
`Typography.swift`, e as barras do sistema em `Appearance.swift`. A skill
`frontend-design` usada para esta direção está em
`.claude/skills/frontend-design/`.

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

O app tem três abas: **Listas**, **Lembretes** e **Gastos**.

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

### Organizador de gastos
- **Grupos de gastos** ("Praia — Ano Novo"): criar, editar, reordenar e excluir.
- **Pessoas** são só nomes dentro do grupo — sem conta, sem convite, sem e-mail.
  A folha de adicionar continua aberta ao dar "return", para cadastrar vários
  nomes seguidos. Uma delas pode ser marcada como "sou eu".
- **Gastos** com descrição, valor, data, quem pagou e **quem racha**. Quem está
  no grupo mas fora da lista de participantes não paga nada — é o caso da Marina
  no exemplo do churrasco.
- A divisão é igual entre os participantes, e a **sobra de centavos** vai para os
  primeiros da lista, então a soma das partes sempre bate com o total
  (R$ 100,00 ÷ 3 = 33,34 + 33,33 + 33,33).
- Valores são guardados em **centavos (Int)**, nunca em `Double`.
- Aba **Resumo**: total do grupo, saldo de cada pessoa (o que pagou menos o que
  lhe cabe) e um **acerto sugerido** — quem paga quanto para quem, no menor
  número de repasses.

### Lista de gastos por pessoa (PDF)
- Botão em cada pessoa gera a "lista dos seus gastos", que explica cada valor:

  > **Carnes pro churrasco** — R$ 50,00
  > R$ 200,00 ÷ 4 pessoas (Você, João, Daniela, Cláudio) = R$ 50,00
  > 12 de jan. de 2026 · pago por Você

- A tela mostra exatamente o que vai para o papel; o PDF é A4 preto e branco,
  desenhado com `UIGraphicsPDFRenderer`, e sai pela folha de compartilhamento
  do iOS (`ShareLink`).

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
│   ├── Money.swift            # centavos, formatação e divisão com sobra
│   ├── ExpenseGroup.swift     # grupo de gastos + saldos
│   ├── Person.swift           # pessoa dentro do grupo
│   ├── Expense.swift          # gasto + divisão entre participantes
│   ├── Statement.swift        # lista por pessoa + acerto sugerido
│   ├── Orderable.swift        # helpers de reordenação (sortIndex)
│   └── Schedule.swift         # formatação e estado dos prazos
├── Data/SampleData.swift      # conteúdo de exemplo do primeiro uso
├── Support/
│   ├── Theme.swift            # tokens visuais monocromáticos
│   ├── StatementPDF.swift     # desenho do PDF em A4
│   └── Notifications/         # agendamento e ações das notificações
└── Views/
    ├── RootView.swift         # abas Listas / Lembretes
    ├── Home/                  # lista de grupos e checklists
    ├── Checklist/             # detalhe da checklist
    ├── Reminders/             # lembretes + compositor rápido
    ├── Expenses/              # grupos, gastos, pessoas e a lista por pessoa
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
- Gasto divide **igual** entre os participantes. Divisão por peso, porcentagem
  ou valor exato por pessoa não entrou nesta parte — o campo "quem racha" já
  cobre o caso do escopo.
- Registrar **quem pagou** é opcional, mas é o que permite o saldo e o acerto.
  Sem isso a lista da pessoa mostra só quanto lhe cabe.
- Excluir uma pessoa a remove dos gastos em que ela entrava, e as divisões
  recalculam sozinhas — o valor por cabeça dos outros sobe.

## Fora deste escopo (próximas partes)

- Lembretes recorrentes (todo dia, toda segunda) e som/tom customizado.
- Divisão de gasto por peso/porcentagem e marcar repasse como pago.
- Moeda fixa na do aparelho — sem conversão nem multimoeda.
- Notificação para prazos de checklist e de item — hoje só lembretes notificam.
- Busca, filtros e ordenação automática (por prazo, por pendentes).
- Itens recorrentes, subitens, anexos.
- Sincronização entre dispositivos (iCloud/CloudKit), widgets, App Icon
  definitivo e identidade visual.
