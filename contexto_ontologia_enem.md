# Contexto do trabalho: ontologia da Matriz de Referência do ENEM e das questões da prova

## 1. O trabalho

**Disciplina e autoria**
- Disciplina de Ontologias e Grafos de Conhecimento, do professor João Paulo Andrade Almeida.
- Trabalho em dupla: Lorenzo Fiorot e Paula Monteverde.

**Opção escolhida: a 4 da especificação.**
- Produzir uma ontologia e implementá-la como grafo; aqui, um grafo de propriedades no **Neo4j**.
- Popular o A-box por importação de dados reais, no nível de instância.
- A ontologia é um **modelo de referência em OntoUML**, escrito na **Tonto**, a extensão do VS Code. A
  especificação recomenda a Tonto em vez do Visual Paradigm.

**O que a especificação exige do relatório**
- **Itens obrigatórios:**
  - definição de escopo, usos e usuários potenciais e questões de competência;
  - fontes usadas: especialistas do domínio envolvidos, materiais de referência e elementos reusados;
  - os diagramas, com a descrição de **cada classe e de cada associação**;
  - exemplos de instanciação em diagramas de grafos.
- **Método:** a especificação recomenda as práticas do **SABiO**. As fases são: propósito e requisitos; captura
  e formalização; projeto; implementação; testes.
- **Formato:** o modelo do CEUR de uma coluna (`sample-1col.tex`, no Overleaf), em português.

**Entrega e apresentação**
- **Entrega:** até **11/12, 23:59**, um `.zip` com o PDF e todos os artefatos (ontologia, consultas,
  implementação e dados de carga).
- **Seminários:** 04/12 e 11/12.

**A proposta** (`ontologia_jp/proposta.md`) foi escrita antes de a dupla conhecer os dados. Onde ela diverge
deste documento, vale este documento.

## 2. O cenário

O **ENEM** é aplicado pelo **INEP**. Dois conjuntos de informação compõem o domínio.

**A Matriz de Referência**, o documento do INEP que define o que o exame avalia:
- **5 eixos cognitivos**, "comuns a todas as áreas de conhecimento". Cada um tem um numeral (I a V), uma
  sigla, um nome e uma descrição.
- **4 áreas do conhecimento**, cada uma com a sua matriz:
  - Linguagens, Códigos e suas Tecnologias: 9 competências e 30 habilidades;
  - Matemática e suas Tecnologias: 7 competências e 30 habilidades;
  - Ciências da Natureza e suas Tecnologias: 8 competências e 30 habilidades;
  - Ciências Humanas e suas Tecnologias: 6 competências e 30 habilidades.
- **Competências de área:** numeradas dentro da área ("Competência de área 1", "2"…). Cada uma tem uma
  descrição e um grupo de habilidades.
- **Habilidades:** numeradas de H1 a H30 **dentro da área**, em sequência contínua pelas competências. Em
  Matemática:

  | Competência | Habilidades |
  |---|---|
  | C1 | H1–H5 |
  | C2 | H6–H9 |
  | C3 | H10–H14 |
  | C4 | H15–H18 |
  | C5 | H19–H23 |
  | C6 | H24–H26 |
  | C7 | H27–H30 |

  Toda competência, de todas as áreas, tem de 3 a 5 habilidades.
- **Anexo:** a matriz tem um anexo de "objetos de conhecimento". Ele está fora do escopo.
- **O que a matriz não faz:** **não liga** os eixos cognitivos a competências, habilidades ou itens.

**O exame (dados de 2018):**
- **Provas e posições.** Cada área tem uma prova objetiva. As posições são: Linguagens 1–45, Ciências Humanas
  46–90, Ciências da Natureza 91–135 e Matemática 136–180.
- **Linguagens:** as posições 1 a 5 têm dois itens cada, um de inglês e um de espanhol. Por isso são 50 linhas
  por caderno, mas o participante responde 45.
