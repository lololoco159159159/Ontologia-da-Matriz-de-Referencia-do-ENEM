# Ontologia da Matriz de Referência do ENEM e das questões da prova

Uma ontologia de referência em **OntoUML** sobre o que o ENEM avalia, segundo a Matriz de Referência do INEP, e
sobre como as questões de uma prova se ligam a ela. O modelo é exportado para **OWL** alinhada à gUFO e
implementado como **grafo de conhecimento no Neo4j**, populado com dados reais dos microdados do ENEM 2018.

📄 **Relatório completo:** [LorenzoFiorot_PaulaMonteverde.pdf](LorenzoFiorot_PaulaMonteverde.pdf)

---

## O problema

O INEP define na *Matriz de Referência Enem* o que o exame avalia: cinco **eixos cognitivos**, comuns a todas as
áreas, e, para cada área do conhecimento, uma matriz com **competências** e **habilidades**. Nos microdados, cada
item de cada caderno de prova vem com a habilidade que avalia, a posição, o gabarito e os parâmetros da Teoria de
Resposta ao Item (TRI).

A ligação entre as duas fontes, porém, não é explícita: no arquivo de itens, a habilidade é só um número de 1 a
30, que se repete em cada área, e a matriz é um documento em PDF. Responder a *"quais itens da prova de
Matemática avaliam a habilidade H20, e em que posição aparecem?"* exige juntar as duas fontes e conhecer a
estrutura do domínio. Este projeto torna essa ligação explícita, com um modelo conceitual e um grafo que responde
a esse tipo de pergunta.

O trabalho segue as fases do **SABiO**: propósito e requisitos, captura e formalização, projeto, implementação e
testes.

## A ontologia

O modelo ([`ontologia/enem.tonto`](ontologia/enem.tonto)) é escrito na **Tonto**, a sintaxe textual da OntoUML, e
tem dois pacotes:

- **`matriz`**, o que o ENEM avalia: `MatrizDeReferencia`, `EixoCognitivo`, `AreaDoConhecimento`, `MatrizDeArea`,
  `CompetenciaDeArea` e `Habilidade`;
- **`exame`**, as provas e as questões: `EdicaoDoEnem`, `Prova` (com os *subkinds* `ProvaRegular` e
  `ProvaDeReaplicacao`), `Caderno` (com o *subkind* `CadernoAdaptado`), `Questao` e `Item`.

São 11 *kinds*, 3 *subkinds*, 4 enumerações e 11 relações, 6 delas de partes (*componenthood*). Os pacotes se
ligam em dois pontos: a **prova pertence a uma área** do conhecimento, e o **item avalia uma habilidade**.

<p align="center">
  <img src="ontologia/diagramas/matriz.png" alt="Diagrama do pacote matriz" width="38%">
  &nbsp;&nbsp;
  <img src="ontologia/diagramas/exame.png" alt="Diagrama do pacote exame" width="50%">
</p>

Decisões de modelagem tomadas a partir dos dados:

- **Questão e item são classes distintas.** O mesmo item aparece em vários cadernos, em posições diferentes. O
  gabarito, a habilidade e os parâmetros da TRI são do item; a posição é da questão, isto é, do item naquele
  caderno.
- **A reaplicação é outra prova.** Os cadernos da reaplicação não têm nenhum item em comum com os da aplicação
  regular, por isso a aplicação é um *subkind* da prova, com um conjunto de generalização disjunto e completo.
- **Cadernos adaptados** (para o ledor e a videoprova em Libras) são um *subkind* do caderno, com o recurso de
  acessibilidade.
- **Parâmetros da TRI opcionais**, porque os itens abandonados pelo INEP não têm esses parâmetros.
- **Só as ligações que as fontes trazem:** a matriz não liga os eixos cognitivos a competências ou habilidades,
  e o modelo também não.

A Tonto exporta o modelo para OWL alinhada à **gUFO**: [`ontologia/enem.ttl`](ontologia/enem.ttl).

## O grafo no Neo4j

Cada classe vira um rótulo, cada relação vira um tipo de relação e cada atributo vira uma propriedade:

