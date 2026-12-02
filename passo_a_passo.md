# Passo a passo — Ontologia da Matriz de Referência do ENEM e das questões da prova

Trabalho da disciplina de Ontologias e Grafos de Conhecimento (opção 4), de Lorenzo Fiorot e Paula Monteverde:
um modelo de referência em OntoUML, escrito na Tonto, implementado como grafo de propriedades no Neo4j, com o
A-box carregado de dados reais do INEP.

**Entrega:** até 11/12, 23:59 — o relatório em PDF (modelo CEUR de uma coluna) dentro de um `.zip` com todos os
artefatos. **Seminários:** 04/12 e 11/12.

Cada etapa é marcada com `[x]` assim que termina.

## Decisões (01–02/12)

- **Edição 2018**, a dos arquivos em `dados/`.
- **Um caderno só:** Matemática, cor Azul, código 459. Os itens se repetem em quase todos os cadernos.
- **Itens anulados ficam fora.**
- **Só dados reais:** nenhuma ligação inventada e nenhum dado criado. A proposta foi escrita antes de conhecer os
  dados e muda onde for preciso. Uma questão de competência pode ter resposta vazia, se ela estiver certa.
- **Neo4j:** o banco local, o mesmo de outro projeto. Todo nó deste trabalho leva também o rótulo **`Enem`**,
  para ser removido com um comando, e o rótulo de cada classe começa por `Enem` (`EnemItem`, `EnemHabilidade`…).
- **Relatório:** em LaTeX, no modelo CEUR (`sample-1col.tex`), compilado no Overleaf.

## Regras

- **Dados reais:**
  - todo nó, relação e propriedade vem do arquivo de itens do INEP, do dicionário dos microdados ou do texto do
    PDF da matriz;
  - os eixos cognitivos **não** se ligam a habilidades, porque a matriz não faz essa ligação;
  - os originais em `dados/` não são alterados; os arquivos convertidos são cópias.
- **Neo4j:**
  - rótulos e tipos de relação que ainda não existam no banco (conferido antes de gravar);
  - todo nó com `:Enem`, e todo rótulo de classe com o prefixo `Enem`; restrições com nome `enem_*`;
  - nenhum comando toca em nó sem `:Enem`;
  - as credenciais são lidas do `.env.local` e nunca exibidas.
- **Ferramentas:** a Tonto (as extensões do VS Code e o CLI) e o que já existe na máquina (Python, Neo4j,
  `cypher-shell`, `pdftotext`).

## O que os dados têm

- **`dados/ITENS_PROVA_2018.csv`:**
  - ISO-8859-1, separado por `;`, quebras de linha CRLF;
  - 1.850 linhas (item × caderno): 40 cadernos, 4 áreas, 383 itens distintos.
- **Caderno 459 (Matemática, Azul):** o dicionário diz 459 = Azul; o 501 é o "Azul (Reaplicação)".
  - 45 posições (136 a 180). A 163 é o item 30294, "Anulado", e fica fora: **44 itens válidos**.
  - Os 44 itens cobrem as 30 habilidades de Matemática, então "habilidades sem item" tem resposta vazia, o que
    é correto.
  - Gabaritos: A 10, B 9, C 8, D 10, E 7. Parâmetro b da TRI de 0,12 a 4,78.
- **`dados/matriz_referencia.pdf` (INEP):**
  - 5 eixos cognitivos, "comuns a todas as áreas de conhecimento", com numeral (I–V), sigla (DL, CF, SP, CA,
    EP), nome e descrição;
  - em "Matemática e suas Tecnologias", 7 competências de área e as habilidades H1 a H30.
- **`dados/Dicionário_Microdados_Enem_2018`:** o significado de cada coluna (parâmetros a, b e c da TRI;
  `CO_PROVA` → cor) e "MT = Matemática".
- **Colunas com valor fixo ou vazio no caderno 459:** `IN_ITEM_ADAPTADO` é 0 nas 44 questões (vira
  `itemAdaptado` falso) e `TP_LINGUA` é vazia (o item fica sem `linguaEstrangeira`, que só existe em Linguagens).
- **Coluna que não entra:** `TX_MOTIVO_ABAN`; os anulados saem pelo filtro `IN_ITEM_ABAN = 0`.

## Pastas

