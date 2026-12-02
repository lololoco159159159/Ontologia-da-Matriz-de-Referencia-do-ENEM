"""E4.1 — Extrai da Matriz de Referência (PDF do INEP) os eixos cognitivos e a matriz de uma área, em CSV.

Lê o texto do PDF com o pdftotext, no modo -layout, que mantém as quebras de linha do PDF. O modo padrão não
serve: ao juntar as linhas, ele apaga o hífen de "histórico-geográficos" (eixo II). As quebras de página viram
quebras de linha; as competências 4 e 7 de Matemática começam logo depois de uma.

O texto fica igual ao do PDF, só com as linhas quebradas juntadas: com um espaço, ou sem espaço quando a linha
termina em hífen colado a uma palavra, que é mantido.

Uso, da raiz do trabalho:
    python3 scripts/extrair_matriz.py              # Matemática (MT)
    python3 scripts/extrair_matriz.py --area CN    # outra área

Grava, em dados/importacao/:
    eixos_cognitivos.csv     um eixo por linha;
    matriz_<area>.csv        uma habilidade por linha, com a competência e a matriz a que pertence.
"""

import argparse
import csv
import re
import subprocess
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
PDF = RAIZ / "dados" / "matriz_referencia.pdf"

# As siglas são as do dicionário dos microdados (planilha ITENS_PROVA_2018, coluna SG_AREA: CH Ciências
# Humanas, CN Ciências da Natureza, LC Linguagens e Códigos, MT Matemática). Os nomes são os dos títulos das
# seções do PDF, depois de "Matriz de Referência de".
AREAS = {
    "LC": "Linguagens, Códigos e suas Tecnologias",
    "MT": "Matemática e suas Tecnologias",
    "CN": "Ciências da Natureza e suas Tecnologias",
    "CH": "Ciências Humanas e suas Tecnologias",
}

TITULO_DE_AREA = "Matriz de Referência de "
INICIO_DO_ANEXO = "Objetos de conhecimento"
# O PDF separa o número do texto com hífen ou com travessão (–), conforme a área.
TRACO = "[-–]"


def linhas_do_pdf(pdf):
    """As linhas do texto do PDF, sem o recuo do modo -layout e sem as linhas vazias."""
    saida = subprocess.run(
        ["pdftotext", "-layout", "-enc", "UTF-8", str(pdf), "-"],
        capture_output=True, check=True, text=True, encoding="utf-8",
    ).stdout
    return [linha.strip() for linha in saida.replace("\f", "\n").split("\n") if linha.strip()]


def juntar(partes):
    """Junta as linhas de uma entrada como o texto corrido do PDF."""
    texto = partes[0]
    for parte in partes[1:]:
        if texto.endswith("-") and not texto.endswith(" -"):
            texto += parte
        else:
            texto += " " + parte
    return texto


def agrupar(linhas, inicio):
    """Agrupa as linhas em entradas: a linha que casa com `inicio` abre uma entrada, e as seguintes a continuam."""
    entradas = []
    for linha in linhas:
        if re.match(inicio, linha):
            entradas.append([linha])
        elif entradas:
            entradas[-1].append(linha)
        else:
            raise ValueError(f"linha antes da primeira entrada: {linha!r}")
    return [juntar(partes) for partes in entradas]


def eixos_cognitivos(linhas):
    """O título do documento e os eixos cognitivos: (numeral, sigla, nome, descrição)."""
    i = next(k for k, linha in enumerate(linhas) if linha.startswith("EIXOS COGNITIVOS"))
    titulo = linhas[i - 1]
    fim = next(k for k in range(i + 1, len(linhas)) if linhas[k].startswith(TITULO_DE_AREA))
    eixos = []
    for entrada in agrupar(linhas[i + 1:fim], r"[IVX]+\. "):
        m = re.fullmatch(r"([IVX]+)\. (.+?) \(([A-Z]+)\): (.+)", entrada)
        if not m:
            raise ValueError(f"eixo fora do formato esperado: {entrada!r}")
        numeral, nome, sigla, descricao = m.groups()
        eixos.append((numeral, sigla, nome, descricao))
    numerais = [e[0] for e in eixos]
    if numerais != ["I", "II", "III", "IV", "V"][:len(numerais)] or not numerais:
        raise ValueError(f"eixos fora de ordem: {numerais}")
    return titulo, eixos


