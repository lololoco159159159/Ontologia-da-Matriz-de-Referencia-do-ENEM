// E4.4 — Carga da Matriz de Referência: a matriz, os eixos cognitivos e a matriz de uma área, com a área do
// conhecimento, as competências e as habilidades.
//
// Lê os CSVs de scripts/extrair_matriz.py, copiados para /var/lib/neo4j/import/enem/ (E4.3). Roda depois do
// 01_restricoes.cypher e antes do 03_itens.cypher. Tudo com MERGE: rodar de novo não duplica nada. Todo nó leva o
// rótulo :Enem.
//
// Parâmetro:
//   area   a sigla da área, como 'MT'; o CSV lido é o matriz_<sigla em minúsculas>.csv.
//
// Uso:
//   set -a; . <raiz do TCC>/.env.local; set +a
//   NEO4J_ADDRESS=bolt://127.0.0.1:7687 NEO4J_USERNAME="$NEO4J_USER" \
//     cypher-shell -d "$NEO4J_DATABASE" -f cypher/02_matriz.cypher --param "area => 'MT'"

// 1. A Matriz de Referência e os eixos cognitivos, comuns a todas as áreas.
LOAD CSV WITH HEADERS FROM 'file:///enem/eixos_cognitivos.csv' AS linha
MERGE (matriz:EnemMatrizDeReferencia:Enem {nome: linha.matriz_referencia})
MERGE (eixo:EnemEixoCognitivo:Enem {sigla: linha.sigla})
SET eixo.numeral = linha.numeral,
    eixo.nome = linha.nome,
    eixo.descricao = linha.descricao
MERGE (matriz)-[:TEM_EIXO_COGNITIVO]->(eixo);

// 2. A matriz da área, a área do conhecimento, as competências e as habilidades.
LOAD CSV WITH HEADERS FROM 'file:///enem/matriz_' + toLower($area) + '.csv' AS linha
MERGE (matriz:EnemMatrizDeReferencia:Enem {nome: linha.matriz_referencia})
MERGE (area:EnemAreaDoConhecimento:Enem {sigla: linha.area_sigla})
SET area.nome = linha.area_nome
MERGE (matrizDeArea:EnemMatrizDeArea:Enem {nome: linha.matriz_area})
MERGE (matriz)-[:TEM_MATRIZ_DE_AREA]->(matrizDeArea)
MERGE (matrizDeArea)-[:REFERE_SE_A]->(area)
MERGE (competencia:EnemCompetenciaDeArea:Enem {area: linha.area_sigla,
                                               numero: toInteger(linha.competencia_numero)})
SET competencia.descricao = linha.competencia_descricao
MERGE (matrizDeArea)-[:TEM_COMPETENCIA]->(competencia)
MERGE (habilidade:EnemHabilidade:Enem {area: linha.area_sigla, numero: toInteger(linha.habilidade_numero)})
SET habilidade.descricao = linha.habilidade_descricao
MERGE (competencia)-[:TEM_HABILIDADE]->(habilidade);
