// E3.2 — Restrições de unicidade, uma por classe com chave natural.
//
// Roda uma vez, antes da carga (E4.4); com IF NOT EXISTS, rodar de novo não muda nada. Todas têm o nome
// enem_* e são removidas pelo 99_remover.cypher. As chaves usam só valores reais. As compostas usam
// propriedades técnicas, copiadas dos dados para identificar o nó:
//   - area (a sigla da área, como MT) na competência e na habilidade;
//   - caderno e item (os códigos do INEP) na questão: em Linguagens, as posições 1 a 5 têm duas questões cada,
//     então a posição não identifica a questão;
//   - chave na prova: ano, área e aplicação, como 2018-MT-regular, porque a aplicação é um rótulo
//     (EnemProvaRegular ou EnemProvaDeReaplicacao), e não uma propriedade.
//
// Uso, com as credenciais do .env.local:
//   set -a; . <raiz do TCC>/.env.local; set +a
//   NEO4J_ADDRESS=bolt://127.0.0.1:7687 NEO4J_USERNAME="$NEO4J_USER" \
//     cypher-shell -d "$NEO4J_DATABASE" -f cypher/01_restricoes.cypher

// Pacote matriz.
CREATE CONSTRAINT enem_matriz_de_referencia IF NOT EXISTS
FOR (n:EnemMatrizDeReferencia) REQUIRE n.nome IS UNIQUE;

CREATE CONSTRAINT enem_eixo_cognitivo IF NOT EXISTS
FOR (n:EnemEixoCognitivo) REQUIRE n.sigla IS UNIQUE;

CREATE CONSTRAINT enem_area_do_conhecimento IF NOT EXISTS
FOR (n:EnemAreaDoConhecimento) REQUIRE n.sigla IS UNIQUE;

CREATE CONSTRAINT enem_matriz_de_area IF NOT EXISTS
FOR (n:EnemMatrizDeArea) REQUIRE n.nome IS UNIQUE;

CREATE CONSTRAINT enem_competencia_de_area IF NOT EXISTS
FOR (n:EnemCompetenciaDeArea) REQUIRE (n.area, n.numero) IS UNIQUE;

CREATE CONSTRAINT enem_habilidade IF NOT EXISTS
FOR (n:EnemHabilidade) REQUIRE (n.area, n.numero) IS UNIQUE;

// Pacote exame.
CREATE CONSTRAINT enem_edicao_do_enem IF NOT EXISTS
FOR (n:EnemEdicaoDoEnem) REQUIRE n.ano IS UNIQUE;

CREATE CONSTRAINT enem_prova IF NOT EXISTS
FOR (n:EnemProva) REQUIRE n.chave IS UNIQUE;

CREATE CONSTRAINT enem_caderno IF NOT EXISTS
FOR (n:EnemCaderno) REQUIRE n.codigo IS UNIQUE;

CREATE CONSTRAINT enem_questao IF NOT EXISTS
FOR (n:EnemQuestao) REQUIRE (n.caderno, n.item) IS UNIQUE;

CREATE CONSTRAINT enem_item IF NOT EXISTS
FOR (n:EnemItem) REQUIRE n.codigo IS UNIQUE;