- **Cadernos.** Cada prova sai em **10 cadernos**, que o INEP chama de "tipos de prova". Cada um é identificado
  por um código e uma cor:
  - **4 da aplicação regular**, de cores diferentes, com **os mesmos itens em ordens diferentes** (em todas as
    áreas);
  - **2 adaptados:** "Laranja - Adaptada Ledor" e "Verde - Videoprova - Libras". Em Matemática, cada um tem 44
    dos 45 itens dos regulares;
  - **4 da reaplicação**, com **outros itens**: em todas as áreas, nenhum item em comum com os regulares, e os
    mesmos itens nos quatro cadernos da reaplicação.
- **Item e caderno.** Cada posição de um caderno traz um **item**, identificado por um código. O mesmo item
  aparece em vários cadernos, em posições diferentes.
  - **Do item (iguais em todos os cadernos, em todo o arquivo):** o gabarito, a habilidade avaliada, a área e os
    três parâmetros da TRI.
  - **Do caderno (mudam de um caderno para outro):** a posição e a marca de "item adaptado".
- **A habilidade no arquivo de itens** é só um número de 1 a 30, que se repete em cada área. A habilidade da
  matriz é identificada pela **área + número**: MT + 12 = H12 da matriz de Matemática.
- **Itens abandonados** (`IN_ITEM_ABAN = 1`): não têm parâmetros da TRI. Em Matemática, só o item **30294**,
  "Anulado", com gabarito "X", nas posições de 6 cadernos.
- **O que os dados não trazem:** datas da aplicação, participantes, enunciados das questões e ligação entre eixos
  e habilidades.

## 3. Os arquivos (`ontologia_jp/dados/`)