| No modelo | No Neo4j | Exemplo |
|---|---|---|
| *kind* | rótulo `Enem` + o nome da classe, mais o rótulo `Enem` | `(:EnemItem:Enem)` |
| *subkind* | mais um rótulo no mesmo nó | `(:EnemProva:EnemProvaRegular:Enem)` |
| relação | tipo com o nome em maiúsculas, no mesmo sentido | `temCompetencia` → `TEM_COMPETENCIA` |
| atributo | propriedade de mesmo nome | `parametroB` |
| valor de enumeração | texto | `cor: 'Azul'` |

O prefixo `Enem` e o rótulo `Enem` em todos os nós deixam o grafo conviver com outros dados no mesmo banco e ser
removido com um único script. Cada classe com chave natural tem uma restrição de unicidade, e a carga usa
`LOAD CSV` com `MERGE`, que pode rodar de novo sem duplicar nada.

**O recorte carregado:** a matriz de Matemática e suas Tecnologias (7 competências e 30 habilidades), os 5 eixos
cognitivos e a prova regular de Matemática de 2018 no caderno 459 (Azul), com 44 itens válidos. Ao todo, **136 nós
e 179 relações**. O modelo e os scripts aceitam outras áreas, outros cadernos e outras edições.

<p align="center">
  <img src="relatorio/figuras/instancias_item.png" alt="O item 85892 no grafo, da edição até a área do conhecimento" width="90%">
  <br>
  <em>O item 85892 no grafo: da edição à prova, ao caderno e à questão, e do item à habilidade, à competência e à
  área, que fecha o ciclo na prova.</em>
</p>

## Questões de competência

As consultas estão em [`cypher/04_consultas.cypher`](cypher/04_consultas.cypher), e a versão com as perguntas, em
[`cypher/04_consultas.md`](cypher/04_consultas.md). As respostas abaixo são as do recorte.

| | Pergunta | Resposta no recorte |
|:-:|---|---|
| **QC1** | Quais competências e habilidades compõem a matriz de uma área do conhecimento? | 7 competências, de C1 (H1–H5) a C7 (H27–H30), e 30 habilidades |
| **QC2** | A que competência e a que área pertence uma habilidade, e que outras habilidades estão na mesma competência? | A H20 é da competência C5, de Matemática e suas Tecnologias; as outras são H19, H21, H22 e H23 |
| **QC3** | Quais itens de uma prova avaliam uma habilidade, em que posição aparecem no caderno e qual é o gabarito de cada um? | Para a H20: o item 66805 (posição 142, gabarito E) e o 96201 (posição 152, gabarito B) |
| **QC4** | Quais habilidades e competências foram mais cobradas em uma prova, e quais ficaram sem nenhum item? | A C5 é a mais cobrada, com 9 itens, e a C4 a menos, com 4; nenhuma habilidade ficou sem item |
| **QC5** | Qual é o item mais difícil de cada competência, segundo o parâmetro de dificuldade da TRI? | Um item por competência; o mais difícil da prova é o 85892 (C3, H12, b = 4,78), a última questão do caderno |
| **QC6** | Quais são os eixos cognitivos da Matriz de Referência, comuns a todas as áreas do conhecimento? | Os 5 eixos: DL, CF, SP, CA e EP |

Exemplo, a QC3:

```cypher
MATCH (:EnemEdicaoDoEnem {ano: 2018})-[:TEM_PROVA]->(p:EnemProvaRegular)
      -[:PERTENCE_A]->(a:EnemAreaDoConhecimento {sigla: 'MT'})
MATCH (a)<-[:REFERE_SE_A]-(:EnemMatrizDeArea)-[:TEM_COMPETENCIA]->(:EnemCompetenciaDeArea)
      -[:TEM_HABILIDADE]->(h:EnemHabilidade {numero: 20})
MATCH (p)-[:TEM_CADERNO]->(cad:EnemCaderno)-[:TEM_QUESTAO]->(q:EnemQuestao)-[:APRESENTA]->(i:EnemItem)
      -[:AVALIA]->(h)
RETURN i.codigo AS item, q.posicao AS posicao, i.gabarito AS gabarito, cad.codigo AS caderno, cad.cor AS cor
ORDER BY caderno, posicao;
```

## Como reproduzir

**Requisito:** Neo4j 5 ou mais recente (testado no Neo4j 2026.09.0 Community).

**1. Copie os CSVs para a pasta de importação do Neo4j**, numa subpasta `enem`, porque o `LOAD CSV` só lê dessa
pasta. Numa instalação Linux por pacote:

