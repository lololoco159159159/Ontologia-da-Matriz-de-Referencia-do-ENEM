LOAD CSV WITH HEADERS FROM 'file:///enem/itens_prova_2018.csv' AS linha FIELDTERMINATOR ';'
WITH linha
WHERE linha.CO_PROVA = '459' AND linha.IN_ITEM_ABAN = '0'
MATCH (area:EnemAreaDoConhecimento:Enem {sigla: linha.SG_AREA})
MATCH (habilidade:EnemHabilidade:Enem {area: linha.SG_AREA, numero: toInteger(linha.CO_HABILIDADE)})
MERGE (edicao:EnemEdicaoDoEnem:Enem {ano: 2018})
MERGE (prova:EnemProva:Enem {chave: '2018-' + linha.SG_AREA + '-regular'})
SET prova:EnemProvaRegular
MERGE (edicao)-[:TEM_PROVA]->(prova)
MERGE (prova)-[:PERTENCE_A]->(area)
MERGE (caderno:EnemCaderno:Enem {codigo: toInteger(linha.CO_PROVA)})
SET caderno.cor = linha.TX_COR
MERGE (prova)-[:TEM_CADERNO]->(caderno)
MERGE (item:EnemItem:Enem {codigo: toInteger(linha.CO_ITEM)})
SET item.gabarito = linha.TX_GABARITO,
    item.linguaEstrangeira = CASE linha.TP_LINGUA WHEN '0' THEN 'Ingles' WHEN '1' THEN 'Espanhol' END,
    item.parametroA = toFloat(linha.NU_PARAM_A),
    item.parametroB = toFloat(linha.NU_PARAM_B),
    item.parametroC = toFloat(linha.NU_PARAM_C)
MERGE (item)-[:AVALIA]->(habilidade)
MERGE (questao:EnemQuestao:Enem {caderno: toInteger(linha.CO_PROVA), item: toInteger(linha.CO_ITEM)})
SET questao.posicao = toInteger(linha.CO_POSICAO),
    questao.itemAdaptado = (linha.IN_ITEM_ADAPTADO = '1')
MERGE (caderno)-[:TEM_QUESTAO]->(questao)
MERGE (questao)-[:APRESENTA]->(item);
