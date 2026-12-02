"""E5.2 — Confere as respostas das questões de competência (QC1 a QC6).

Roda no Neo4j cada consulta do cypher/04_consultas.cypher, só de leitura, e compara a resposta com a calculada
direto dos arquivos, sem passar pelo grafo: os CSVs da matriz (dados/importacao/) e o arquivo de itens do INEP
(dados/ITENS_PROVA_2018.csv). Mostra cada resposta como o grafo a deu e termina com erro se alguma não bater.

As consultas trazem os valores do recorte (área MT, habilidade H20, prova regular de 2018); as respostas dos
arquivos são calculadas com os mesmos valores, a partir das linhas do caderno 459.

Uso, da raiz do trabalho, com as credenciais do .env.local:
    set -a; . <raiz do TCC>/.env.local; set +a
    NEO4J_ADDRESS=bolt://127.0.0.1:7687 NEO4J_USERNAME="$NEO4J_USER" python3 scripts/conferir_qcs.py

--cadernos troca os cadernos de onde saem as respostas dos arquivos (padrão: 459, o que está no grafo). Serve
para testar a conferência: com outro caderno, as respostas que dependem das posições têm de deixar de bater.
"""

import argparse
import csv
import os
import re
import subprocess
import sys
from collections import defaultdict
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
CONSULTAS = RAIZ / "cypher" / "04_consultas.cypher"
IMPORTACAO = RAIZ / "dados" / "importacao"
ITENS = RAIZ / "dados" / "ITENS_PROVA_2018.csv"
AREA, HABILIDADE = "MT", 20                     # os valores escritos nas consultas


# --- Leitura das consultas e das respostas do Neo4j -----------------------------------------------------------

def consultas_do_arquivo(caminho):
    """Os trios (rótulo, pergunta, consulta) do arquivo, na ordem. Cada consulta vem depois de um comentário
    "// QCn — pergunta", que pode continuar nas linhas de comentário seguintes."""
    resultado, rotulo, pergunta, corpo = [], None, [], []
    for linha in caminho.read_text(encoding="utf-8").split("\n"):
        m = re.match(r"// (QC\d[a-z]?) — (.*)", linha)
        if m:
            rotulo, pergunta, corpo = m.group(1), [m.group(2)], []
        elif linha.startswith("//"):
            if rotulo and not corpo:
                pergunta.append(linha[2:].strip())
        elif rotulo and linha.strip():
            corpo.append(linha)
            if linha.rstrip().endswith(";"):
                resultado.append((rotulo, " ".join(pergunta), "\n".join(corpo).rstrip().rstrip(";")))
                rotulo = None
    return resultado


def ler_valor(texto, i):
    """Lê um valor do formato plain do cypher-shell a partir da posição i; devolve o valor e a posição seguinte."""
    while texto[i] == " ":
        i += 1
    if texto[i] == '"':
        valor, i = [], i + 1
        while texto[i] != '"':
            if texto[i] == "\\":
                i += 1
            valor.append(texto[i])
            i += 1
        return "".join(valor), i + 1
    if texto[i] in "[{":
        lista, fim, elementos = texto[i] == "[", "]" if texto[i] == "[" else "}", []
        i += 1
        while True:
            while texto[i] in ", ":
                i += 1
            if texto[i] == fim:
                return (elementos if lista else dict(elementos)), i + 1
            if lista:
                valor, i = ler_valor(texto, i)
                elementos.append(valor)
            else:
                dois_pontos = texto.index(":", i)
                chave = texto[i:dois_pontos].strip()
                valor, i = ler_valor(texto, dois_pontos + 1)
                elementos.append((chave, valor))
    j = i
    while j < len(texto) and texto[j] not in ",]}":
        j += 1
    bruto = texto[i:j].strip()
    if bruto == "NULL":
        return None, j
    if bruto in ("TRUE", "FALSE"):
        return bruto == "TRUE", j
    return (float(bruto) if any(x in bruto for x in ".eE") else int(bruto)), j


def ler_linha(linha):
    valores, i = [], 0
    while i < len(linha):
        valor, i = ler_valor(linha, i)
        valores.append(valor)
        while i < len(linha) and linha[i] in ", ":
            i += 1
    return tuple(valores)


def responder(consulta):
    """As linhas da resposta do Neo4j, como tuplas de valores Python."""
    comando = ["cypher-shell", "-d", os.environ["NEO4J_DATABASE"], "--access-mode", "read", "--format", "plain"]
    saida = subprocess.run(comando + [consulta], capture_output=True, text=True, encoding="utf-8")
    if saida.returncode != 0:
        sys.exit("erro na consulta: " + saida.stderr.strip()[:400])
    linhas = [linha for linha in saida.stdout.split("\n") if linha.strip()]
    return [ler_linha(linha) for linha in linhas[1:]]          # sem o cabeçalho


# --- As respostas calculadas dos arquivos ----------------------------------------------------------------------

