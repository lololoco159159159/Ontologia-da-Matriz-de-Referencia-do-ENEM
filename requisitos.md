# Especificação de requisitos da ontologia

Fase de identificação do propósito e levantamento de requisitos do SABiO. Este documento parte da proposta
(`proposta.md`) e a ajusta ao que os dados do INEP de fato contêm; as mudanças estão na Seção 8.

## 1. Propósito

Representar o que o ENEM avalia — a Matriz de Referência — e como as questões de uma prova se ligam a ela, de
modo a responder às questões de competência da Seção 5. O modelo de referência é feito em OntoUML, na Tonto, e
implementado como grafo de propriedades no Neo4j, com o A-box carregado dos dados abertos do INEP.

## 2. Usos pretendidos

- Consultar a estrutura da matriz de uma área: as competências, as habilidades de cada uma e os eixos
  cognitivos comuns a todas as áreas.
- Ver quais habilidades uma prova cobra, com que itens e em que posição do caderno.
- Medir como uma prova cobre a matriz: as habilidades e as competências mais cobradas e as que ficaram sem item.
- Comparar a dificuldade dos itens pelo parâmetro b da TRI.
- Servir de base para recomendar questões por habilidade, quando o grafo tiver mais provas e edições.

## 3. Usuários pretendidos

- **Professores e cursinhos:** ver o que cada prova cobra e encontrar questões de uma habilidade para montar
  listas e simulados.
- **Estudantes:** priorizar o estudo pelas habilidades e competências mais cobradas.
- **Pesquisadores e gestores de avaliação:** analisar como as provas cobrem a matriz, edição a edição.
- **Desenvolvedores de sistemas educacionais:** recomendar questões por habilidade a partir do grafo.

## 4. Escopo

**Incluído:**
- **Matriz de Referência (INEP):**
  - os 5 eixos cognitivos, comuns a todas as áreas;
  - a matriz de Matemática e suas Tecnologias, com as 7 competências de área e as 30 habilidades (H1 a H30).
- **Exame:**
  - a edição de 2018;
  - a prova de Matemática;
  - o caderno 459, de cor Azul;
  - as 44 questões válidas desse caderno (posições 136 a 180, menos a 163);
  - os 44 itens, com o gabarito, a habilidade avaliada e os parâmetros a, b e c da TRI.

**Fora do escopo:**
- **Assuntos:**
  - os participantes e as notas;
  - a redação;
  - o cálculo da nota pela TRI (os parâmetros entram só como atributos do item);
  - os enunciados das questões;
  - qualquer alinhamento com a BNCC.
- **Dados:**
  - os itens anulados: o 30294, na posição 163, com gabarito "X" e sem parâmetros da TRI;
  - as outras áreas, os outros cadernos e as outras edições (o modelo e a carga os aceitam, mas o A-box não os
    traz);
  - o anexo da matriz, com os objetos de conhecimento;
  - qualquer ligação que os dados não trazem, como a de um eixo cognitivo com uma habilidade ou com um item.

## 5. Requisitos funcionais: as questões de competência

| QC | Pergunta | O que a responde (fonte) |
|---|---|---|
| QC1 | Quais competências e habilidades compõem a matriz de uma área do conhecimento? | A matriz da área, as competências e as habilidades de cada uma (PDF da matriz) |
| QC2 | A que competência e a que área pertence uma habilidade, e que outras habilidades estão na mesma competência? | A mesma estrutura, lida a partir da habilidade (PDF da matriz) |
| QC3 | Quais itens de uma prova avaliam uma habilidade, em que posição aparecem no caderno e qual é o gabarito de cada um? | `CO_HABILIDADE` e `SG_AREA` (a habilidade), `CO_POSICAO` (a posição), `TX_GABARITO` (o gabarito) |
| QC4 | Quais habilidades e competências foram mais cobradas em uma prova, e quais ficaram sem nenhum item? | A contagem de itens por habilidade e por competência |
| QC5 | Qual é o item mais difícil de cada competência, segundo o parâmetro de dificuldade da TRI? | `NU_PARAM_B`: "quanto maior seu valor, mais difícil é o item" (dicionário) |
| QC6 | Quais são os eixos cognitivos da Matriz de Referência, comuns a todas as áreas do conhecimento? | Os eixos cognitivos (PDF da matriz) |

