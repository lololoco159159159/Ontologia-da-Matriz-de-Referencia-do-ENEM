LOAD CSV WITH HEADERS FROM 'file:///enem/eixos_cognitivos.csv' AS linha
MERGE (matriz:EnemMatrizDeReferencia:Enem {nome: linha.matriz_referencia})
MERGE (eixo:EnemEixoCognitivo:Enem {sigla: linha.sigla})
SET eixo.numeral = linha.numeral,
    eixo.nome = linha.nome,
    eixo.descricao = linha.descricao
MERGE (matriz)-[:TEM_EIXO_COGNITIVO]->(eixo);

LOAD CSV WITH HEADERS FROM 'file:///enem/matriz_mt.csv' AS linha
MERGE (matriz:EnemMatrizDeReferencia:Enem {nome: linha.matriz_referencia})
MERGE (area:EnemAreaDoConhecimento:Enem {sigla: linha.area_sigla})
SET area.nome = linha.area_nome
MERGE (matrizDeArea:EnemMatrizDeArea:Enem {nome: linha.matriz_area})
MERGE (matriz)-[:TEM_MATRIZ_DE_AREA]->(matrizDeArea)
MERGE (matrizDeArea)-[:REFERE_SE_A]->(area)
MERGE (competencia:EnemCompetenciaDeArea:Enem {area: linha.area_sigla, numero: toInteger(linha.competencia_numero)})
SET competencia.descricao = linha.competencia_descricao
MERGE (matrizDeArea)-[:TEM_COMPETENCIA]->(competencia)
MERGE (habilidade:EnemHabilidade:Enem {area: linha.area_sigla, numero: toInteger(linha.habilidade_numero)})
SET habilidade.descricao = linha.habilidade_descricao
MERGE (competencia)-[:TEM_HABILIDADE]->(habilidade);