```
passo_a_passo.md          este arquivo
requisitos.md             especificação de requisitos (E1)
proposta.md, especificacao.md, dados/   originais, intocados
dados/importacao/         CSVs prontos para o LOAD CSV (gerados pelos scripts)
scripts/                  Python sem bibliotecas extras: extrair a matriz, converter os itens, conferir a carga
                          e as QCs
ontologia/enem.tonto      o modelo; enem.ttl (exportação gUFO); diagramas/ (PNG de cada pacote e SVG do
                          modelo inteiro); views/ (a vista salva do diagrama)
cypher/                   00_verificacao, 01_restricoes, 02_matriz, 03_itens, 04_consultas (.cypher e .md),
                          05_exemplos, 99_remover
relatorio/                relatorio.tex, referencias.bib, figuras/
```

## Etapas (fases do SABiO)

### E0 — Preparação
- [x] **E0.1** *(02/12)* Este passo a passo e as pastas.
- [x] **E0.2** *(02/12; extensões `nemo-ufes.tonto-vscode` 0.9.4 e `nemo-ufes.tonto-visualizer` 0.3.6; CLI
  `tonto-language` 0.9.4, rodado com `npx --package=tonto-language@0.9.4 tonto`)* A Tonto:
  - instalar `nemo-ufes.tonto-vscode` e `nemo-ufes.tonto-visualizer` no VS Code (mínimo 1.95);
  - conferir o CLI (`tonto-language`, Node 22 ou mais);
  - ler no guia da linguagem (`tonto guide`) a sintaxe que a documentação on-line não mostra: `subkind`,
    `enum`, `datatype`, partes com `@componenthood` (o losango marca o todo), `@participation` (de um objeto
    para um `event`), relações nomeadas com verbos em `lowerCamelCase` e documentação `///` acima de cada
    declaração.

### E1 — Propósito e requisitos
Saída: [`requisitos.md`](requisitos.md) — propósito, usos, usuários, escopo, questões de competência, requisitos
não funcionais, fontes e mudanças em relação à proposta.

- [x] **E1.1** *(02/12)* **Escopo, refeito pelos dados:**
  - **Matriz:** a Matriz de Referência, os eixos cognitivos e a matriz de Matemática, com as competências e as
    habilidades.
  - **Exame:** o Enem 2018, a prova de Matemática, o caderno 459, as questões e os itens.
- [x] **E1.2** *(02/12)* **Fora do escopo:**
  - participantes e notas, redação, cálculo da TRI, enunciados e BNCC;
  - outras áreas e cadernos: o modelo e a carga aceitam, mas o A-box não traz.
- [x] **E1.3** *(02/12)* **Usos, usuários e questões de competência:** os usos e os usuários da proposta, e as
  QC1 a QC5 ajustadas aos dados. A QC3 passa a "em que posição aparecem no caderno" e inclui o gabarito, e entra
  a **QC6** (os eixos cognitivos), que justifica o eixo no modelo. Cada conceito da E2 é exigido por pelo menos
  uma QC (tabela na Seção 5 dos requisitos). As mudanças em relação à proposta vão para a discussão do
  relatório.

### E2 — Captura e formalização: o modelo em OntoUML (`ontologia/enem.tonto`)

**O modelo:** uma ontologia, `enem`, com dois pacotes. O cabeçalho traz `@namespace https://example.org/enem#` e
`@version 1.0.0`.

| Pacote | Classe | Estereótipo | Atributos (fonte) |
|---|---|---|---|
| `matriz` | `MatrizDeReferencia` | kind | nome (PDF) |
| `matriz` | `EixoCognitivo` | kind | numeral, sigla, nome, descrição (PDF) |
| `matriz` | `AreaDoConhecimento` | kind | sigla (INEP), nome (PDF) |
| `matriz` | `MatrizDeArea` | kind | nome (PDF) |
| `matriz` | `CompetenciaDeArea` | kind | número, descrição (PDF) |
| `matriz` | `Habilidade` | kind | número, descrição (PDF) |
| `exame` | `EdicaoDoEnem` | kind | ano (arquivo e dicionário de 2018) |
| `exame` | `Prova` | kind | — |
| `exame` | `ProvaRegular` | subkind de `Prova` | — (dicionário: caderno sem a marca "(Reaplicação)") |
| `exame` | `ProvaDeReaplicacao` | subkind de `Prova` | — (dicionário: caderno marcado "(Reaplicação)") |
| `exame` | `Caderno` | kind | código (`CO_PROVA`), cor (`TX_COR`) |
| `exame` | `CadernoAdaptado` | subkind de `Caderno` | recurso de acessibilidade (dicionário: "Adaptada Ledor", "Videoprova - Libras") |
| `exame` | `Questao` | kind | posição (`CO_POSICAO`), item adaptado (`IN_ITEM_ADAPTADO`) |
| `exame` | `Item` | kind | código (`CO_ITEM`), gabarito (`TX_GABARITO`), língua estrangeira (`TP_LINGUA`, `[0..1]`), parâmetros a, b e c da TRI (`NU_PARAM_A`, `_B`, `_C`, cada um `[0..1]`) |

