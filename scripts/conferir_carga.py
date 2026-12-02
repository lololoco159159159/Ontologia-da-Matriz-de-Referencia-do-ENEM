"""E4.5 — Confere a carga: compara, campo a campo, o que está no grafo com os arquivos de origem.

Lê o Neo4j pelo cypher-shell, só com consultas de leitura, e compara:
  - os eixos cognitivos com dados/importacao/eixos_cognitivos.csv;
  - a matriz da área, uma linha por habilidade, com dados/importacao/matriz_<área>.csv;
  - as questões do caderno com as linhas válidas (IN_ITEM_ABAN = 0) do arquivo de itens do INEP.
Cada leitura segue as relações do grafo (edição → prova → caderno → questão → item → habilidade, por exemplo),
então confere também as ligações. Por fim, lista as propriedades gravadas em cada rótulo.

Uso, da raiz do trabalho, com as credenciais do .env.local (os parâmetros padrão são os do recorte):
    set -a; . <raiz do TCC>/.env.local; set +a
    NEO4J_ADDRESS=bolt://127.0.0.1:7687 NEO4J_USERNAME="$NEO4J_USER" \
      python3 scripts/conferir_carga.py [--area MT] [--caderno 459] [--ano 2018] [--aplicacao regular] [--recurso R]

Termina com erro se houver alguma divergência.
"""

import argparse
import csv
import os
import subprocess
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
IMPORTACAO = RAIZ / "dados" / "importacao"
ITENS = RAIZ / "dados" / "ITENS_PROVA_2018.csv"
LINGUA = {"0": "Ingles", "1": "Espanhol", "": ""}


def consulta(cypher, **parametros):
    """As linhas da resposta, sem o cabeçalho; cada consulta devolve uma coluna de texto."""
    comando = ["cypher-shell", "-d", os.environ["NEO4J_DATABASE"], "--access-mode", "read", "--format", "plain"]
    for nome, valor in parametros.items():
        comando += ["--param", f"{nome} => {valor!r}"]
    saida = subprocess.run(comando + [cypher], capture_output=True, text=True, encoding="utf-8")
    if saida.returncode != 0:
        sys.exit("erro na consulta: " + saida.stderr.strip()[:300])
    linhas = saida.stdout.rstrip("\n").split("\n")[1:]
    return [linha[1:-1] if linha.startswith('"') else linha for linha in linhas]


