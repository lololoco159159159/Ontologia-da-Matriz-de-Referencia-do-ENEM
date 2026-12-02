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
  para ser removido com um comando.
- **Relatório:** em LaTeX, no modelo CEUR (`sample-1col.tex`), compilado no Overleaf.

## Regras

- **Dados reais:**
  - todo nó, relação e propriedade vem do arquivo de itens do INEP, do dicionário dos microdados ou do texto do
    PDF da matriz;
  - os eixos cognitivos **não** se ligam a habilidades, porque a matriz não faz essa ligação;
  - os originais em `dados/` não são alterados; os arquivos convertidos são cópias.
- **Neo4j:**
  - rótulos e tipos de relação que ainda não existam no banco (conferido antes de gravar);
  - todo nó com `:Enem`; restrições com nome `enem_*`;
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
- **Colunas que não entram:** `TP_LINGUA` (só Linguagens), `IN_ITEM_ADAPTADO` (0 em todo o caderno) e
  `TX_MOTIVO_ABAN` (os anulados saem pelo filtro `IN_ITEM_ABAN = 0`).

## Pastas

```
passo_a_passo.md          este arquivo
requisitos.md             especificação de requisitos (E1)
proposta.md, especificacao.md, dados/   originais, intocados
dados/importacao/         CSVs prontos para o LOAD CSV (gerados pelos scripts)
scripts/                  Python sem bibliotecas extras: extrair a matriz, converter os itens, conferir as QCs
ontologia/enem.tonto      o modelo; enem.ttl (exportação gUFO); diagramas/ (SVG e PNG)
cypher/                   00_verificacao, 01_restricoes, 02_matriz, 03_itens, 04_consultas, 99_remover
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

**O modelo** (uma ontologia, `enem`, com dois pacotes; todas as classes são `kind`):

| Pacote | Classe | Atributos (fonte) |
|---|---|---|
| `matriz` | `MatrizDeReferencia` | nome (PDF) |
| `matriz` | `EixoCognitivo` | numeral, sigla, nome, descrição (PDF) |
| `matriz` | `MatrizDeArea` | nome (PDF) |
| `matriz` | `AreaDoConhecimento` | sigla (INEP), nome (PDF) |
| `matriz` | `CompetenciaDeArea` | número, descrição (PDF) |
| `matriz` | `Habilidade` | número, descrição (PDF) |
| `exame` | `EdicaoDoEnem` | ano (arquivo e dicionário de 2018) |
| `exame` | `Prova` | reaplicação (dicionário: os cadernos da reaplicação vêm marcados "(Reaplicação)") |
| `exame` | `Caderno` | código, cor (INEP) |
| `exame` | `Questao` | número = posição no caderno (`CO_POSICAO`) |
| `exame` | `Item` | código, gabarito, parâmetros a, b e c da TRI (INEP) |

Mais dois `enum` no pacote `exame`: `Cor` (as 7 cores do arquivo) e `Alternativa` (A a E).

**Relações** (nomes em `lowerCamelCase`, lidos da origem para o destino):
- **Partes (`@componenthood`, o losango no todo, com partes `const` e `[2..*]`):**
  - `MatrizDeReferencia` `temEixoCognitivo` `EixoCognitivo` e `temMatrizDeArea` `MatrizDeArea`;
  - `MatrizDeArea` `temCompetencia` `CompetenciaDeArea`;
  - `CompetenciaDeArea` `temHabilidade` `Habilidade`;
  - `EdicaoDoEnem` `temProva` `Prova`;
  - `Caderno` `temQuestao` `Questao`.
- **Associações:**
  - `MatrizDeArea` `refereSeA` `AreaDoConhecimento`;
  - `Prova` `pertenceA` `AreaDoConhecimento`;
  - `Prova` `temCaderno` `Caderno`;
  - `Questao` `apresenta` `Item`;
  - `Item` `avalia` `Habilidade`.

**Decisões tomadas pelos dados:**
- **Questão ≠ Item.** Os quatro cadernos regulares de Matemática têm os mesmos 45 itens, em ordens diferentes.
  Em todo o arquivo, gabarito, habilidade, área e parâmetros da TRI de um item nunca mudam de um caderno para
  outro: são do item. A posição é da questão.
- **A reaplicação é outra prova.** O caderno Azul da reaplicação (501) não tem nenhum item em comum com o 459,
  então a prova se identifica pela edição, pela área e pela marca de reaplicação.
- **Partes com `[2..*]`.** É o princípio de suplementação: um todo tem mais de uma parte. Nos dados:
  - a matriz tem 5 eixos e 4 matrizes de área;
  - cada matriz de área tem de 6 a 9 competências, e cada competência de 3 a 5 habilidades;
  - cada caderno tem 45 questões, e a edição tem as provas das 4 áreas.

  O A-box traz só uma parte da matriz (a de Matemática) e da edição (a prova de Matemática); as demais ficam
  fora do escopo.
- **A edição é o exame**, isto é, o conjunto das provas daquele ano, e não o evento da aplicação: os dados não
  trazem datas nem participantes.
- **Pacotes `matriz` e `exame`:** os dois subdomínios, que se ligam por `pertenceA` e `avalia`. Também deixam os
  diagramas legíveis.
- **O que não entra:** nenhuma ligação entre eixo e habilidade, e nenhuma ligação direta entre a edição e a
  matriz. As duas não estão nos dados; a ligação real é a do item com a habilidade.

**Tarefas:**
- [x] **E2.1** *(02/12)* `enem.tonto`, com documentação `///` em cada classe, relação e atributo que não se
  explica pelo nome. Os parâmetros da TRI têm o texto do dicionário do INEP.