Todos os atributos são `const`. O pacote `exame` tem ainda quatro `enum`:
- `Alternativa`: A a E;
- `Cor`: as 7 cores do arquivo;
- `LinguaEstrangeira`: Ingles e Espanhol;
- `RecursoDeAcessibilidade`: Ledor e VideoprovaEmLibras.

**Generalização:** `ProvaRegular` e `ProvaDeReaplicacao` formam o genset `aplicacao`, `disjoint complete`. Toda
prova é de uma só aplicação.

**Relações** (nomes em `lowerCamelCase`, lidos da origem para o destino). Em todas, a ponta de destino é `const`;
nas partes e em `temCaderno`, a de origem também.
- **Partes (`@componenthood`, o losango no todo, com partes `[2..*]`):**
  - `MatrizDeReferencia` `temEixoCognitivo` `EixoCognitivo` e `temMatrizDeArea` `MatrizDeArea`;
  - `MatrizDeArea` `temCompetencia` `CompetenciaDeArea`;
  - `CompetenciaDeArea` `temHabilidade` `Habilidade`;
  - `EdicaoDoEnem` `temProva` `Prova`;
  - `Caderno` `temQuestao` `Questao`.
- **Associações:**
  - `MatrizDeArea [1..*]` `refereSeA` `[1] AreaDoConhecimento`;
  - `Prova [*]` `pertenceA` `[1] AreaDoConhecimento`;
  - `Prova [1]` `temCaderno` `[1..*] Caderno`;
  - `Questao [1..*]` `apresenta` `[1] Item`;
  - `Item [*]` `avalia` `[1] Habilidade`.

**Decisões tomadas pelos dados:**
- **Questão ≠ Item.** Os quatro cadernos regulares de Matemática têm os mesmos 45 itens, em ordens diferentes.
  Em todo o arquivo, gabarito, habilidade, área, língua e parâmetros da TRI de um item nunca mudam de um caderno
  para outro: são do item. A posição e a marca de item adaptado são da questão: o `IN_ITEM_ADAPTADO` vale 1 só
  nos cadernos Verde (Videoprova - Libras) e 0 nos demais.
- **A reaplicação é outra prova.** O caderno Azul da reaplicação (501) não tem nenhum item em comum com o 459.
  A aplicação é um subkind da prova (`ProvaRegular` ou `ProvaDeReaplicacao`), e não um atributo.
- **Cadernos adaptados.** O do ledor (Laranja, 466) e a videoprova em Libras (Verde, 470) são `CadernoAdaptado`
  da prova regular. Em Matemática, cada um tem 45 questões: 44 itens dos cadernos regulares e um item próprio
  (466: o 55202 no lugar do 111609; 470: o 86801 no lugar do 111718). Ficam fora do recorte, mas o modelo os
  aceita (RNF4).
- **Língua estrangeira.** O `TP_LINGUA` só existe em Linguagens e nunca muda dentro de um item: é do item, com
  `[0..1]`. Nas posições 1 a 5 de Linguagens, o caderno tem duas questões na mesma posição, uma de inglês e uma de
  espanhol.
- **Parâmetros da TRI com `[0..1]`.** Os itens abandonados por "Não permitiu a convergência do algoritmo de
  estimação da TRI" (8 linhas, nos cadernos da reaplicação de Ciências da Natureza) têm gabarito, mas não têm
  parâmetros. Os anulados (gabarito "X") ficam fora do escopo; por isso `Alternativa` vai só de A a E.
- **Partes com `[2..*]`.** É o princípio de suplementação: um todo tem mais de uma parte. Nos dados:
  - a matriz tem 5 eixos e 4 matrizes de área;
  - cada matriz de área tem de 6 a 9 competências, e cada competência de 3 a 5 habilidades;
  - cada caderno tem 45 questões (50 em Linguagens), e a edição tem as provas das 4 áreas.

  O A-box traz só uma parte da matriz (a de Matemática) e da edição (a prova regular de Matemática); as demais
  ficam fora do escopo.
