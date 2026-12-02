// E5.1 — As questões de competência (QC1 a QC6), só leitura.
//
// Cada consulta já traz os valores do recorte (área MT, habilidade H20, prova regular de 2018) e roda do jeito
// que está, no Neo4j Browser ou no cypher-shell. O scripts/conferir_qcs.py roda cada uma e compara a resposta
// com a calculada direto dos arquivos.
//
// No cypher-shell, todas de uma vez:
//   set -a; . <raiz do TCC>/.env.local; set +a
//   NEO4J_ADDRESS=bolt://127.0.0.1:7687 NEO4J_USERNAME="$NEO4J_USER" \
//     cypher-shell -d "$NEO4J_DATABASE" --access-mode read -f cypher/04_consultas.cypher

// QC1 — Quais competências e habilidades compõem a matriz de uma área do conhecimento?
MATCH (:EnemAreaDoConhecimento {sigla: 'MT'})<-[:REFERE_SE_A]-(:EnemMatrizDeArea)
      -[:TEM_COMPETENCIA]->(c:EnemCompetenciaDeArea)-[:TEM_HABILIDADE]->(h:EnemHabilidade)
WITH c, h ORDER BY h.numero
RETURN 'C' + c.numero AS competencia, c.descricao AS descricao, collect('H' + h.numero) AS habilidades
ORDER BY competencia;

// QC2 — A que competência e a que área pertence uma habilidade, e que outras habilidades estão na mesma
// competência?
MATCH (a:EnemAreaDoConhecimento {sigla: 'MT'})<-[:REFERE_SE_A]-(:EnemMatrizDeArea)
      -[:TEM_COMPETENCIA]->(c:EnemCompetenciaDeArea)-[:TEM_HABILIDADE]->(h:EnemHabilidade {numero: 20})
OPTIONAL MATCH (c)-[:TEM_HABILIDADE]->(outra:EnemHabilidade)
WHERE outra <> h
WITH a, c, h, outra ORDER BY outra.numero
RETURN 'H' + h.numero AS habilidade, h.descricao AS descricao, 'C' + c.numero AS competencia,
       c.descricao AS descricao_competencia, a.nome AS area, collect('H' + outra.numero) AS outras_habilidades;

// QC3 — Quais itens de uma prova avaliam uma habilidade, em que posição aparecem no caderno e qual é o gabarito
// de cada um?
MATCH (:EnemEdicaoDoEnem {ano: 2018})-[:TEM_PROVA]->(p:EnemProvaRegular)
      -[:PERTENCE_A]->(a:EnemAreaDoConhecimento {sigla: 'MT'})
MATCH (a)<-[:REFERE_SE_A]-(:EnemMatrizDeArea)-[:TEM_COMPETENCIA]->(:EnemCompetenciaDeArea)
      -[:TEM_HABILIDADE]->(h:EnemHabilidade {numero: 20})
MATCH (p)-[:TEM_CADERNO]->(cad:EnemCaderno)-[:TEM_QUESTAO]->(q:EnemQuestao)-[:APRESENTA]->(i:EnemItem)
      -[:AVALIA]->(h)
RETURN i.codigo AS item, q.posicao AS posicao, i.gabarito AS gabarito, cad.codigo AS caderno, cad.cor AS cor
ORDER BY caderno, posicao;

// QC4 — Quais habilidades e competências foram mais cobradas em uma prova, e quais ficaram sem nenhum item?
MATCH (:EnemEdicaoDoEnem {ano: 2018})-[:TEM_PROVA]->(p:EnemProvaRegular)
      -[:PERTENCE_A]->(a:EnemAreaDoConhecimento {sigla: 'MT'})
MATCH (a)<-[:REFERE_SE_A]-(:EnemMatrizDeArea)-[:TEM_COMPETENCIA]->(c:EnemCompetenciaDeArea)
      -[:TEM_HABILIDADE]->(h:EnemHabilidade)
OPTIONAL MATCH (h)<-[:AVALIA]-(i:EnemItem)<-[:APRESENTA]-(:EnemQuestao)<-[:TEM_QUESTAO]-(:EnemCaderno)
      <-[:TEM_CADERNO]-(p)
WITH c, h, count(DISTINCT i) AS n
ORDER BY h.numero
RETURN 'C' + c.numero AS competencia, sum(n) AS itens, collect('H' + h.numero + ': ' + n) AS itens_por_habilidade,
       collect(CASE WHEN n = 0 THEN 'H' + h.numero END) AS habilidades_sem_item
ORDER BY itens DESC, competencia;

// QC5 — Qual é o item mais difícil de cada competência, segundo o parâmetro de dificuldade da TRI?
MATCH (:EnemAreaDoConhecimento {sigla: 'MT'})<-[:REFERE_SE_A]-(:EnemMatrizDeArea)
      -[:TEM_COMPETENCIA]->(c:EnemCompetenciaDeArea)-[:TEM_HABILIDADE]->(:EnemHabilidade)<-[:AVALIA]-(i:EnemItem)
WITH c, max(i.parametroB) AS maior_b
MATCH (c)-[:TEM_HABILIDADE]->(h:EnemHabilidade)<-[:AVALIA]-(i:EnemItem {parametroB: maior_b})
      <-[:APRESENTA]-(q:EnemQuestao)
RETURN 'C' + c.numero AS competencia, i.codigo AS item, 'H' + h.numero AS habilidade, i.parametroB AS parametro_b,
       i.gabarito AS gabarito, q.posicao AS posicao
ORDER BY parametro_b DESC, competencia;

// QC6 — Quais são os eixos cognitivos da Matriz de Referência, comuns a todas as áreas do conhecimento?
MATCH (:EnemMatrizDeReferencia)-[:TEM_EIXO_COGNITIVO]->(e:EnemEixoCognitivo)
RETURN e.numeral AS numeral, e.sigla AS sigla, e.nome AS nome, e.descricao AS descricao
ORDER BY numeral;