- [x] **E2.2** *(02/12)* `tonto check`: 0 erros, 0 avisos, 0 informações, 0 dicas.
- [x] **E2.3** *(02/12)* Exportação gUFO, `enem.ttl`: 11 classes `gufo:Kind`, 13 propriedades de objeto (as 11
  relações e os atributos `cor` e `gabarito`, que apontam para os `enum`) e 20 propriedades de dados.
  - **Avisos:** as 14 mensagens informativas dizem que a OWL não expressa o limite superior "1" ao longo da vida
    do indivíduo. Há também um aviso: sem `@namespace`, o endereço é o provisório `https://example.org/enem#`.
- [x] **E2.4** *(02/12)* Diagramas, pelo CLI do visualizador (`tonto-view`, de `@nemo-ufes/tonto-visualizer-cli`
  0.3.5), de cima para baixo e com linhas ortogonais:
  - `diagramas/matriz.svg|png` e `diagramas/exame.svg|png`; o PNG está em escala 2× para o relatório;
  - o diagrama do modelo inteiro ficou de fora, porque o arranjo automático liga `temHabilidade` à caixa
    errada.
- [ ] **E2.5** Revisão do modelo pela dupla antes da E3.

### E3 — Projeto: do modelo ao Neo4j
- **Mapeamento:**
  - classe → rótulo, mais `:Enem`;
  - relação → tipo de relação, com o nome do modelo em maiúsculas e no mesmo sentido (partes do todo para a
    parte): `TEM_EIXO_COGNITIVO`, `TEM_MATRIZ_DE_AREA`, `TEM_COMPETENCIA`, `TEM_HABILIDADE`, `REFERE_SE_A`,
    `TEM_PROVA`, `PERTENCE_A`, `TEM_CADERNO`, `TEM_QUESTAO`, `APRESENTA` e `AVALIA`;
  - atributo → propriedade, com o mesmo nome (`parametroB`…).
- **Chaves naturais, só com valores reais:**
  - Item.codigo, Caderno.codigo, EdicaoDoEnem.ano, EixoCognitivo.sigla, AreaDoConhecimento.sigla;
  - (area, numero) em Competência e Habilidade; (caderno, numero) em Questão; (ano, area, reaplicacao) em Prova.
- **Restrições:** de unicidade, `enem_*`. Se a versão Community não aceitar a composta, uma chave de texto
  formada pelos mesmos valores (ex.: `MT-12`), documentada como identificador técnico.

**Tarefas:**
- [ ] **E3.1** `cypher/00_verificacao.cypher`, só leitura: os rótulos, os tipos de relação e as restrições que já
  existem, e a contagem de nós e relações **sem** `:Enem`, guardada para comparar depois. Nome repetido muda
  antes de qualquer gravação.
- [ ] **E3.2** `cypher/01_restricoes.cypher` (`CREATE CONSTRAINT enem_… IF NOT EXISTS`).

### E4 — Implementação: o A-box
- [ ] **E4.1 Matriz → CSV.** `scripts/extrair_matriz.py` lê o texto do PDF (`pdftotext`) e grava:
  - `dados/importacao/eixos_cognitivos.csv`: 5 linhas;
  - `dados/importacao/matriz_mt.csv`: 30 linhas (competência: número e descrição; habilidade: número e
    descrição).

  O texto fica igual ao do PDF, só com as linhas quebradas juntadas, e é conferido contra o PDF. No texto
  extraído, as competências 4 e 7 começam logo depois de uma quebra de página (`\f`), que a extração precisa
  tratar.
- [ ] **E4.2 Itens → UTF-8.** `scripts/converter_itens.py` grava uma cópia do arquivo do INEP em UTF-8, com
  quebras de linha LF e **todas** as linhas; o filtro fica no Cypher, por parâmetro.
- [ ] **E4.3 Comandos com sudo** (Lorenzo):
  - `sudo systemctl start neo4j`;
  - `sudo mkdir -p /var/lib/neo4j/import/enem && sudo cp ontologia_jp/dados/importacao/*.csv /var/lib/neo4j/import/enem/`.

  A pasta de importação é do usuário `neo4j`.
