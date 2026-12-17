#import "meu-template.typ": *

#set text(lang: "pt", region: "BR")

#show: meu-template.with(
  ratio: "16-9",
  theme: rgb("#016521"),
  font: "Jetbrains Monaspace",
  font-size: 18pt,
  link-style: "color",
  show-progress: true,
  show-kicker: true,
)

#front-slide(
  title: "Avaliação do Impacto do Time-Aware Shaping na Latência de Tráfego Crítico Modelado a partir de OPC UA PubSub: um Estudo Simulado no INET",
  authors: "Lucas Silva de Oliveira",
  info: [Tópicos Especiais em Computação Inteligente I],
  back-color: rgb("#e5ffe0"),
)

#table-of-contents(title: "Sumário")

#title-slide(back-color: rgb("#88d38d"))[
  Experimentos 2
]

#slide[
  == Contexto: Convergência IT/OT e Indústria 4.0

  - *Desafio:* Substituir barramentos proprietários (PROFINET, EtherCAT, POWERLINK) por uma rede aberta e unificada @10506350 @s22041638.

  - *Pilha:*
    + *OPC UA PubSub (OPC 10000-14):* Comunicação cíclica de baixo _overhead_, desacoplada do modelo Cliente/Servidor @opcua_part14.
    + *TSN IEEE 802.1Qbv (TAS):* Escalonamento temporal de portas (_Gate Control List_ — GCL) para garantir latência limitada @s22041638.
]

#slide[
  == A Lacuna

  - *Gap Normativo (OPC 10000-14 / Part 82):* O PubSub define `PublishingInterval` e `PriorityLabel`, mas não prescreve como acoplar a fase da aplicação à GCL do switch @opcua_part14 @opcua_part82.

  - *Dependência dos Endpoints e Sincronia:* Denzler et al. @Denzler e Liu et al. @10549887 alertam que o software do nó final e o desvio de relógio (gPTP) comprometem as garantias ponta a ponta.

  - *Pergunta Central:* O que acontece quando ativamos o TAS, mas o fluxo crítico sofre *dessincronização de período* frente ao ciclo do gate?
]

#title-slide(back-color: rgb("#88d38d"))[
  Metodologia Experimental
]

#slide[
  == Topologia Estendida (`MyExtendedNetwork`)

  - *Ambiente:* OMNeT++ 6.4.0 + INET 4.6.0 (`TsnLinearNetwork` estendida).

  - *Três Clientes em Enlaces Full-Duplex (EthernetLink):*
    + `client1`: Tráfego concorrente *best-effort* principal (`server.app[0]`, 1500 B, `exponential(200us)`, ~60 Mbps, PCP 0).
    + `client2`: Fluxo crítico OPC UA PubSub modelado (`server.app[1]`, porta UDP 1001, 72 B, PCP 4).
    + `client3`: Fluxo concorrente adicional (`server.app[2]`).

  - *Switch TSN:* Escalonamento na saída para o `server` (ciclo TAS de 1,0 ms: 20 µs para PCP 4 / 980 µs para PCP 0).
]

#slide[
  == Cenários Avaliados e Rigor Estatístico

  - *50 repetições independentes (`repeat = 50`)*, 1 s por execução:
    + *Cenário A (Sem TAS):* `hasEgressTrafficShaping = false`, `client2` a 1,0 ms ($n = 50.000$).
    + *Cenário B (TAS Sincronizado):* TAS ativo, `client2` alinhado a 1,0 ms ($n = 50.000$).
    + *Cenário C (TAS Dessincronizado):* TAS ativo (ciclo 1,0 ms), `client2` a *1,1 ms* ($n = 45.450$).

  - *Métricas:* `meanBitLifeTimePerPacket` (µs) e *jitter* (desvio padrão das diferenças consecutivas intra-execução).
]

#title-slide(back-color: rgb("#88d38d"))[
  Resultados e Discussão
]

#slide[
  == Tabela Comparativa (50 Execuções)

  #align(center + horizon)[
    #figure(
      image("img/tabela_final.png", width: 92%),
      caption: [Estatísticas descritivas da latência do fluxo crítico (µs).],
    )
  ]
]

#slide[
  == Série Temporal da Latência (A × B × C)

  #grid(
    columns: (1.4fr, 1fr),
    gutter: 12pt,
    [
      #figure(
        image("img/serie_temporal.png", width: 100%),
        caption: [Latência por pacote nas 50 execuções.],
      )
    ],
    [
      - *A (Sem TAS):* Picos até 891,26 µs por bloqueio de quadros MTU (1500 B).

      - *B (TAS Sinc.):* Constante em *11,62 µs*, sem dispersão.

      - *C (TAS Dessinc.):* Aumento gradual até *906,68 µs* quando o pacote perde a janela de 20 µs.
    ],
  )
]

#slide[
  == Distribuição (ECDF / Histograma) e Boxplot

  #grid(
    columns: (1.25fr, 1fr),
    gutter: 12pt,
    [
      #figure(
        image("img/ecdf_hist.png", width: 100%),
        caption: [ECDF e histograma da latência.],
      )
    ],
    [
      #figure(
        image("img/boxplot.png", width: 100%),
        caption: [Boxplot comparativo por cenário.],
      )
    ],
  )
]

#slide[
  == Jitter e Degradação Patológica

  #grid(
    columns: (1.35fr, 1fr),
    gutter: 12pt,
    [
      #figure(
        image("img/jitter.png", width: 100%),
        caption: [Diferença entre latências consecutivas intra-execução.],
      )
    ],
    [
      - *Cenário B:* Jitter nulo (*0,000 µs*).
      - *Cenário A:* Média 76,86 µs, jitter 89,72 µs.
      - *Cenário C:* Média salta para *456,78 µs*, p99 em *905,81 µs* e jitter em *298,37 µs* (>3,3× pior que sem TAS!).
      - Sem sincronismo, a porta fechada retém o pacote até o ciclo seguinte.
    ],
  )
]

#title-slide(back-color: rgb("#88d38d"))[
  Conclusão e Trabalhos Futuros
]

#slide[
  == Conclusões Principais

  - *TAS não é plug-and-play:* Isola perfeitamente o tráfego crítico sob sincronia estrita (0 µs de jitter), mas degrada drasticamente a rede sob desalinhamento de 10% (p99 de 905,81 µs).

  - *Co-design Obrigatório:* A convergência OPC UA PubSub + TSN exige sincronização de relógio por hardware (*IEEE 802.1AS*) e controle centralizado (*IEEE 802.1Qcc*) alinhando `PublishingInterval` e GCL.

  - *Trabalhos Futuros:* Integração com pilha real `open62541`.
]

#let bib = bibliography("bibliography.bib")
#bibliography-slide(bib, title: "Referências")

