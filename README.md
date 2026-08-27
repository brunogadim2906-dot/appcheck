# AppCheck

App iOS de checklists e lembretes rápidos.

- **Parte 1** — checklists, grupos, drag n' drop, percentual de conclusão e prazos.
- **Parte 2** — lembretes rápidos com notificações locais.
- **Parte 3** — organizador de gastos com divisão entre pessoas e PDF por pessoa.

## Identidade visual (temporária)

Direção: **sala escura**. Vidro fosco flutuando sobre uma aurora. A regra que
segura tudo: **o lime é luz, não é tinta**. Ele vaza difuso no fundo e acende
só o que é acionável — botão principal, ícone de ação, item marcado,
progresso, foco. Nenhuma superfície da interface é pintada de verde.

### Onde o lime aparece (e só aqui)

| Aceso | Apagado |
| --- | --- |
| aurora do fundo (difusa) | cartões, linhas, cabeçalhos |
| botão principal da tela | botões secundários e "Cancelar" |
| ícone de ação (`+`, adicionar) | ícones de navegação e chevrons |
| caixa marcada, com halo | caixa vazia |
| anel e barra de progresso | trilhos |
| aba ativa e anel de foco | abas inativas |
| etiqueta de prazo chegando (só o ícone) | as outras etiquetas |

### Tokens

| Token | Claro | Escuro | Uso |
| --- | --- | --- | --- |
| `lime` | `#A7F176` | `#A7F176` | a luz |
| `limeInk` | `#356B14` | `#A7F176` | lime como texto/ícone |
| `limeWash` | lime 16% | lime 12% | estado ativo, foco |
| `limeLine` | verde 40% | lime 30% | fio do que está aceso |
| `ground` | `#F2F3F0` | `#070907` | a sala, atrás da aurora |
| `panel` | branco 72% | branco 4.8% | vidro |
| `glassLine` | tinta 7% | branco 9% | borda do vidro |
| `ink` | `#0D110C` | `#ECEFEA` | texto |
| `inkSoft` | `#5A625A` | `#959D93` | texto secundário |
| `danger` | `#BE3225` | `#FF7B69` | atraso e exclusão |

O vidro real vem de `.ultraThinMaterial` no app e de `backdrop-filter` na web;
as cores de painel são o apoio por baixo. As barras de navegação e abas são
transparentes de propósito, para a aurora atravessar.

### Tipografia em três vozes

| Voz | App | Web | Onde |
| --- | --- | --- | --- |
| display | SF Pro Heavy, tracking apertado | Bricolage Grotesque | títulos de tela, números grandes |
| interface | SF Pro | Manrope | linhas de lista, corpo |
| dados | SF Mono | DM Mono | dinheiro, datas, percentuais, rótulos |

### Movimento

- A aurora **respira** em 8s (16s na web), sem nunca chamar atenção.
- Alerta de lembrete vencido pulsa o halo em 3,4s.
- Ícone do estado vazio respira em 4,5s.
- Marcar item: mola com overshoot e um flash de halo.
- Entrada de tela com revelação escalonada.
- Tudo respeita "reduzir movimento" — a aurora congela junto.

Tokens em `AppCheck/Support/Theme.swift`, escala tipográfica e utilitários de
brilho em `Typography.swift`, o fundo em `AuroraBackground.swift` e as barras
do sistema em `Appearance.swift`. A skill `frontend-design` usada nesta
direção está em `.claude/skills/frontend-design/`.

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
