// E3.1 — Verificação do banco, só leitura.
//
// Roda antes de qualquer gravação e de novo depois da carga (E4.5). Mostra o que já existe no banco, aponta
// os nomes planejados para este trabalho que entrariam em conflito com os do outro projeto e conta os nós e as
// relações de fora deste trabalho (sem o rótulo :Enem), que a carga não pode alterar.
//
// Uso, com as credenciais do .env.local (o cypher-shell usa o endereço Bolt):
//   set -a; . <raiz do TCC>/.env.local; set +a
//   NEO4J_ADDRESS=bolt://127.0.0.1:7687 NEO4J_USERNAME="$NEO4J_USER" \
//     cypher-shell -d "$NEO4J_DATABASE" --access-mode read -f cypher/00_verificacao.cypher

// 1. Rótulos, tipos de relação, restrições e índices que já existem no banco.
CALL db.labels() YIELD label
RETURN label AS rotulo_existente
ORDER BY rotulo_existente;

CALL db.relationshipTypes() YIELD relationshipType
RETURN relationshipType AS tipo_existente
ORDER BY tipo_existente;

SHOW CONSTRAINTS YIELD name, type, labelsOrTypes, properties
RETURN name AS restricao, type AS tipo, labelsOrTypes AS rotulos, properties AS propriedades
ORDER BY restricao;

SHOW INDEXES YIELD name, type, labelsOrTypes, properties
RETURN name AS indice, type AS tipo, labelsOrTypes AS rotulos, properties AS propriedades
ORDER BY indice;

// 2. Rótulos planejados em conflito: os que começam por um prefixo que o outro projeto usa, ou que já estão em
//    algum nó sem :Enem. Resposta vazia: nenhum conflito.
WITH ['Enem',
      'EnemMatrizDeReferencia', 'EnemEixoCognitivo', 'EnemAreaDoConhecimento', 'EnemMatrizDeArea',
      'EnemCompetenciaDeArea', 'EnemHabilidade',
      'EnemEdicaoDoEnem', 'EnemProva', 'EnemProvaRegular', 'EnemProvaDeReaplicacao',
      'EnemCaderno', 'EnemCadernoAdaptado', 'EnemQuestao', 'EnemItem'] AS planejados,
     ['Ano', 'AreaConhecimento', 'ComponenteCurricular', 'UnidadeTematica', 'ObjetoConhecimento',
      'Habilidade'] AS prefixos_usados
UNWIND planejados AS rotulo
WITH rotulo, prefixos_usados
WHERE any(prefixo IN prefixos_usados WHERE rotulo STARTS WITH prefixo)
   OR COUNT { MATCH (n) WHERE rotulo IN labels(n) AND NOT n:Enem } > 0
RETURN rotulo AS rotulo_em_conflito;

// 3. Tipos de relação planejados em conflito: os que o outro projeto usa, ou que já ligam algum nó sem :Enem.
//    Resposta vazia: nenhum conflito.
WITH ['TEM_EIXO_COGNITIVO', 'TEM_MATRIZ_DE_AREA', 'TEM_COMPETENCIA', 'TEM_HABILIDADE', 'REFERE_SE_A',
      'TEM_PROVA', 'PERTENCE_A', 'TEM_CADERNO', 'TEM_QUESTAO', 'APRESENTA', 'AVALIA'] AS planejados,
     ['TEM_AREA', 'TEM_COMPONENTE', 'TEM_UNIDADE', 'TEM_OBJETO', 'DESENVOLVE',
      'DESENVOLVE_HABILIDADE'] AS tipos_usados
UNWIND planejados AS tipo
WITH tipo, tipos_usados
WHERE tipo IN tipos_usados
   OR COUNT { MATCH (a)-[r]->(b) WHERE type(r) = tipo AND NOT (a:Enem AND b:Enem) } > 0
RETURN tipo AS tipo_em_conflito;