```bash
sudo mkdir -p /var/lib/neo4j/import/enem
sudo cp dados/importacao/*.csv /var/lib/neo4j/import/enem/
```

No Neo4j Desktop ou no Docker, use a pasta de importação da sua instância (a configuração
`server.directories.import`).

**2. Rode os scripts de carga, nesta ordem.** No Neo4j Browser, cole o conteúdo de cada arquivo; ou use o
`cypher-shell`, que pede a senha:

```bash
cypher-shell -u neo4j -f cypher/01_restricoes.cypher   # as restrições de unicidade
cypher-shell -u neo4j -f cypher/02_matriz.cypher       # a Matriz de Referência: eixos, competências, habilidades
cypher-shell -u neo4j -f cypher/03_itens.cypher        # o exame: edição, prova, caderno, questões e itens
```

**3. Confira a carga:**

```cypher
MATCH (n:Enem) RETURN count(n) AS nos;                       // 136
MATCH (:Enem)-[r]->(:Enem) RETURN count(r) AS relacoes;      // 179
```

**4. Rode as consultas** de [`cypher/04_consultas.cypher`](cypher/04_consultas.cypher), uma por vez.

**5. Para remover tudo** o que o trabalho gravou (os nós com o rótulo `Enem` e as restrições), rode
[`cypher/99_remover.cypher`](cypher/99_remover.cypher). Nenhum outro dado do banco é tocado.

Para conferir ou exportar a ontologia de novo, com a linha de comando da Tonto:

```bash
npx --package=tonto-language@0.9.4 tonto check ontologia/enem.tonto          # 0 erros
npx --package=tonto-language@0.9.4 tonto gufo ontologia/enem.tonto --write   # gera o enem.ttl
```

## Estrutura do repositório

```
├── LorenzoFiorot_PaulaMonteverde.pdf   o relatório
├── ontologia/
│   ├── enem.tonto                      o modelo em OntoUML, na Tonto
│   ├── enem.ttl                        a exportação para OWL (gUFO)
│   └── diagramas/                      os diagramas do modelo
├── cypher/
│   ├── 01_restricoes.cypher            as restrições de unicidade
│   ├── 02_matriz.cypher                a carga da Matriz de Referência
│   ├── 03_itens.cypher                 a carga do exame
│   ├── 04_consultas.cypher             as consultas das questões de competência
│   ├── 04_consultas.md                 as mesmas consultas, com as perguntas
│   └── 99_remover.cypher               a remoção de tudo o que o trabalho gravou
├── dados/importacao/                   os CSVs da carga
└── relatorio/                          as fontes LaTeX do relatório (modelo CEUR-WS) e as figuras
```

## Ferramentas

- [Tonto](https://github.com/nemo-ufes/tonto) 0.9.4, a extensão do VS Code e a linha de comando, para escrever,
  verificar e exportar o modelo; e o [tonto visualizer](https://github.com/nemo-ufes/tonto-visualizer) para os
  diagramas.
- [Neo4j](https://neo4j.com/) 2026.09.0 Community e Cypher, para o grafo.
- LaTeX, no modelo de uma coluna do [CEUR-WS](https://ceur-ws.org/), para o relatório.

## Fontes e créditos

- **Dados:** [Microdados do ENEM 2018](https://www.gov.br/inep/pt-br/acesso-a-informacao/dados-abertos/microdados/enem),
  INEP, dados abertos: o arquivo de itens das provas, o dicionário dos microdados e a Matriz de Referência Enem.
- **Método:** R. A. Falbo, *SABiO: Systematic Approach for Building Ontologies*, ONTO.COM/ODISE 2014.
- **Fundamentação:** a UFO e a OntoUML (G. Guizzardi e colaboradores) e a
  [gUFO](http://purl.org/nemo/doc/gufo).
- **Modelo do relatório:** `ceurart.cls` e `elsarticle-num-names.bst`, do modelo do CEUR-WS, distribuídos sob a
  LaTeX Project Public License.

O relatório é distribuído sob a licença Creative Commons Attribution 4.0 (CC BY 4.0), como indicado no próprio PDF.

## Autores

**Lorenzo Fiorot** e **Paula Monteverde**, no trabalho da disciplina Ontologias e Grafos de Conhecimento,
ministrada pelo prof. João Paulo Andrade Almeida, em 2026.
