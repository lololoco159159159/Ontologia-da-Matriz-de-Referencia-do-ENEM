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

CREATE CONSTRAINT enem_edicao_do_enem IF NOT EXISTS
FOR (n:EnemEdicaoDoEnem) REQUIRE n.ano IS UNIQUE;

CREATE CONSTRAINT enem_prova IF NOT EXISTS
FOR (n:EnemProva) REQUIRE n.chave IS UNIQUE;

CREATE CONSTRAINT enem_caderno IF NOT EXISTS
FOR (n:EnemCaderno) REQUIRE n.codigo IS UNIQUE;

CREATE CONSTRAINT enem_posicao_no_caderno IF NOT EXISTS
FOR (n:EnemPosicaoNoCaderno) REQUIRE (n.caderno, n.item) IS UNIQUE;

CREATE CONSTRAINT enem_item IF NOT EXISTS
FOR (n:EnemItem) REQUIRE n.codigo IS UNIQUE;