def matriz_de_area(linhas, sigla):
    """A matriz de uma área: o título da seção e as competências, cada uma com as suas habilidades."""
    titulo = TITULO_DE_AREA + AREAS[sigla]
    i = linhas.index(titulo)
    fim = next(
        (k for k in range(i + 1, len(linhas))
         if linhas[k].startswith(TITULO_DE_AREA) or linhas[k].startswith(INICIO_DO_ANEXO)),
        len(linhas),
    )
    competencias = []
    for entrada in agrupar(linhas[i + 1:fim], rf"(Competência de área \d+|H\d+) {TRACO} "):
        c = re.fullmatch(rf"Competência de área (\d+) {TRACO} (.+)", entrada)
        h = re.fullmatch(rf"H(\d+) {TRACO} (.+)", entrada)
        if c:
            competencias.append((int(c.group(1)), c.group(2), []))
        elif h and competencias:
            competencias[-1][2].append((int(h.group(1)), h.group(2)))
        else:
            raise ValueError(f"entrada fora do formato esperado: {entrada!r}")

    # A numeração tem de fechar: competências de 1 a n, e habilidades em sequência contínua de 1 em diante.
    if [c[0] for c in competencias] != list(range(1, len(competencias) + 1)):
        raise ValueError(f"competências fora de sequência: {[c[0] for c in competencias]}")
    numeros = [h[0] for c in competencias for h in c[2]]
    if numeros != list(range(1, len(numeros) + 1)):
        raise ValueError(f"habilidades fora de sequência: {numeros}")
    if any(not c[2] for c in competencias):
        raise ValueError("competência sem habilidade")
    return titulo, competencias


def gravar(caminho, cabecalho, linhas):
    with open(caminho, "w", encoding="utf-8", newline="") as arquivo:
        escritor = csv.writer(arquivo, lineterminator="\n")
        escritor.writerow(cabecalho)
        escritor.writerows(linhas)


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--area", choices=sorted(AREAS), default="MT", help="sigla da área (padrão: MT)")
    parser.add_argument("--saida", type=Path, default=RAIZ / "dados" / "importacao",
                        help="pasta dos CSVs (padrão: dados/importacao)")
    args = parser.parse_args()

    linhas = linhas_do_pdf(PDF)
    titulo, eixos = eixos_cognitivos(linhas)
    titulo_area, competencias = matriz_de_area(linhas, args.area)

    args.saida.mkdir(parents=True, exist_ok=True)
    gravar(args.saida / "eixos_cognitivos.csv",
           ["matriz_referencia", "numeral", "sigla", "nome", "descricao"],
           [(titulo, *eixo) for eixo in eixos])
    gravar(args.saida / f"matriz_{args.area.lower()}.csv",
           ["matriz_referencia", "matriz_area", "area_sigla", "area_nome",
            "competencia_numero", "competencia_descricao", "habilidade_numero", "habilidade_descricao"],
           [(titulo, titulo_area, args.area, AREAS[args.area], c_num, c_desc, h_num, h_desc)
            for c_num, c_desc, habilidades in competencias
            for h_num, h_desc in habilidades])

    print(f"{titulo}: {len(eixos)} eixos cognitivos ({', '.join(e[1] for e in eixos)})")
    print(f"{titulo_area}: {len(competencias)} competências, "
          f"{sum(len(c[2]) for c in competencias)} habilidades")
    for c_num, _, habilidades in competencias:
        print(f"  C{c_num}: H{habilidades[0][0]}–H{habilidades[-1][0]} ({len(habilidades)})")


if __name__ == "__main__":
    sys.exit(main())
