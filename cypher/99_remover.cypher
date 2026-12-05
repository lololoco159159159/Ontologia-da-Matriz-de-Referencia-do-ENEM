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
DROP CONSTRAINT enem_posicao_no_caderno IF EXISTS;
DROP CONSTRAINT enem_item IF EXISTS;