- **A edição é o exame**, isto é, o conjunto das provas daquele ano, e não o evento da aplicação: os dados não
  trazem datas nem participantes.
- **Pacotes `matriz` e `exame`:** os dois subdomínios, que se ligam por `pertenceA` e `avalia`. Também deixam os
  diagramas legíveis.
- **Os subkinds e as QCs.** `ProvaRegular` e `ProvaDeReaplicacao` distinguem as duas provas de uma área na mesma
  edição, o que as QC3 a QC5 precisam para identificar "uma prova". `CadernoAdaptado` vem dos dados e do RNF4 e
  não tem instância no recorte.
- **O que não entra:** nenhuma ligação entre eixo e habilidade, e nenhuma ligação direta entre a edição e a
  matriz. As duas não estão nos dados; a ligação real é a do item com a habilidade.

**Tarefas:**
- [x] **E2.1** *(02/12)* `enem.tonto`, com documentação `///` em cada classe, relação e atributo.
- [x] **E2.2** *(02/12)* `tonto check`: 0 erros, 0 avisos, 0 informações, 0 dicas.
- [x] **E2.3** *(02/12)* Exportação gUFO, `enem.ttl`: 11 classes `gufo:Kind`, 3 `gufo:SubKind`, 4 `enum`
  (`gufo:AbstractIndividualType`), 15 propriedades de objeto (as 11 relações e os atributos `cor`, `recurso`,
  `gabarito` e `linguaEstrangeira`, que apontam para os `enum`) e 20 propriedades de dados.
  - **Mensagens:** uma só, informativa: a documentação do genset `aplicacao` não tem recurso RDF para anotar.
    O endereço é o do `@namespace`.
- [x] **E2.4** *(02/12)* Diagramas:
  - um por pacote, em PNG: `diagramas/matriz.png` e `diagramas/exame.png`;
  - o do modelo inteiro, em SVG: `diagramas/enem.svg`, com as posições das caixas salvas na vista
    `views/enem.tontoview`, no tema escuro. Para regerar:
    `tonto-view ontologia/enem.tonto --svg --dark --view ontologia/views/enem.tontoview` (o CLI
    `@nemo-ufes/tonto-visualizer-cli` 0.3.5 reproduz o arquivo; só falta a quebra de linha final).
- [x] **E2.5** *(02/12)* Revisão do modelo pela dupla antes da E3. Pontos anotados na revisão:
  - a documentação de `Prova` e de `CadernoAdaptado` diz que os cadernos adaptados "podem trazer menos" itens,
    mas, em Matemática, eles têm 45, com um item trocado; e a de `Caderno` diz que os cadernos de uma prova
    trazem os mesmos itens;
  - as classes não têm `@label`, então os `rdfs:label` do `enem.ttl` saem como "EdicaoDoEnem", e não como
    "Edição do Enem" (RNF6).

### E3 — Projeto: do modelo ao Neo4j
- **Mapeamento:**
  - classe → rótulo `Enem` + o nome da classe, mais `:Enem` (ex.: `:EnemItem:Enem`). Com o prefixo, nenhum
    rótulo começa por um prefixo que o outro projeto usa: a classe `Habilidade` vira `EnemHabilidade`, e não
    esbarra em `HabilidadeMat` e `HabilidadeCien`;
  - subkind → mais um rótulo no mesmo nó, com a mesma regra: a prova do recorte é
    `:EnemProva:EnemProvaRegular:Enem`, e um caderno adaptado seria `:EnemCaderno:EnemCadernoAdaptado:Enem`;
  - relação → tipo de relação, com o nome do modelo em maiúsculas e no mesmo sentido (partes do todo para a
    parte): `TEM_EIXO_COGNITIVO`, `TEM_MATRIZ_DE_AREA`, `TEM_COMPETENCIA`, `TEM_HABILIDADE`, `REFERE_SE_A`,
    `TEM_PROVA`, `PERTENCE_A`, `TEM_CADERNO`, `TEM_QUESTAO`, `APRESENTA` e `AVALIA`;
  - atributo → propriedade, com o mesmo nome (`posicao`, `itemAdaptado`, `parametroB`…); o valor de um `enum`
    vira texto (`"Azul"`, `"B"`); um atributo `[0..1]` sem valor não é gravado.
