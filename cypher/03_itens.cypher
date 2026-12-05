LOAD CSV WITH HEADERS FROM 'file:///enem/itens_prova_2018.csv' AS linha FIELDTERMINATOR ';'
WITH linha
WHERE linha.CO_PROVA = '459'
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
SET item:EnemQuestao,
    item.gabarito = CASE WHEN linha.TX_GABARITO IN ['A', 'B', 'C', 'D', 'E'] THEN linha.TX_GABARITO END
MERGE (item)-[:AVALIA]->(habilidade)
MERGE (posicao:EnemPosicaoNoCaderno:Enem {caderno: toInteger(linha.CO_PROVA), item: toInteger(linha.CO_ITEM)})
SET posicao.numero = toInteger(linha.CO_POSICAO),
    posicao.itemAdaptado = (linha.IN_ITEM_ADAPTADO = '1')
MERGE (posicao)-[:MEDEIA_CADERNO]->(caderno)
MERGE (posicao)-[:MEDEIA_QUESTAO]->(item);

LOAD CSV WITH HEADERS FROM 'file:///enem/itens_prova_2018.csv' AS linha FIELDTERMINATOR ';'
WITH linha
WHERE linha.CO_PROVA = '459' AND linha.IN_ITEM_ABAN = '0'
MATCH (item:EnemItem:Enem {codigo: toInteger(linha.CO_ITEM)})
SET item:EnemItemCalibrado,
    item.discriminacao = toFloat(linha.NU_PARAM_A),
    item.dificuldade = toFloat(linha.NU_PARAM_B),
    item.acertoAoAcaso = toFloat(linha.NU_PARAM_C);

LOAD CSV WITH HEADERS FROM 'file:///enem/itens_prova_2018.csv' AS linha FIELDTERMINATOR ';'
WITH linha
WHERE linha.CO_PROVA = '459' AND linha.IN_ITEM_ABAN = '1'
MATCH (item:EnemItem:Enem {codigo: toInteger(linha.CO_ITEM)})
SET item:EnemItemAbandonado,
    item.motivo = CASE linha.TX_MOTIVO_ABAN WHEN 'Anulado' THEN 'Anulado' ELSE 'SemConvergenciaDaTRI' END;

LOAD CSV WITH HEADERS FROM 'file:///enem/itens_prova_2018.csv' AS linha FIELDTERMINATOR ';'
WITH linha
WHERE linha.CO_PROVA = '459' AND linha.TP_LINGUA IN ['0', '1']
MATCH (item:EnemItem:Enem {codigo: toInteger(linha.CO_ITEM)})
SET item:EnemItemDeLinguaEstrangeira,
    item.lingua = CASE linha.TP_LINGUA WHEN '0' THEN 'Ingles' ELSE 'Espanhol' END;