def respostas_dos_arquivos(cadernos):
    with open(IMPORTACAO / f"matriz_{AREA.lower()}.csv", encoding="utf-8", newline="") as f:
        matriz = list(csv.DictReader(f))
    with open(IMPORTACAO / "eixos_cognitivos.csv", encoding="utf-8", newline="") as f:
        eixos = list(csv.DictReader(f))
    with open(ITENS, encoding="iso-8859-1", newline="") as f:
        linhas = [r for r in csv.DictReader(f, delimiter=";")
                  if r["CO_PROVA"] in cadernos and r["IN_ITEM_ABAN"] == "0" and r["SG_AREA"] == AREA]

    competencias = {}                                   # número -> (descrição, [números das habilidades])
    for r in matriz:
        c = int(r["competencia_numero"])
        competencias.setdefault(c, (r["competencia_descricao"], []))[1].append(int(r["habilidade_numero"]))
    competencia_de = {h: c for c, (_, hs) in competencias.items() for h in hs}
    habilidade = {int(r["habilidade_numero"]): r for r in matriz}

    itens = {}                                          # código -> (habilidade, b, gabarito, [(caderno, posição)])
    for r in linhas:
        b = float(r["NU_PARAM_B"]) if r["NU_PARAM_B"] else None
        item = itens.setdefault(int(r["CO_ITEM"]), (int(r["CO_HABILIDADE"]), b, r["TX_GABARITO"], []))
        item[3].append((int(r["CO_PROVA"]), int(r["CO_POSICAO"])))
    n_itens = defaultdict(int)                          # habilidade -> número de itens diferentes
    for h, _, _, _ in itens.values():
        n_itens[h] += 1

    r = {}
    r["QC1"] = sorted(((f"C{c}", descricao, [f"H{h}" for h in sorted(hs)])
                       for c, (descricao, hs) in competencias.items()), key=lambda t: t[0])
    h, c = HABILIDADE, competencia_de[HABILIDADE]
    r["QC2"] = [(f"H{h}", habilidade[h]["habilidade_descricao"], f"C{c}", competencias[c][0],
                 habilidade[h]["area_nome"], [f"H{x}" for x in sorted(competencias[c][1]) if x != h])]
    r["QC3"] = sorted(((int(x["CO_ITEM"]), int(x["CO_POSICAO"]), x["TX_GABARITO"], int(x["CO_PROVA"]), x["TX_COR"])
                       for x in linhas if int(x["CO_HABILIDADE"]) == h), key=lambda t: (t[3], t[1]))
    r["QC4"] = sorted(((f"C{c}", sum(n_itens[x] for x in hs), [f"H{x}: {n_itens[x]}" for x in sorted(hs)],
                        [f"H{x}" for x in sorted(hs) if n_itens[x] == 0])
                       for c, (_, hs) in competencias.items()), key=lambda t: (-t[1], t[0]))
    r["QC5"] = []
    for c, (_, hs) in sorted(competencias.items(), key=lambda t: f"C{t[0]}"):
        candidatos = {codigo: item for codigo, item in itens.items()
                      if competencia_de[item[0]] == c and item[1] is not None}
        if candidatos:
            maior = max(item[1] for item in candidatos.values())
            r["QC5"] += [(f"C{c}", codigo, f"H{item[0]}", item[1], item[2], posicao)
                         for codigo, item in sorted(candidatos.items()) if item[1] == maior
                         for _, posicao in sorted(item[3])]
    r["QC5"].sort(key=lambda t: (-t[3], t[0]))         # do mais difícil (maior b) para o menos difícil
    r["QC6"] = sorted(((e["numeral"], e["sigla"], e["nome"], e["descricao"]) for e in eixos), key=lambda t: t[0])
    return r


# --- Comparação e saída ----------------------------------------------------------------------------------------

def normalizar(valor):
    """Para comparar: listas de mapas sem ordem, números com 10 casas e tuplas no lugar de listas."""
    if isinstance(valor, dict):
        return tuple(sorted((k, normalizar(v)) for k, v in valor.items()))
    if isinstance(valor, (list, tuple)):
        elementos = [normalizar(v) for v in valor]
        if valor and all(isinstance(v, dict) for v in valor):
            elementos.sort()
        return tuple(elementos)
    if isinstance(valor, float):
        return round(valor, 10)
    return valor


def mostrar(valor):
    if isinstance(valor, list):
        return "[" + ", ".join(mostrar(v) for v in valor) + "]"
    if isinstance(valor, dict):
        return "{" + ", ".join(f"{k}: {mostrar(v)}" for k, v in sorted(valor.items())) + "}"
    texto = str(valor)
    return texto if len(texto) <= 60 else texto[:57] + "..."


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--cadernos", nargs="+", default=["459"])
    args = parser.parse_args()

    esperadas = respostas_dos_arquivos(args.cadernos)
    divergentes = []
    for rotulo, pergunta, consulta in consultas_do_arquivo(CONSULTAS):
        grafo = responder(consulta)
        bate = normalizar(grafo) == normalizar(esperadas[rotulo])
        print(f"{rotulo} — {pergunta}")
        for linha in grafo:
            print("    " + " | ".join(mostrar(v) for v in linha))
        if not grafo:
            print("    (resposta vazia)")
        print(f"  → {len(grafo)} linha{'' if len(grafo) == 1 else 's'}; "
              + ("bate com os arquivos" if bate else f"NÃO BATE: os arquivos dão {esperadas[rotulo]}"))
        if not bate:
            divergentes.append(rotulo)
    faltam = sorted(set(esperadas) - {r for r, _, _ in consultas_do_arquivo(CONSULTAS)})
    if faltam:
        divergentes += faltam
        print(f"sem consulta no arquivo: {', '.join(faltam)}")
    print("resultado:", "todas as QCs batem" if not divergentes else f"não batem: {', '.join(divergentes)}")
    return 1 if divergentes else 0


if __name__ == "__main__":
    sys.exit(main())
