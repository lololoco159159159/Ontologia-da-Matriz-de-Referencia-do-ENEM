// E5.3 — Exemplos de instanciação: três consultas para desenhar o grafo no Neo4j Browser, só leitura.
//
// No Browser (http://localhost:7474, com o usuário e a senha do .env.local), cole uma consulta por vez. Cada uma
// devolve caminhos, que o Browser desenha como grafo; o desenho é exportado pelo ícone de download do quadro do
// resultado (PNG ou SVG), para relatorio/figuras/. Para mostrar no círculo de cada nó uma propriedade em vez do
// rótulo, clique no rótulo na legenda do quadro e escolha a propriedade (o número da habilidade, o código do
// item, a posição da questão...).

// Exemplo 1 — A estrutura da Matriz de Referência: os 5 eixos cognitivos e a matriz de Matemática, com a área,
// as 7 competências e as 30 habilidades (45 nós e 44 relações).
MATCH caminho = (:EnemMatrizDeReferencia:Enem)
      -[:TEM_EIXO_COGNITIVO|TEM_MATRIZ_DE_AREA|REFERE_SE_A|TEM_COMPETENCIA|TEM_HABILIDADE*]->()
RETURN caminho;

// Exemplo 2 — Uma competência com as suas habilidades, os itens que as avaliam e as questões do caderno que os
// apresentam: a competência 6 de Matemática, com as H24 a H26, 5 itens e 5 questões do caderno 459 (15 nós e
// 18 relações). Para outra competência, troque o número.
MATCH caminho = (:EnemCompetenciaDeArea:Enem {area: 'MT', numero: 6})-[:TEM_HABILIDADE]->(:EnemHabilidade:Enem)
      <-[:AVALIA]-(:EnemItem:Enem)<-[:APRESENTA]-(:EnemQuestao:Enem)<-[:TEM_QUESTAO]-(:EnemCaderno:Enem)
RETURN caminho;

// Exemplo 3 — Um item no contexto do exame e da matriz: da edição à questão da posição 180 do caderno 459, ao
// item que ela apresenta (o 85892, o mais difícil da prova) e à habilidade que ele avalia, subindo pela
// competência e pela matriz de área até a área, que fecha o ciclo na prova (9 nós e 9 relações).
MATCH caminho = (:EnemEdicaoDoEnem:Enem {ano: 2018})-[:TEM_PROVA]->(p:EnemProva:Enem)
      -[:TEM_CADERNO]->(:EnemCaderno:Enem {codigo: 459})-[:TEM_QUESTAO]->(:EnemQuestao:Enem {posicao: 180})
      -[:APRESENTA]->(:EnemItem:Enem)-[:AVALIA]->(:EnemHabilidade:Enem)<-[:TEM_HABILIDADE]-(:EnemCompetenciaDeArea:Enem)
      <-[:TEM_COMPETENCIA]-(:EnemMatrizDeArea:Enem)-[:REFERE_SE_A]->(:EnemAreaDoConhecimento:Enem)<-[:PERTENCE_A]-(p)
RETURN caminho;