def ler_csv(caminho):
    with open(caminho, encoding="utf-8", newline="") as arquivo:
        return ["|".join(linha) for linha in list(csv.reader(arquivo))[1:]]


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--area", default="MT")
    parser.add_argument("--caderno", type=int, default=459)
    parser.add_argument("--ano", type=int, default=2018)
    parser.add_argument("--aplicacao", choices=["regular", "reaplicacao"], default="regular")
    parser.add_argument("--recurso", choices=["Ledor", "VideoprovaEmLibras"], default=None)
    args = parser.parse_args()
    divergencias = 0

    # 1. Eixos cognitivos.
    grafo = consulta("MATCH (m:EnemMatrizDeReferencia:Enem)-[:TEM_EIXO_COGNITIVO]->(e:EnemEixoCognitivo:Enem) "
                     "RETURN m.nome + '|' + e.numeral + '|' + e.sigla + '|' + e.nome + '|' + e.descricao "
                     "ORDER BY e.numeral")
    fonte = ler_csv(IMPORTACAO / "eixos_cognitivos.csv")
    iguais = grafo == fonte
    divergencias += not iguais
    print(f"eixos cognitivos: {len(grafo)} no grafo, {len(fonte)} no CSV, {'iguais' if iguais else 'DIFERENTES'}")

    # 2. Matriz da área.
    grafo = consulta("MATCH (m:EnemMatrizDeReferencia:Enem)-[:TEM_MATRIZ_DE_AREA]->(ma:EnemMatrizDeArea:Enem)"
                     "-[:REFERE_SE_A]->(a:EnemAreaDoConhecimento:Enem {sigla: $area}), "
                     "(ma)-[:TEM_COMPETENCIA]->(c:EnemCompetenciaDeArea:Enem)-[:TEM_HABILIDADE]->(h:EnemHabilidade:Enem) "
                     "RETURN m.nome + '|' + ma.nome + '|' + a.sigla + '|' + a.nome + '|' + toString(c.numero) + '|' "
                     "+ c.descricao + '|' + toString(h.numero) + '|' + h.descricao ORDER BY h.numero",
                     area=args.area)
    fonte = ler_csv(IMPORTACAO / f"matriz_{args.area.lower()}.csv")
    iguais = grafo == fonte
    divergencias += not iguais
    print(f"matriz {args.area}: {len(grafo)} habilidades no grafo, {len(fonte)} no CSV, "
          f"{'iguais' if iguais else 'DIFERENTES'}")

    # 3. Questões do caderno.
    grafo = consulta("MATCH (ed:EnemEdicaoDoEnem:Enem)-[:TEM_PROVA]->(p:EnemProva:Enem)"
                     "-[:TEM_CADERNO]->(cad:EnemCaderno:Enem {codigo: $caderno})"
                     "-[:TEM_QUESTAO]->(q:EnemQuestao:Enem)-[:APRESENTA]->(i:EnemItem:Enem)"
                     "-[:AVALIA]->(h:EnemHabilidade:Enem), (p)-[:PERTENCE_A]->(a:EnemAreaDoConhecimento:Enem) "
                     "RETURN toString(q.posicao) + '|' + a.sigla + '|' + toString(i.codigo) + '|' + i.gabarito + '|' "
                     "+ h.area + '|' + toString(h.numero) + '|' + coalesce(toString(i.parametroA), '') + '|' "
                     "+ coalesce(toString(i.parametroB), '') + '|' + coalesce(toString(i.parametroC), '') + '|' "
                     "+ coalesce(i.linguaEstrangeira, '') + '|' + toString(q.itemAdaptado) + '|' + cad.cor + '|' "
                     "+ toString(ed.ano) + '|' + p.chave + '|' "
                     "+ CASE WHEN p:EnemProvaRegular THEN 'regular' WHEN p:EnemProvaDeReaplicacao THEN 'reaplicacao' "
                     "ELSE '' END + '|' + CASE WHEN cad:EnemCadernoAdaptado THEN cad.recurso ELSE '' END "
                     "ORDER BY q.posicao, i.codigo",
                     caderno=args.caderno)
    with open(ITENS, encoding="iso-8859-1", newline="") as arquivo:
        fonte = [r for r in csv.DictReader(arquivo, delimiter=";")
                 if r["CO_PROVA"] == str(args.caderno) and r["IN_ITEM_ABAN"] == "0"]
    fonte.sort(key=lambda r: (int(r["CO_POSICAO"]), int(r["CO_ITEM"])))
    erradas = 0
    for linha, r in zip(grafo, fonte):
        g = linha.split("|")
        parametros_iguais = all(
            (g[6 + k] == "" and r[coluna] == "") or (g[6 + k] != "" and float(g[6 + k]) == float(r[coluna]))
            for k, coluna in enumerate(["NU_PARAM_A", "NU_PARAM_B", "NU_PARAM_C"]))
        esperado = [r["CO_POSICAO"], r["SG_AREA"], r["CO_ITEM"], r["TX_GABARITO"], r["SG_AREA"], r["CO_HABILIDADE"]]
        resto = [LINGUA[r["TP_LINGUA"]], str(r["IN_ITEM_ADAPTADO"] == "1").lower(), r["TX_COR"], str(args.ano),
                 f"{args.ano}-{r['SG_AREA']}-{args.aplicacao}", args.aplicacao, args.recurso or ""]
        if g[:6] != esperado or not parametros_iguais or g[9:] != resto:
            erradas += 1
            print(f"  DIFERENTE na posição {r['CO_POSICAO']}: grafo {linha} | arquivo {r}")
    erradas += abs(len(grafo) - len(fonte))
    divergencias += erradas
    print(f"caderno {args.caderno}: {len(grafo)} questões no grafo, {len(fonte)} linhas válidas no arquivo, "
          f"{erradas} diferenças")

    # 4. Propriedades gravadas em cada rótulo.
    print("propriedades por rótulo:")
    for linha in consulta("MATCH (n:Enem) UNWIND labels(n) AS r WITH r, n WHERE r <> 'Enem' UNWIND keys(n) AS k "
                          "WITH r, k ORDER BY k WITH r, collect(DISTINCT k) AS ks "
                          "RETURN r + ': ' + reduce(s = '', x IN ks | s + x + ' ') ORDER BY r"):
        print("  " + linha.strip())

    print("resultado:", "o grafo é igual às fontes" if divergencias == 0 else f"{divergencias} divergências")
    return 1 if divergencias else 0


if __name__ == "__main__":
    sys.exit(main())
