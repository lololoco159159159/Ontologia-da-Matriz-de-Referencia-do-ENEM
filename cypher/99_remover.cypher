// E4.6 — Remove do banco tudo o que este trabalho gravou: os nós com o rótulo :Enem, com as suas relações, e as
// restrições enem_*. Nenhum nó sem :Enem é apagado.
//
// Uso:
//   set -a; . <raiz do TCC>/.env.local; set +a
//   NEO4J_ADDRESS=bolt://127.0.0.1:7687 NEO4J_USERNAME="$NEO4J_USER" \
//     cypher-shell -d "$NEO4J_DATABASE" -f cypher/99_remover.cypher

MATCH (n:Enem) DETACH DELETE n;

DROP CONSTRAINT enem_matriz_de_referencia IF EXISTS;
DROP CONSTRAINT enem_eixo_cognitivo IF EXISTS;
DROP CONSTRAINT enem_area_do_conhecimento IF EXISTS;
DROP CONSTRAINT enem_matriz_de_area IF EXISTS;
DROP CONSTRAINT enem_competencia_de_area IF EXISTS;
DROP CONSTRAINT enem_habilidade IF EXISTS;
DROP CONSTRAINT enem_edicao_do_enem IF EXISTS;
DROP CONSTRAINT enem_prova IF EXISTS;
DROP CONSTRAINT enem_caderno IF EXISTS;
DROP CONSTRAINT enem_questao IF EXISTS;
DROP CONSTRAINT enem_item IF EXISTS;