**Observações:**
- **QC3:** com um caderno só, a posição é a desse caderno. Para outros cadernos, a mesma pergunta dá uma posição
  por caderno.
- **QC4:** no caderno 459, as 30 habilidades têm pelo menos um item. A segunda parte da pergunta tem resposta
  vazia, e essa é a resposta certa.
- **QC6:** é nova; justifica o eixo cognitivo, que está no escopo e não aparecia em nenhuma pergunta.

**Conceitos exigidos por cada pergunta** (a base da E2):

| Conceito | QC1 | QC2 | QC3 | QC4 | QC5 | QC6 |
|---|:-:|:-:|:-:|:-:|:-:|:-:|
| Matriz de Referência | | | | | | x |
| Eixo cognitivo | | | | | | x |
| Matriz de área | x | x | | | | |
| Área do conhecimento | x | x | x | x | | |
| Competência de área | x | x | | x | x | |
| Habilidade | x | x | x | x | x | |
| Edição do Enem | | | x | x | | |
| Prova | | | x | x | x | |
| Caderno | | | x | | | |
| Questão | | | x | | | |
| Item | | | x | x | x | |

A edição entra porque é ela que identifica a prova ("a prova de Matemática do Enem 2018"), junto com a área.

## 6. Requisitos não funcionais

- **RNF1 — Modelo:** o modelo de referência é feito em OntoUML, escrito na Tonto, sem erros no `tonto check` e
  com a documentação de cada classe e de cada relação.
- **RNF2 — Implementação:** grafo de propriedades no Neo4j (Community 2026.09.0), com restrições de unicidade e
  carga por `LOAD CSV` com `MERGE`, que pode rodar de novo sem duplicar nada.
- **RNF3 — Dados reais:** todo nó, relação e propriedade do A-box vem do arquivo de itens do INEP, do
  dicionário dos microdados ou do texto da matriz.
- **RNF4 — Extensível:** outra área, outro caderno ou outra edição entram pela mesma carga, trocando só os
  parâmetros e os arquivos, sem mudar o modelo.
- **RNF5 — Coexistência no banco:**
  - todos os nós levam também o rótulo `Enem`;
  - nenhum rótulo ou tipo de relação coincide com os que já existem no banco;
  - a remoção é um único comando.
- **RNF6 — Termos:** em português, os mesmos dos documentos do INEP (área do conhecimento, competência de área,
  habilidade, eixo cognitivo, caderno, item).

## 7. Fontes de conhecimento

- **Microdados do Enem 2018 (INEP, dados abertos)**, disponíveis em
  <https://www.gov.br/inep/pt-br/acesso-a-informacao/dados-abertos/microdados/enem>. Do pacote completo, são
  usados três arquivos:
  - `dados/ITENS_PROVA_2018.csv`: o arquivo de itens das provas;
  - `dados/Dicionário_Microdados_Enem_2018.xlsx`: o dicionário dos microdados, com a planilha ITENS (o
    significado de cada coluna) e os códigos de prova de Matemática com a cor de cada um;
  - `dados/matriz_referencia.pdf`: a Matriz de Referência do Enem, com 24 páginas.
- **Reuso:** a UFO, por meio da OntoUML, e a gUFO, na exportação da Tonto (E2).

## 8. Mudanças em relação à proposta

- **Edição:** 2018 em vez de 2025, porque os microdados em uso são os de 2018. O modelo e a carga aceitam outras
  edições.
- **Cadernos:** um só, o 459 (Azul). Os quatro cadernos da aplicação regular (459 a 462) têm os mesmos 45
  itens, só em outra ordem.
- **Itens anulados:** ficam fora (o 30294).
- **Questões de competência:** a QC3 passa a falar da posição no caderno e acrescenta o gabarito; a QC6 é nova.
- **Eixos cognitivos:** continuam no escopo, mas sem ligação com habilidades, que a matriz não faz.
