"""E4.2 — Converte o arquivo de itens do INEP para UTF-8, com quebras de linha LF, para o LOAD CSV do Neo4j.

O original, dados/ITENS_PROVA_2018.csv, está em ISO-8859-1, separado por ';', com quebras de linha CRLF, e não é
alterado. A cópia tem todas as linhas e as mesmas colunas: o filtro do caderno fica no Cypher, por parâmetro
(cypher/03_itens.cypher). Depois de gravar, o script relê os dois arquivos e confere que o conteúdo é o mesmo.

Uso, da raiz do trabalho:
    python3 scripts/converter_itens.py

Grava dados/importacao/itens_prova_2018.csv.
"""

import csv
import io
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
ORIGINAL = RAIZ / "dados" / "ITENS_PROVA_2018.csv"
COPIA = RAIZ / "dados" / "importacao" / "itens_prova_2018.csv"


def registros(texto):
    return list(csv.reader(io.StringIO(texto, newline=""), delimiter=";"))


def main():
    texto = ORIGINAL.read_bytes().decode("iso-8859-1")
    if texto.replace("\r\n", "").count("\r") or texto.replace("\r\n", "").count("\n"):
        raise ValueError("quebra de linha fora do padrão CRLF no original")
    convertido = texto.replace("\r\n", "\n")

    COPIA.parent.mkdir(parents=True, exist_ok=True)
    COPIA.write_bytes(convertido.encode("utf-8"))

    antes = registros(texto)
    depois = registros(COPIA.read_bytes().decode("utf-8"))
    if antes != depois:
        raise ValueError("a cópia não tem o mesmo conteúdo do original")
    colunas = {len(r) for r in depois}
    print(f"{COPIA.relative_to(RAIZ)}: {len(depois) - 1} linhas de dados e o cabeçalho, "
          f"{colunas.pop() if len(colunas) == 1 else colunas} colunas, conteúdo igual ao do original")


if __name__ == "__main__":
    sys.exit(main())
