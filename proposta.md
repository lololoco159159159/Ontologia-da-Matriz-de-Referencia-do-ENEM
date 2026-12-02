PROPOSTA DE TRABALHO
Ontologia da Matriz de Referência do ENEM e das questões das provas, com grafo em Neo4j
Lorenzo Fiorot e Paula Monteverde 

Tema e opção escolhida

Proponho a opção 4: uma ontologia de referência sobre o que o ENEM avalia e como cada questão se liga a isso, modelada em OntoUML com a extensão Tonto para o VS Code e implementada como grafo de propriedades no Neo4j. O A-box será populado pela importação de dados abertos do INEP.

Escopo

A ontologia cobre a Matriz de Referência do ENEM: as áreas do conhecimento, as competências de cada área, as habilidades de cada competência e os eixos cognitivos comuns a todas as áreas. Cobre também a aplicação do exame: a edição, as provas de cada área, os cadernos e os itens (questões), com o gabarito, a posição em cada caderno e a habilidade que cada item avalia.
O A-box começa pela área de Matemática e suas Tecnologias (7 competências e 30 habilidades) e pelos itens dessa prova na edição de 2025, a mais recente com microdados publicados. A importação aceita as outras áreas e edições sem mudar o modelo.
Ficam de fora: os participantes e as notas, a redação, o cálculo da nota pela TRI (os parâmetros de cada item entram só como atributos), o enunciado das questões e qualquer alinhamento com a BNCC.

Usos e usuários potenciais

Professores e cursinhos: ver o que cada prova cobra e encontrar questões antigas de uma habilidade para montar listas e simulados.
Estudantes: priorizar o estudo pelas habilidades e competências mais cobradas.
Pesquisadores e gestores de avaliação: analisar como as provas cobrem a matriz, edição a edição.
Desenvolvedores de sistemas educacionais: recomendar questões por habilidade a partir do grafo.
Questões de competência

QC1. Quais competências e habilidades compõem a matriz de uma área do conhecimento?
QC2. A que competência e a que área pertence uma habilidade, e que outras habilidades estão na mesma competência?
QC3. Quais itens de uma prova avaliam uma habilidade, e em que posição aparecem em cada caderno?
QC4. Quais habilidades e competências foram mais cobradas em uma prova, e quais ficaram sem nenhum item?
QC5. Qual é o item mais difícil de cada competência, segundo o parâmetro de dificuldade da TRI?

Fontes em potencial

Matriz de Referência do ENEM (INEP): áreas, competências, habilidades e eixos cognitivos.
Microdados do ENEM (INEP, dados abertos): o arquivo de itens das provas, que traz, para cada questão, a prova, a posição, o gabarito, a habilidade avaliada e os parâmetros da TRI.

As do enem posso pegar aqui https://www.gov.br/inep/pt-br/acesso-a-informacao/dados-abertos/microdados/enem

Como será feito

O trabalho segue as fases do SABiO; os requisitos são as questões de competência acima.

1) Captura e formalização: modelo de referência em OntoUML, escrito na Tonto, com os diagramas e a descrição de cada classe e associação.
2) Projeto: cada classe vira um rótulo no Neo4j e cada associação, um tipo de relação; os códigos do item e da habilidade ganham restrição de unicidade.
3) Implementação: a matriz, transcrita para uma planilha CSV, e o arquivo de itens do INEP são carregados por scripts Cypher (LOAD CSV com MERGE), que podem rodar de novo sem duplicar nós.
4) Testes: consultas Cypher, os grafos do neo4j servem de exemplo, criação de consultar relevantes para apresentação.