- **Chaves naturais, só com valores reais:**
  - `EnemMatrizDeReferencia.nome`, `EnemMatrizDeArea.nome`, `EnemEixoCognitivo.sigla`,
    `EnemAreaDoConhecimento.sigla`, `EnemEdicaoDoEnem.ano`, `EnemCaderno.codigo`, `EnemItem.codigo`;
  - (area, numero) em `EnemCompetenciaDeArea` e `EnemHabilidade`;
  - (caderno, item) em `EnemQuestao`: em Linguagens, as posições 1 a 5 têm duas questões cada, então
    (caderno, posição) se repete (50 vezes no arquivo), e (caderno, item) nunca;
  - chave de texto em `EnemProva`, formada por ano, área e aplicação (ex.: `2018-MT-regular`), porque a aplicação
    é um rótulo, e não uma propriedade.
- **Propriedades técnicas** (fora do modelo, só para as chaves, com valores copiados dos dados): `area` (a sigla
  da área) na competência e na habilidade; `caderno` e `item` (os códigos do INEP) na questão; `chave` na prova.
- **Restrições:** de unicidade, `enem_*`, uma por classe com chave. O Neo4j 2026.09.0 Community aceita as
  compostas (conferido com `EXPLAIN`).
- **Execução:** o `cypher-shell` usa o endereço Bolt, `bolt://127.0.0.1:7687` (o `NEO4J_URL` do `.env.local` é o
  endereço HTTP). O usuário, a senha e o banco vêm do `.env.local`; o modo de uso está no cabeçalho de cada
  script. O Cypher padrão do banco é o 25.

**Tarefas:**
- [x] **E3.1** *(02/12)* `cypher/00_verificacao.cypher`, só leitura: os rótulos, os tipos de relação, as
  restrições e os índices que já existem; os rótulos e os tipos planejados em conflito; e a contagem de nós e
  relações com e sem `:Enem`. Resultado antes de qualquer gravação:
  - **No banco:** 9 rótulos (`Ano`, `AreaConhecimento`, `ComponenteCurricular`, `HabilidadeCien`, `HabilidadeMat`,
    `ObjetoConhecimentoCien`, `ObjetoConhecimentoMat`, `UnidadeTematicaCien`, `UnidadeTematicaMat`), 6 tipos de
    relação (`DESENVOLVE`, `DESENVOLVE_HABILIDADE`, `TEM_AREA`, `TEM_COMPONENTE`, `TEM_OBJETO`, `TEM_UNIDADE`),
    nenhuma restrição e 2 índices `LOOKUP`, os padrões do Neo4j;
  - **Conflitos:** nenhum rótulo nem tipo planejado em conflito. A consulta foi testada com nomes que deviam dar
    conflito (`HabilidadeEnem`, `AreaConhecimento`, `TEM_AREA`) e os acusou;
  - **Contagem guardada:** **75 nós e 108 relações sem `:Enem`**; 0 nós e 0 relações com `:Enem`.
- [x] **E3.2** *(02/12)* `cypher/01_restricoes.cypher`: 11 restrições `CREATE CONSTRAINT enem_… IF NOT EXISTS`,
  validadas com `EXPLAIN` e ainda não aplicadas; o script roda no começo da E4.4.

