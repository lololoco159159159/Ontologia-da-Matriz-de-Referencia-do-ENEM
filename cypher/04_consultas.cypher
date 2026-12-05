MATCH (:EnemAreaDoConhecimento {sigla: 'MT'})<-[:REFERE_SE_A]-(:EnemMatrizDeArea)
      -[:TEM_COMPETENCIA]->(c:EnemCompetenciaDeArea)-[:TEM_HABILIDADE]->(h:EnemHabilidade)
WITH c, h ORDER BY h.numero
RETURN 'C' + c.numero AS competencia, c.descricao AS descricao,
       collect('H' + h.numero) AS habilidades
ORDER BY competencia;

MATCH (a:EnemAreaDoConhecimento {sigla: 'MT'})<-[:REFERE_SE_A]-(:EnemMatrizDeArea)
      -[:TEM_COMPETENCIA]->(c:EnemCompetenciaDeArea)
      -[:TEM_HABILIDADE]->(h:EnemHabilidade {numero: 20})
OPTIONAL MATCH (c)-[:TEM_HABILIDADE]->(outra:EnemHabilidade)
WHERE outra <> h
WITH a, c, h, outra ORDER BY outra.numero
RETURN 'H' + h.numero AS habilidade, h.descricao AS descricao,
       'C' + c.numero AS competencia, c.descricao AS descricao_competencia,
       a.nome AS area, collect('H' + outra.numero) AS outras_habilidades;

MATCH (:EnemEdicaoDoEnem {ano: 2018})-[:TEM_PROVA]->(p:EnemProvaRegular)
      -[:PERTENCE_A]->(a:EnemAreaDoConhecimento {sigla: 'MT'})
MATCH (a)<-[:REFERE_SE_A]-(:EnemMatrizDeArea)-[:TEM_COMPETENCIA]->(:EnemCompetenciaDeArea)
      -[:TEM_HABILIDADE]->(h:EnemHabilidade {numero: 20})
MATCH (p)-[:TEM_CADERNO]->(cad:EnemCaderno)<-[:MEDEIA_CADERNO]-(pos:EnemPosicaoNoCaderno)
      -[:MEDEIA_QUESTAO]->(q:EnemQuestao)-[:AVALIA]->(h)
RETURN q.codigo AS item, pos.numero AS posicao, q.gabarito AS gabarito,
       cad.codigo AS caderno, cad.cor AS cor
ORDER BY caderno, posicao;

MATCH (:EnemEdicaoDoEnem {ano: 2018})-[:TEM_PROVA]->(p:EnemProvaRegular)
      -[:PERTENCE_A]->(a:EnemAreaDoConhecimento {sigla: 'MT'})
MATCH (a)<-[:REFERE_SE_A]-(:EnemMatrizDeArea)
      -[:TEM_COMPETENCIA]->(c:EnemCompetenciaDeArea)-[:TEM_HABILIDADE]->(h:EnemHabilidade)
OPTIONAL MATCH (h)<-[:AVALIA]-(q:EnemQuestao)<-[:MEDEIA_QUESTAO]-(:EnemPosicaoNoCaderno)
      -[:MEDEIA_CADERNO]->(:EnemCaderno)<-[:TEM_CADERNO]-(p)
WITH c, h, count(DISTINCT q) AS n
ORDER BY h.numero
RETURN 'C' + c.numero AS competencia, sum(n) AS itens,
       collect('H' + h.numero + ': ' + n) AS itens_por_habilidade,
       collect(CASE WHEN n = 0 THEN 'H' + h.numero END) AS habilidades_sem_item
ORDER BY itens DESC, competencia;

MATCH (:EnemAreaDoConhecimento {sigla: 'MT'})<-[:REFERE_SE_A]-(:EnemMatrizDeArea)
      -[:TEM_COMPETENCIA]->(c:EnemCompetenciaDeArea)-[:TEM_HABILIDADE]->(:EnemHabilidade)
      <-[:AVALIA]-(i:EnemItemCalibrado)
WITH c, max(i.dificuldade) AS maior_dificuldade
MATCH (c)-[:TEM_HABILIDADE]->(h:EnemHabilidade)
      <-[:AVALIA]-(i:EnemItemCalibrado {dificuldade: maior_dificuldade})
      <-[:MEDEIA_QUESTAO]-(pos:EnemPosicaoNoCaderno)
RETURN 'C' + c.numero AS competencia, i.codigo AS item, 'H' + h.numero AS habilidade,
       i.dificuldade AS dificuldade, i.gabarito AS gabarito, pos.numero AS posicao
ORDER BY dificuldade DESC, competencia;

MATCH (:EnemMatrizDeReferencia)-[:TEM_EIXO_COGNITIVO]->(e:EnemEixoCognitivo)
RETURN e.numeral AS numeral, e.sigla AS sigla, e.nome AS nome, e.descricao AS descricao
ORDER BY numeral;