- [ ] **E4.4 Carga**, pelo `cypher-shell`, com cada script validado antes com `EXPLAIN` e tudo com `MERGE`
  (rodar de novo não duplica):
  - `cypher/02_matriz.cypher`: matriz, eixos, matriz de Matemática, área MT, competências e habilidades;
  - `cypher/03_itens.cypher`, com os parâmetros `caderno = 459`, `ano = 2018` e `reaplicacao = false` (o
    dicionário lista o 459 como "Azul", sem "(Reaplicação)"; a cor vem da coluna `TX_COR`):
    - `LOAD CSV … FIELDTERMINATOR ';'`, filtrando `CO_PROVA = $caderno` e `IN_ITEM_ABAN = '0'`;
    - `MERGE` da edição, da prova, do caderno, das questões e dos itens;
    - a habilidade é achada com `MATCH` (área + número), **nunca criada** pelo arquivo de itens.
- [ ] **E4.5 Conferência:**
  - **Nós `:Enem`:** 136 = 1 matriz + 5 eixos + 1 matriz de área + 1 área + 7 competências + 30 habilidades +
    1 edição + 1 prova + 1 caderno + 44 questões + 44 itens.
  - **Relações:** 179 = 5 + 1 + 1 + 7 + 30 + 1 + 1 + 1 + 44 + 44 + 44.
  - **Idempotência:** a segunda carga dá as mesmas contagens.
  - **Dados de fora intactos:** a contagem de nós e relações sem `:Enem` é igual à da E3.1.
- [ ] **E4.6** `cypher/99_remover.cypher`: `MATCH (n:Enem) DETACH DELETE n` e os `DROP CONSTRAINT enem_… IF EXISTS`.

### E5 — Testes: as questões de competência
- [ ] **E5.1** `cypher/04_consultas.cypher`, só leitura:
  - **QC1:** competências e habilidades da matriz de Matemática;
  - **QC2:** a competência e a área de uma habilidade, e as habilidades irmãs;
  - **QC3:** itens do caderno que avaliam uma habilidade, com a posição e o gabarito;
  - **QC4:** habilidades e competências mais cobradas, e as sem item (resposta vazia);
  - **QC5:** o item de maior parâmetro b em cada competência;
  - **QC6:** os eixos cognitivos da Matriz de Referência.
- [ ] **E5.2** `scripts/conferir_qcs.py` calcula as mesmas respostas direto dos CSVs; as duas têm de bater.
- [ ] **E5.3** Diagramas de instâncias, capturados no Neo4j Browser (`localhost:7474`) com 2 ou 3 consultas de
  exemplo: a estrutura da matriz, e uma competência com as suas habilidades, os itens e as questões.

### E6 — Relatório (`relatorio/`, LaTeX no modelo CEUR de uma coluna)
- [ ] **E6.1** `relatorio.tex`, no formato do `sample-1col.tex` (classe `ceurart`), em português. Autores, e-mails e
  afiliação informados pela dupla.
- [ ] **E6.2** As seções:
  1. Introdução.
  2. Propósito, escopo, usos e usuários, e questões de competência.
  3. Fontes: a matriz do INEP, os microdados de 2018 e o dicionário; o reuso da UFO e da gUFO pela Tonto; e os
     especialistas do domínio consultados, se houver.
  4. O modelo de referência: os diagramas e a descrição de **cada** classe e associação.
  5. Projeto e implementação no Neo4j: a tabela do mapeamento, as restrições, a carga e o rótulo `Enem`.
  6. Testes: cada QC com o Cypher, o resultado e os diagramas de instâncias.
  7. Discussão: as mudanças em relação à proposta e as limitações.
  8. Conclusão.
- [ ] **E6.3** `referencias.bib`, só com o que foi lido ou usado: SABiO, OntoUML e UFO, Tonto, gUFO, INEP e a
  documentação do Neo4j. A matriz vem no pacote dos microdados de 2018, então a referência dela é a do pacote.
- [ ] **E6.4** Conferência estática do `.tex` (ambientes, `\ref`, `\cite`, figuras) e compilação no Overleaf.

### E7 — Fechamento
- [ ] **E7.1** Repetir as conferências: `tonto check`, contagens, QCs e relatório.
- [ ] **E7.2** Montar o `.zip`: o PDF, `ontologia/` (`.tonto`, `.ttl`, diagramas), `dados/importacao/`,
  `scripts/` e `cypher/`.

## Verificação, de ponta a ponta

1. `tonto check` sem erros, e o `enem.ttl` gerado.
2. Os CSVs da matriz conferidos contra o PDF (5 eixos, 7 competências, 30 habilidades). A cópia dos itens tem
   1.850 linhas e as mesmas colunas do original.
3. No Neo4j: 136 nós e 179 relações `:Enem`; a mesma contagem depois de uma segunda carga; e a contagem sem
   `:Enem` igual à de antes.
4. QC1 a QC6 no Cypher iguais às respostas calculadas em Python a partir dos CSVs.
5. O relatório sem erros na conferência estática e compilado no Overleaf.