// 4. Contagens. As de fora deste trabalho (sem :Enem) têm de ser as mesmas antes e depois da carga.
RETURN COUNT { MATCH (n) WHERE NOT n:Enem } AS nos_sem_enem,
       COUNT { MATCH (a)-[r]->(b) WHERE NOT (a:Enem AND b:Enem) } AS relacoes_sem_enem,
       COUNT { MATCH (n:Enem) } AS nos_enem,
       COUNT { MATCH (a:Enem)-[r]->(b:Enem) } AS relacoes_enem;

// 5. Contagens deste trabalho, por rótulo e por tipo de relação.
MATCH (n:Enem)
UNWIND labels(n) AS rotulo
RETURN rotulo, count(*) AS nos
ORDER BY rotulo;

MATCH (:Enem)-[r]->(:Enem)
RETURN type(r) AS tipo, count(*) AS relacoes
ORDER BY tipo;

// 6. Cardinalidades do modelo que o grafo não cumpre: cada regra diz quantas relações de um tipo saem de (ou
//    chegam a) cada nó de um rótulo, no mínimo e no máximo (-1: sem máximo). Uma linha por regra violada, com
//    o número de nós em falta. O recorte viola duas, porque traz uma só matriz de área e uma só prova.
WITH [['EnemMatrizDeReferencia', 'TEM_EIXO_COGNITIVO', 'sai', 2, -1],
      ['EnemMatrizDeReferencia', 'TEM_MATRIZ_DE_AREA', 'sai', 2, -1],
      ['EnemEixoCognitivo', 'TEM_EIXO_COGNITIVO', 'chega', 1, 1],
      ['EnemMatrizDeArea', 'TEM_MATRIZ_DE_AREA', 'chega', 1, 1],
      ['EnemMatrizDeArea', 'TEM_COMPETENCIA', 'sai', 2, -1],
      ['EnemMatrizDeArea', 'REFERE_SE_A', 'sai', 1, 1],
      ['EnemAreaDoConhecimento', 'REFERE_SE_A', 'chega', 1, -1],
      ['EnemCompetenciaDeArea', 'TEM_COMPETENCIA', 'chega', 1, 1],
      ['EnemCompetenciaDeArea', 'TEM_HABILIDADE', 'sai', 2, -1],
      ['EnemHabilidade', 'TEM_HABILIDADE', 'chega', 1, 1],
      ['EnemEdicaoDoEnem', 'TEM_PROVA', 'sai', 2, -1],
      ['EnemProva', 'TEM_PROVA', 'chega', 1, 1],
      ['EnemProva', 'PERTENCE_A', 'sai', 1, 1],
      ['EnemProva', 'TEM_CADERNO', 'sai', 1, -1],
      ['EnemCaderno', 'TEM_CADERNO', 'chega', 1, 1],
      ['EnemCaderno', 'TEM_QUESTAO', 'sai', 2, -1],
      ['EnemQuestao', 'TEM_QUESTAO', 'chega', 1, 1],
      ['EnemQuestao', 'APRESENTA', 'sai', 1, 1],
      ['EnemItem', 'APRESENTA', 'chega', 1, -1],
      ['EnemItem', 'AVALIA', 'sai', 1, 1]] AS regras
UNWIND regras AS regra
MATCH (n:Enem)
WHERE regra[0] IN labels(n)
WITH regra, n,
     CASE regra[2]
       WHEN 'sai' THEN COUNT { (n)-[r]->() WHERE type(r) = regra[1] }
       ELSE COUNT { (n)<-[r]-() WHERE type(r) = regra[1] }
     END AS grau
WHERE grau < regra[3] OR (regra[4] >= 0 AND grau > regra[4])
RETURN regra[0] AS rotulo, regra[1] AS relacao, regra[2] AS sentido, regra[3] AS minimo, regra[4] AS maximo,
       grau, count(n) AS nos
ORDER BY rotulo, relacao;