Os três vêm do pacote completo dos **microdados do Enem 2018** (INEP, dados abertos:
<https://www.gov.br/inep/pt-br/acesso-a-informacao/dados-abertos/microdados/enem>). São confiáveis e já estão
filtrados para o que o trabalho usa.

**`ITENS_PROVA_2018.csv`**
- **Formato:** ISO-8859-1, separado por `;`, com quebras de linha CRLF.
- **Tamanho:** 1.850 linhas (uma por item em cada posição de cada caderno), 40 cadernos (10 por área) e 383
  itens distintos.
- **Colunas**, com o significado dado pelo dicionário:

  | Coluna | Significado |
  |---|---|
  | `CO_POSICAO` | Posição do item na prova |
  | `SG_AREA` | Área do item: CH, CN, LC ou MT |
  | `CO_ITEM` | Código do item |
  | `TX_GABARITO` | Gabarito do item |
  | `CO_HABILIDADE` | Habilidade do item (o número na área) |
  | `IN_ITEM_ABAN` | Item abandonado (0 não, 1 sim) |
  | `TX_MOTIVO_ABAN` | Motivo do abandono: "Anulado" ou "Não permitiu a convergência do algoritmo de estimação da TRI" |
  | `NU_PARAM_A` | Discriminação: "o poder de discriminação do item para diferenciar os participantes que dominam dos participantes que não dominam a habilidade avaliada" |
  | `NU_PARAM_B` | Dificuldade: "quanto maior seu valor, mais difícil é o item" |
  | `NU_PARAM_C` | Acerto ao acaso: "a probabilidade de um participante acertar o item não dominando a habilidade exigida" |
  | `TX_COR` | Cor da prova (do caderno) |
  | `CO_PROVA` | Identificador da prova (o código do caderno) |
  | `TP_LINGUA` | Língua estrangeira: 0 inglês, 1 espanhol (só em LC) |
  | `IN_ITEM_ADAPTADO` | Item da prova adaptada (0 não, 1 sim) |

**`Dicionário_Microdados_Enem_2018.xlsx` (e `.ods`)**
- A planilha **ITENS** dá o significado das colunas acima.
- A planilha dos microdados dos participantes (não usada) lista os códigos de caderno de cada área. Os de
  Matemática são:

  | Código | Caderno |
  |---|---|
  | 459 | Azul |
  | 460 | Amarela |
  | 461 | Rosa |
  | 462 | Cinza |
  | 466 | Laranja - Adaptada Ledor |
  | 470 | Verde - Videoprova - Libras |
  | 499 | Amarela (Reaplicação) |
  | 500 | Cinza (Reaplicação) |
  | 501 | Azul (Reaplicação) |
  | 502 | Rosa (Reaplicação) |

**`matriz_referencia.pdf`** (INEP, "Matriz de Referência Enem", 24 páginas): os eixos cognitivos, as 4
matrizes de área e o anexo dos objetos de conhecimento. O texto do que entra no escopo está nos anexos A e B,
no fim.

## 4. O recorte (decisões dos autores)

- **Dados:**
  - edição **2018**;
  - área de **Matemática e suas Tecnologias**;
  - **um caderno só, o 459 (Azul, aplicação regular)**, porque os itens se repetem nos cadernos regulares;
  - **os itens anulados ficam fora**: sai o 30294, na posição 163, e ficam **44 itens válidos**.
- **Só dados reais:** nenhum dado criado e nenhuma ligação que as fontes não tragam. Em particular, os eixos
  **não** se ligam a habilidades.
- **Respostas vazias valem:** uma questão de competência pode ter resposta vazia, se estiver certa. No caderno
  459, as 30 habilidades têm item, então "habilidades sem item" é vazio.
- **Extensível:** o modelo e a carga devem aceitar outras áreas, cadernos e edições sem mudar o modelo. Mas o
  A-box traz só o recorte acima.

## 5. Requisitos já aprovados (`ontologia_jp/requisitos.md`)

**Propósito:** representar o que o ENEM avalia (a Matriz de Referência) e como as questões de uma prova se ligam
a ela.

**Usuários e usos:**
- **Professores e cursinhos:** encontrar questões por habilidade e ver o que cada prova cobra.
- **Estudantes:** priorizar o estudo pelas habilidades mais cobradas.
- **Pesquisadores e gestores:** analisar como as provas cobrem a matriz.
- **Desenvolvedores:** recomendar questões por habilidade a partir do grafo.

**Questões de competência:**
- **QC1.** Quais competências e habilidades compõem a matriz de uma área do conhecimento?
- **QC2.** A que competência e a que área pertence uma habilidade, e que outras habilidades estão na mesma
  competência?
- **QC3.** Quais itens de uma prova avaliam uma habilidade, em que posição aparecem no caderno e qual é o
  gabarito de cada um?
- **QC4.** Quais habilidades e competências foram mais cobradas em uma prova, e quais ficaram sem nenhum item?
- **QC5.** Qual é o item mais difícil de cada competência, segundo o parâmetro de dificuldade da TRI (o b)?
- **QC6.** Quais são os eixos cognitivos da Matriz de Referência, comuns a todas as áreas?

**Requisitos não funcionais:**
- **Modelo:** em OntoUML, na Tonto, sem erros no `tonto check` e com cada classe e relação documentada.
- **Neo4j:** restrições de unicidade e carga por `LOAD CSV` com `MERGE`, que pode rodar de novo sem duplicar
  nada.
- **Dados reais:** todo elemento do A-box rastreável ao arquivo de itens, ao dicionário ou ao texto da matriz.
- **Extensível:** outras áreas, cadernos e edições entram sem mudar o modelo.
- **Termos:** os do INEP, em português.

## 6. Ambiente e restrições de implementação

**Neo4j**
- **Versão:** 2026.09.0 Community, local. O banco é o **mesmo de outro projeto** (um TCC).
- **O que não pode ser usado** (já existe no banco):
  - rótulos com os prefixos `Ano`, `AreaConhecimento`, `ComponenteCurricular`, `UnidadeTematica`,
    `ObjetoConhecimento` e `Habilidade`;
  - os tipos de relação `TEM_AREA`, `TEM_COMPONENTE`, `TEM_UNIDADE`, `TEM_OBJETO`, `DESENVOLVE` e
    `DESENVOLVE_HABILIDADE`.
- **Rótulo `Enem`:** todo nó deste trabalho leva também o rótulo `Enem`, para ser removido com
  `MATCH (n:Enem) DETACH DELETE n`.
- **Importação:** o `LOAD CSV` só lê de `/var/lib/neo4j/import`. Copiar arquivos para lá e subir o serviço
  exigem `sudo`; quem faz é o Lorenzo.
- **Credenciais:** ficam no `.env.local` do repositório e nunca devem ser exibidas.

**Tonto (já instalada)**
- **Extensões do VS Code:** `nemo-ufes.tonto-vscode` 0.9.4 e `nemo-ufes.tonto-visualizer` 0.3.6.
- **CLI, pelo `npx` com o pacote explícito:**
  - `npx --package=tonto-language@0.9.4 tonto check <arquivo>`;
  - `npx --package=tonto-language@0.9.4 tonto gufo <arquivo> --write` (exportação para gUFO/OWL);
  - `npx --package=tonto-language@0.9.4 tonto guide` (o guia da linguagem).
- **Diagramas:** `npx --package=@nemo-ufes/tonto-visualizer-cli@0.3.5 tonto-view <arquivo> --svg`.

**Repositório**
- A pasta `ontologia_jp/` fica no repositório do TCC e vai para o GitHub pelo commit dos autores.
- **Não fazer commit.** Os arquivos da pasta não devem citar IA nem assistentes.
- Os arquivos que já existem em `ontologia_jp/ontologia/` (`enem.tonto`, `enem.ttl`, diagramas) e a seção E2 de
  `ontologia_jp/passo_a_passo.md` são de **uma versão descartada do modelo: não usar como referência**.

## Anexo A — Eixos cognitivos (texto da matriz)

- **I. Dominar linguagens (DL):** dominar a norma culta da Língua Portuguesa e fazer uso das linguagens
  matemática, artística e científica e das línguas espanhola e inglesa.
- **II. Compreender fenômenos (CF):** construir e aplicar conceitos das várias áreas do conhecimento para a
  compreensão de fenômenos naturais, de processos histórico-geográficos, da produção tecnológica e das
  manifestações artísticas.
- **III. Enfrentar situações-problema (SP):** selecionar, organizar, relacionar, interpretar dados e
  informações representados de diferentes formas, para tomar decisões e enfrentar situações-problema.
- **IV. Construir argumentação (CA):** relacionar informações, representadas em diferentes formas, e
  conhecimentos disponíveis em situações concretas, para construir argumentação consistente.
- **V. Elaborar propostas (EP):** recorrer aos conhecimentos desenvolvidos na escola para elaboração de
  propostas de intervenção solidária na realidade, respeitando os valores humanos e considerando a diversidade
  sociocultural.

## Anexo B — Matriz de Referência de Matemática e suas Tecnologias (texto da matriz)

**Competência de área 1** - Construir significados para os números naturais, inteiros, racionais e reais.
- H1 - Reconhecer, no contexto social, diferentes significados e representações dos números e operações -
  naturais, inteiros, racionais ou reais.
- H2 - Identificar padrões numéricos ou princípios de contagem.
- H3 - Resolver situação-problema envolvendo conhecimentos numéricos.
- H4 - Avaliar a razoabilidade de um resultado numérico na construção de argumentos sobre afirmações
  quantitativas.
- H5 - Avaliar propostas de intervenção na realidade utilizando conhecimentos numéricos.

**Competência de área 2** - Utilizar o conhecimento geométrico para realizar a leitura e a representação da
realidade e agir sobre ela.
- H6 - Interpretar a localização e a movimentação de pessoas/objetos no espaço tridimensional e sua
  representação no espaço bidimensional.
- H7 - Identificar características de figuras planas ou espaciais.
- H8 - Resolver situação-problema que envolva conhecimentos geométricos de espaço e forma.
- H9 - Utilizar conhecimentos geométricos de espaço e forma na seleção de argumentos propostos como solução de
  problemas do cotidiano.

**Competência de área 3** - Construir noções de grandezas e medidas para a compreensão da realidade e a
solução de problemas do cotidiano.
- H10 - Identificar relações entre grandezas e unidades de medida.
- H11 - Utilizar a noção de escalas na leitura de representação de situação do cotidiano.
- H12 - Resolver situação-problema que envolva medidas de grandezas.
- H13 - Avaliar o resultado de uma medição na construção de um argumento consistente.
- H14 - Avaliar proposta de intervenção na realidade utilizando conhecimentos geométricos relacionados a
  grandezas e medidas.

**Competência de área 4** - Construir noções de variação de grandezas para a compreensão da realidade e a
solução de problemas do cotidiano.
- H15 - Identificar a relação de dependência entre grandezas.
- H16 - Resolver situação-problema envolvendo a variação de grandezas, direta ou inversamente proporcionais.
- H17 - Analisar informações envolvendo a variação de grandezas como recurso para a construção de
  argumentação.
- H18 - Avaliar propostas de intervenção na realidade envolvendo variação de grandezas.

**Competência de área 5** - Modelar e resolver problemas que envolvem variáveis socioeconômicas ou
técnico-científicas, usando representações algébricas.
- H19 - Identificar representações algébricas que expressem a relação entre grandezas.
- H20 - Interpretar gráfico cartesiano que represente relações entre grandezas.
- H21 - Resolver situação-problema cuja modelagem envolva conhecimentos algébricos.
- H22 - Utilizar conhecimentos algébricos/geométricos como recurso para a construção de argumentação.
- H23 - Avaliar propostas de intervenção na realidade utilizando conhecimentos algébricos.

**Competência de área 6** - Interpretar informações de natureza científica e social obtidas da leitura de
gráficos e tabelas, realizando previsão de tendência, extrapolação, interpolação e interpretação.
- H24 - Utilizar informações expressas em gráficos ou tabelas para fazer inferências.
- H25 - Resolver problema com dados apresentados em tabelas ou gráficos.
- H26 - Analisar informações expressas em gráficos ou tabelas como recurso para a construção de argumentos.

**Competência de área 7** - Compreender o caráter aleatório e não-determinístico dos fenômenos naturais e
sociais e utilizar instrumentos adequados para medidas, determinação de amostras e cálculos de probabilidade
para interpretar informações de variáveis apresentadas em uma distribuição estatística.
- H27 - Calcular medidas de tendência central ou de dispersão de um conjunto de dados expressos em uma tabela
  de frequências de dados agrupados (não em classes) ou em gráficos.
- H28 - Resolver situação-problema que envolva conhecimentos de estatística e probabilidade.
- H29 - Utilizar conhecimentos de estatística e probabilidade como recurso para a construção de argumentação.
- H30 - Avaliar propostas de intervenção na realidade utilizando conhecimentos de estatística e probabilidade.

## Anexo C — Caderno 459 (Matemática, Azul, 2018): as 45 posições

As colunas a, b e c são os parâmetros da TRI. A posição 163 é o item anulado, que fica fora.

| Posição | Item | Habilidade | Gabarito | a | b | c |
|---|---|---|---|---|---|---|
| 136 | 82123 | H1 | A | 1.75065 | 2.4194 | 0.14805 |
| 137 | 111477 | H18 | C | 0.83472 | 3.8538 | 0.16719 |
| 138 | 32189 | H22 | E | 1.86031 | 2.95 | 0.17211 |
| 139 | 111725 | H26 | A | 1.47034 | 3.31311 | 0.1424 |
| 140 | 86988 | H13 | D | 1.41648 | 1.88079 | 0.16685 |
| 141 | 30331 | H3 | C | 2.55414 | 2.6677 | 0.22815 |
| 142 | 66805 | H20 | E | 4.68954 | 1.506 | 0.12012 |
| 143 | 15292 | H16 | B | 3.33463 | 1.86899 | 0.21641 |
| 144 | 111468 | H5 | B | 1.36078 | 1.1564 | 0.02623 |
| 145 | 32905 | H27 | D | 2.18007 | 1.80201 | 0.15123 |
| 146 | 111524 | H10 | A | 3.86138 | 1.36143 | 0.14915 |
| 147 | 97059 | H4 | D | 3.05583 | 1.34943 | 0.10809 |
| 148 | 48921 | H19 | A | 2.1454 | 2.05264 | 0.19268 |
| 149 | 111535 | H14 | A | 1.32842 | 2.32157 | 0.20359 |
| 150 | 111718 | H29 | E | 0.24681 | 3.47775 | 0.02647 |
| 151 | 111554 | H23 | B | 2.77807 | 3.31893 | 0.28666 |
| 152 | 96201 | H20 | B | 3.58407 | 2.94242 | 0.1875 |
| 153 | 15884 | H8 | D | 1.0681 | 2.89341 | 0.16386 |
| 154 | 111434 | H30 | D | 1.1816 | 3.44272 | 0.1365 |
| 155 | 111594 | H7 | E | 2.66415 | 1.64983 | 0.09545 |
| 156 | 28815 | H29 | D | 2.15655 | 3.72556 | 0.14695 |
| 157 | 29500 | H11 | A | 2.44385 | 1.98197 | 0.08633 |
| 158 | 82367 | H5 | B | 1.46307 | 2.90397 | 0.16934 |
| 159 | 111609 | H9 | A | 1.91344 | 0.1217 | 0.34263 |
| 160 | 111487 | H27 | D | 3.53913 | 1.54995 | 0.19735 |
| 161 | 86027 | H22 | B | 1.4909 | 3.45729 | 0.09597 |
| 162 | 62736 | H2 | E | 2.43503 | 1.6332 | 0.12168 |
| 163 | 30294 | H4 | X | — | — | — |
| 164 | 29938 | H3 | C | 1.15923 | 1.57022 | 0.17437 |
| 165 | 83742 | H2 | C | 1.78838 | 2.97454 | 0.24777 |
| 166 | 12922 | H28 | C | 3.0651 | 1.86549 | 0.14637 |
| 167 | 53559 | H28 | D | 2.92985 | 1.87774 | 0.13712 |
| 168 | 111512 | H24 | B | 2.94976 | 1.27294 | 0.19298 |
| 169 | 111557 | H11 | C | 1.67338 | 3.02425 | 0.21851 |
| 170 | 84768 | H19 | A | 2.42824 | 2.08891 | 0.13961 |
| 171 | 111692 | H6 | E | 2.43833 | 1.50312 | 0.09519 |
| 172 | 98294 | H25 | E | 1.25148 | 0.88381 | 0.13308 |
| 173 | 111628 | H15 | A | 1.23644 | 3.86545 | 0.18943 |
| 174 | 111523 | H17 | C | 0.89075 | 3.58175 | 0.2242 |
| 175 | 18456 | H21 | B | 2.60715 | 3.02371 | 0.30706 |
| 176 | 61172 | H26 | C | 1.88752 | 2.03259 | 0.09961 |
| 177 | 32953 | H25 | D | 3.16831 | 1.44943 | 0.19086 |
| 178 | 5990 | H21 | D | 1.929 | 3.008 | 0.185 |
| 179 | 98070 | H8 | A | 2.10243 | 1.89084 | 0.11933 |
| 180 | 85892 | H12 | B | 0.32259 | 4.77908 | 0.02107 |
