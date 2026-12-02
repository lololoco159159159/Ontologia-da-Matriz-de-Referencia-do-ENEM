// E4.4 — Carga do exame: a edição, a prova, o caderno, as questões e os itens de um caderno.
//
// Lê a cópia em UTF-8 do arquivo de itens do INEP (scripts/converter_itens.py), copiada para
// /var/lib/neo4j/import/enem/ (E4.3), e fica só com as linhas do caderno escolhido. Os itens abandonados
// (IN_ITEM_ABAN = 1) ficam fora. A área e a habilidade são achadas com MATCH, nunca criadas aqui: o
// 02_matriz.cypher roda antes, e uma linha cuja habilidade não está no grafo não entra. Tudo com MERGE: rodar de
// novo não duplica nada. Todo nó leva o rótulo :Enem.
//
// Parâmetros:
//   caderno    o código do caderno (CO_PROVA), como 459;
//   ano        o ano da edição, como 2018: o arquivo de itens não traz o ano, que vem do nome do arquivo e do
//              dicionário dos microdados;
//   aplicacao  'regular' ou 'reaplicacao': o dicionário marca os cadernos da reaplicação com "(Reaplicação)".
//              Com outro valor, nada é gravado;
//   recurso    null num caderno comum; 'Ledor' ou 'VideoprovaEmLibras' num caderno adaptado (no dicionário,
//              "Adaptada Ledor" e "Videoprova - Libras").
//
// Uso, para o caderno do recorte (459, Azul, aplicação regular):
//   set -a; . <raiz do TCC>/.env.local; set +a
//   NEO4J_ADDRESS=bolt://127.0.0.1:7687 NEO4J_USERNAME="$NEO4J_USER" \
//     cypher-shell -d "$NEO4J_DATABASE" -f cypher/03_itens.cypher \
//       --param 'caderno => 459' --param 'ano => 2018' --param "aplicacao => 'regular'" --param 'recurso => null'

LOAD CSV WITH HEADERS FROM 'file:///enem/itens_prova_2018.csv' AS linha FIELDTERMINATOR ';'
WITH linha
WHERE toInteger(linha.CO_PROVA) = $caderno
  AND linha.IN_ITEM_ABAN = '0'
  AND $aplicacao IN ['regular', 'reaplicacao']
MATCH (area:EnemAreaDoConhecimento:Enem {sigla: linha.SG_AREA})
MATCH (habilidade:EnemHabilidade:Enem {area: linha.SG_AREA, numero: toInteger(linha.CO_HABILIDADE)})

// A edição e a prova. A aplicação vira o rótulo do subkind; a chave da prova junta ano, área e aplicação.
MERGE (edicao:EnemEdicaoDoEnem:Enem {ano: $ano})
MERGE (prova:EnemProva:Enem {chave: toString($ano) + '-' + linha.SG_AREA + '-' + $aplicacao})
FOREACH (_ IN CASE WHEN $aplicacao = 'regular' THEN [1] ELSE [] END | SET prova:EnemProvaRegular)
FOREACH (_ IN CASE WHEN $aplicacao = 'reaplicacao' THEN [1] ELSE [] END | SET prova:EnemProvaDeReaplicacao)
MERGE (edicao)-[:TEM_PROVA]->(prova)
MERGE (prova)-[:PERTENCE_A]->(area)

// O caderno; num caderno adaptado, também o rótulo do subkind e o recurso.
MERGE (caderno:EnemCaderno:Enem {codigo: toInteger(linha.CO_PROVA)})
SET caderno.cor = linha.TX_COR
FOREACH (_ IN CASE WHEN $recurso IS NULL THEN [] ELSE [1] END |
  SET caderno:EnemCadernoAdaptado, caderno.recurso = $recurso)
MERGE (prova)-[:TEM_CADERNO]->(caderno)

// O item, com o que é dele em todos os cadernos. Um valor vazio não é gravado: a língua só existe em Linguagens,
// e os parâmetros da TRI faltam nos itens abandonados.
MERGE (item:EnemItem:Enem {codigo: toInteger(linha.CO_ITEM)})
SET item.gabarito = linha.TX_GABARITO,
    item.linguaEstrangeira = CASE linha.TP_LINGUA WHEN '0' THEN 'Ingles' WHEN '1' THEN 'Espanhol' END,
    item.parametroA = toFloat(linha.NU_PARAM_A),
    item.parametroB = toFloat(linha.NU_PARAM_B),
    item.parametroC = toFloat(linha.NU_PARAM_C)
MERGE (item)-[:AVALIA]->(habilidade)

// A questão: a posição do item neste caderno e a marca de item adaptado.
MERGE (questao:EnemQuestao:Enem {caderno: toInteger(linha.CO_PROVA), item: toInteger(linha.CO_ITEM)})
SET questao.posicao = toInteger(linha.CO_POSICAO),
    questao.itemAdaptado = (linha.IN_ITEM_ADAPTADO = '1')
MERGE (caderno)-[:TEM_QUESTAO]->(questao)
MERGE (questao)-[:APRESENTA]->(item);