### E4 — Implementação: o A-box
- [x] **E4.1 Matriz → CSV.** *(02/12)* `scripts/extrair_matriz.py [--area MT]` lê o texto do PDF com o
  `pdftotext -layout` e grava, em UTF-8:
  - `dados/importacao/eixos_cognitivos.csv`: 5 linhas, com `matriz_referencia`, `numeral`, `sigla`, `nome` e
    `descricao`;
  - `dados/importacao/matriz_mt.csv`: 30 linhas, uma por habilidade, com `matriz_referencia`, `matriz_area`,
    `area_sigla`, `area_nome`, `competencia_numero`, `competencia_descricao`, `habilidade_numero` e
    `habilidade_descricao`.

  Decisões e conferências:
  - **Modo `-layout`:** o modo padrão do `pdftotext` apaga o hífen de "histórico-geográficos" (eixo II) ao
    juntar as linhas. As linhas quebradas são juntadas com um espaço, ou sem espaço quando terminam em hífen
    colado a uma palavra, que é mantido; no PDF, os dois casos ("histórico-geográficos" e
    "científico-tecnológicas") são compostos com hífen. As quebras de página, antes das competências 4 e 7,
    viram quebras de linha.
  - **Nomes:** o da Matriz de Referência é o título do PDF, "MATRIZ DE REFERÊNCIA ENEM", em maiúsculas como no
    documento (o PDF não tem título nos metadados); o da matriz de área é o título da seção ("Matriz de
    Referência de Matemática e suas Tecnologias"); o da área é esse título sem "Matriz de Referência de". A
    sigla vem do dicionário (`SG_AREA`: MT = Matemática).
  - **Numeração:** o script para com erro se as competências não forem de 1 a n ou se as habilidades não
    seguirem em sequência contínua. Testado nas quatro áreas: LC com 9 competências, MT com 7, CN com 8 e CH com
    6, todas com 30 habilidades e de 3 a 5 por competência. Em Matemática: C1 H1–H5, C2 H6–H9, C3 H10–H14,
    C4 H15–H18, C5 H19–H23, C6 H24–H26 e C7 H27–H30.
  - **Texto:** os 42 textos (5 eixos, 7 competências e 30 habilidades) são iguais, letra por letra, aos de uma
    transcrição do PDF feita à parte.
- [x] **E4.2 Itens → UTF-8.** *(02/12)* `scripts/converter_itens.py` grava `dados/importacao/itens_prova_2018.csv`:
  o arquivo do INEP em UTF-8, com quebras de linha LF e **todas** as linhas (1.850 e o cabeçalho, com 14
  colunas); o filtro fica no Cypher, por parâmetro. O script relê os dois arquivos e confere que o conteúdo é o
  mesmo; o `iconv` com a remoção do CR dá um arquivo idêntico.
- [x] **E4.3 Comandos com sudo** (Lorenzo), da raiz do trabalho *(02/12)*:
  - `sudo systemctl start neo4j`: o serviço está `disabled` e não sobe sozinho com a máquina, então este comando
    vale depois de cada reinício;
  - `sudo mkdir -p /var/lib/neo4j/import/enem && sudo cp dados/importacao/*.csv /var/lib/neo4j/import/enem/`.

  A pasta de importação é do usuário `neo4j`. Se os CSVs forem gerados de novo, é preciso copiá-los de novo. As
  três cópias foram conferidas byte a byte com os arquivos gerados.
- [x] **E4.4 Carga** *(02/12)*, pelo `cypher-shell`, com cada script validado antes com `EXPLAIN` (os 26 comandos
  de `01`, `02`, `03` e `99` passaram sem erro) e tudo com `MERGE`. O modo de uso está no cabeçalho de cada
  script.
  - `cypher/01_restricoes.cypher`: as 11 restrições, 3 delas compostas, ativas e com os índices `ONLINE`;
  - `cypher/02_matriz.cypher`, com o parâmetro `area = 'MT'`: matriz, eixos, matriz de Matemática, área MT,
    competências e habilidades. Criou 6 + 39 nós e 5 + 39 relações;
  - `cypher/03_itens.cypher`, com os parâmetros `caderno = 459`, `ano = 2018`, `aplicacao = 'regular'` e
    `recurso = null` (o dicionário lista o 459 como "Azul", sem "(Reaplicação)" e sem adaptação; a cor vem da
    coluna `TX_COR`). Criou 91 nós e 135 relações:
    - `LOAD CSV … FIELDTERMINATOR ';'`, filtrando `CO_PROVA = $caderno` e `IN_ITEM_ABAN = '0'`;
    - `MERGE` da edição, da prova (com o rótulo `EnemProvaRegular`), do caderno, das questões e dos itens;
    - `itemAdaptado` vem de `IN_ITEM_ADAPTADO`, e `linguaEstrangeira` de `TP_LINGUA`, só quando a coluna tem
      valor;
    - a habilidade é achada com `MATCH` (área + número), **nunca criada** pelo arquivo de itens.
- [x] **E4.5 Conferência** *(02/12)*, com o `00_verificacao.cypher` (que ganhou as contagens por rótulo e por tipo
  de relação e as cardinalidades do modelo que o grafo não cumpre) e com o `scripts/conferir_carga.py`:
  - **Nós `:Enem`:** 136 = 1 matriz + 5 eixos + 1 matriz de área + 1 área + 7 competências + 30 habilidades +
    1 edição + 1 prova (regular) + 1 caderno + 44 questões + 44 itens. Conferido, rótulo a rótulo.
  - **Relações:** 179 = 5 + 1 + 1 + 7 + 30 + 1 + 1 + 1 + 44 + 44 + 44. Conferido, tipo a tipo.
  - **Conteúdo:** o `conferir_carga.py` lê o grafo seguindo as relações e o compara, campo a campo, com os CSVs e
    com o arquivo de itens. Os 5 eixos, as 30 habilidades (com a competência, a matriz e a área) e as 44 questões
    (com o item, o gabarito, a habilidade, os parâmetros, o caderno, a prova e a edição) são iguais às fontes.
    Cada rótulo tem só os atributos do modelo e as propriedades técnicas das chaves. No caderno 460, que não está
    no grafo, o script acusa as 44 diferenças.
  - **Cardinalidades:** o grafo cumpre as do modelo, menos as duas que o recorte não alcança: a Matriz de
    Referência tem uma matriz de área, e a edição tem uma prova, onde o modelo pede ao menos duas (`[2..*]`).
  - **Idempotência:** a segunda carga não criou nenhum nó nem relação, só regravou os mesmos valores, e as
    contagens ficaram iguais.
  - **Dados de fora intactos:** 75 nós e 108 relações sem `:Enem`, os mesmos da E3.1, e nenhum rótulo ou tipo
    planejado em conflito.
- [x] **E4.6** `cypher/99_remover.cypher` *(02/12)*: `MATCH (n:Enem) DETACH DELETE n` e os 11
  `DROP CONSTRAINT enem_… IF EXISTS`. Testado: apagou 136 nós, 179 relações e as 11 restrições, e o banco voltou
  ao estado da E3.1 (75 nós, 108 relações, os mesmos 9 rótulos e os 2 índices `LOOKUP`). A carga refeita do zero
  (`01`, `02` e `03`) deu as mesmas estatísticas e passou em toda a conferência da E4.5; o grafo está carregado.

### E5 — Testes: as questões de competência
- [x] **E5.1** *(02/12)* `cypher/04_consultas.cypher`, só leitura: uma consulta por QC, que percorre as relações do
  modelo. Cada uma já traz os valores do recorte (área MT, habilidade H20, prova regular de 2018) e roda do jeito
  que está, no Neo4j Browser ou no cypher-shell, sem parâmetros. O `cypher/04_consultas.md` tem as mesmas
  consultas, só com a pergunta e o código de cada QC. As respostas no recorte:
  - **QC1:** as competências e as habilidades da matriz de Matemática: 7 competências, de C1 (H1–H5) a C7
    (H27–H30), e 30 habilidades;
  - **QC2:** a H20 é da competência 5 e da área MT; as outras habilidades da C5 são H19, H21, H22 e H23;
  - **QC3:** os itens que avaliam a H20: o 66805 (posição 142, gabarito E) e o 96201 (posição 152, gabarito B);
  - **QC4:** itens por competência: C5 9, C1 8, C7 7, C3 6, C2 5, C6 5 e C4 4; por habilidade, 14 têm 2 itens e
    16 têm 1; nenhuma habilidade nem competência ficou sem item (a coluna das sem item vem vazia, e é a resposta
    certa);
  - **QC5:** o item de maior parâmetro b em cada competência (quanto maior o b, mais difícil o item), do mais
    difícil para o menos difícil: C3 85892 (H12, b = 4,77908, o mais difícil da prova), C4 111628 (H15,
    3,86545), C7 28815 (H29, 3,72556), C5 86027 (H22, 3,45729), C6 111725 (H26, 3,31311), C1 83742 (H2,
    2,97454) e C2 15884 (H8, 2,89341);
  - **QC6:** os 5 eixos cognitivos: I DL, II CF, III SP, IV CA e V EP.
- [x] **E5.2** *(02/12)* `scripts/conferir_qcs.py` roda cada consulta do `04_consultas.cypher` e compara a resposta
  com a calculada direto dos arquivos (os CSVs da matriz e o arquivo de itens do INEP), sem passar pelo grafo:
  - as 6 respostas batem;
  - com os arquivos do caderno 460 no lugar do 459 (os mesmos itens, em outra ordem), o script acusa a QC3 e a
    QC5, que mostram as posições, e termina com erro: a conferência pega a diferença.
- [ ] **E5.3** Diagramas de instâncias, capturados no Neo4j Browser (`localhost:7474`). As consultas estão em
  `cypher/05_exemplos.cypher` *(02/12)*, com o passo a passo da captura no cabeçalho:
  - **Exemplo 1:** a estrutura da Matriz de Referência: os eixos e a matriz de Matemática, com a área, as
    competências e as habilidades (45 nós e 44 relações);
  - **Exemplo 2:** a competência 6 com as H24 a H26, os 5 itens que as avaliam e as 5 questões do caderno 459
    (15 nós e 18 relações);
  - **Exemplo 3:** o item 85892 no contexto do exame e da matriz, da edição à área (9 nós e 9 relações).

  Falta a captura, que é feita na interface do Browser: exportar cada desenho (PNG ou SVG) para
  `relatorio/figuras/`.

### E6 — Relatório (`relatorio/`, LaTeX no modelo CEUR de uma coluna)
- [x] **E6.1** *(02/12)* `relatorio.tex`, no formato do `sample-1col.tex` (classe `ceurart`, do modelo oficial do
  CEUR), em português, com `babel` em português e os títulos "Resumo" e "Palavras-chave" (um bloco do preâmbulo
  troca os títulos em inglês que a classe traz fixos; se der erro, basta apagá-lo). **Faltam, a preencher pela
  dupla:** os e-mails e a afiliação (`\author` e `\address`), e confirmar a frase sobre especialistas do domínio
  na Seção 3.
- [x] **E6.2** *(02/12)* As seções, com 16 tabelas, as 2 figuras do modelo, as 3 figuras de instâncias e os
  códigos Tonto e Cypher. As figuras de instâncias entram quando os arquivos `figuras/instancias_matriz.png`,
  `instancias_competencia.png` e `instancias_item.png` existirem (E5.3); até lá, aparece um aviso no lugar. As
  seções:
  1. Introdução.
  2. Propósito, escopo, usos e usuários, e questões de competência.
  3. Fontes: a matriz do INEP, os microdados de 2018 e o dicionário; o reuso da UFO e da gUFO pela Tonto; e os
     especialistas do domínio consultados, se houver.
  4. O modelo de referência: os diagramas e a descrição de **cada** classe e associação.
  5. Projeto e implementação no Neo4j: a tabela do mapeamento, as restrições, a carga e o rótulo `Enem`.
  6. Testes: cada QC com o Cypher, o resultado e os diagramas de instâncias.
  7. Discussão: as mudanças em relação à proposta e as limitações.
  8. Conclusão.
- [x] **E6.3** *(02/12)* `referencias.bib`, só com o que foi lido ou usado: SABiO, OntoUML (a tese de Guizzardi) e
  UFO, Tonto e o visualizador, gUFO, INEP e o manual do Cypher. A matriz vem no pacote dos microdados de 2018,
  então a referência dela é a do pacote. Todas as 8 entradas são citadas no texto.
- [ ] **E6.4** Conferência estática do `.tex` e compilação no Overleaf.
  - *(02/12)* Conferência estática feita: ambientes e chaves balanceados; todo `\ref` com o seu `\label` e todo
    `\cite` com a sua entrada; as figuras do modelo presentes; as 16 tabelas com o número certo de colunas em
    todas as linhas; nenhum `_`, `$` ou aspas retas sem escape no texto; e os 6 códigos Cypher iguais aos do
    `cypher/04_consultas.cypher`.
  - Falta compilar no Overleaf (a máquina não tem LaTeX). A pasta `relatorio/` traz o `ceurart.cls` e o
    `elsarticle-num-names.bst` do modelo oficial do CEUR, e compila sozinha: basta subir a pasta inteira.

### E7 — Fechamento
- [ ] **E7.1** Repetir as conferências: `tonto check`, contagens, QCs e relatório.
- [ ] **E7.2** Montar o `.zip`: o PDF, `ontologia/` (`.tonto`, `.ttl`, diagramas e vista), `dados/importacao/`,
  `scripts/` e `cypher/`.

## Verificação, de ponta a ponta

1. `tonto check` sem erros, e o `enem.ttl` gerado.
2. Os CSVs da matriz conferidos contra o PDF (5 eixos, 7 competências, 30 habilidades). A cópia dos itens tem
   1.850 linhas e as mesmas colunas do original.
3. No Neo4j: 136 nós e 179 relações `:Enem`; a mesma contagem depois de uma segunda carga; e a contagem sem
   `:Enem` igual à de antes.
4. QC1 a QC6 no Cypher iguais às respostas calculadas em Python a partir dos CSVs.
5. O relatório sem erros na conferência estática e compilado no Overleaf.
