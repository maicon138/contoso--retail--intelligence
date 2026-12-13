"""
Auditoria de qualidade - Contoso Retail Intelligence.

Audita as 11 views dbo identificadas no banco ContosoBI_Analytics.
Para cada view, registra quantidade de linhas, valores nulos por coluna,
duplicidades encontradas dentro de cada lote e valores negativos em
colunas financeiras conhecidas, quando essas colunas existirem.

Observação: a detecção de duplicidades é feita dentro de cada lote de
leitura. Duplicidades entre lotes diferentes não são contabilizadas.
"""

import os
from pathlib import Path

import pandas as pd
from sqlalchemy import create_engine, inspect
from sqlalchemy.engine import URL


# ============================================================
# 1. CONFIGURAÇÕES
# ============================================================

BASE_DIR = Path(__file__).resolve().parent
ARQUIVO_RELATORIO = BASE_DIR / "relatorio_qualidade_contoso.csv"
TAMANHO_LOTE = 50_000

SERVER = os.getenv("SQL_SERVER")
DATABASE = os.getenv("SQL_DATABASE")
DRIVER = os.getenv("SQL_DRIVER", "ODBC Driver 17 for SQL Server")

# Views confirmadas na consulta enviada pelo usuário no SSMS.
VIEWS = [
    "vw_dim_calendario",
    "vw_dim_canais",
    "vw_dim_categorias",
    "vw_dim_clientes",
    "vw_dim_geografia",
    "vw_dim_lojas",
    "vw_dim_produtos",
    "vw_dim_promocoes",
    "vw_dim_subcategorias",
    "vw_dim_territorios",
    "vw_estoque",
    "vw_vendas_loja",
    "vw_vendas_online",
]

# Verificações negativas aplicadas somente quando a coluna existir.
# Valores negativos podem ser legítimos em outras colunas/indicadores.
COLUNAS_FINANCEIRAS = [
    "SalesAmount",
    "TotalCost",
    "DiscountAmount",
]


def criar_engine():
    """Cria a conexão com o SQL Server usando variáveis de ambiente."""
    if not SERVER or not DATABASE:
        raise ValueError(
            "Configure as variáveis de ambiente SQL_SERVER e SQL_DATABASE."
        )

    connection_url = URL.create(
        "mssql+pyodbc",
        host=SERVER,
        database=DATABASE,
        query={
            "driver": DRIVER,
            "trusted_connection": "yes",
        },
    )
    return create_engine(connection_url)


def auditar_view(engine, nome_view):
    """Lê uma view em lotes e retorna os resultados de qualidade."""
    query = f"SELECT * FROM dbo.[{nome_view}]"

    total_registros = 0
    total_duplicados_lotes = 0
    nulos_por_coluna = {}
    negativos_por_coluna = {}
    numero_lotes = 0

    lotes = pd.read_sql_query(
        query,
        engine,
        chunksize=TAMANHO_LOTE,
    )

    encontrou_registros = False

    for numero_lote, lote in enumerate(lotes, start=1):
        encontrou_registros = True
        numero_lotes = numero_lote
        total_registros += len(lote)

        # Contagem de nulos por coluna.
        contagem_nulos = lote.isna().sum()
        for coluna, quantidade in contagem_nulos.items():
            nulos_por_coluna[coluna] = (
                nulos_por_coluna.get(coluna, 0) + int(quantidade)
            )

        # Duplicidades detectadas somente dentro do lote atual.
        total_duplicados_lotes += int(lote.duplicated().sum())

        # Valores negativos em campos financeiros conhecidos, se presentes.
        for coluna in COLUNAS_FINANCEIRAS:
            if coluna in lote.columns:
                negativos_por_coluna[coluna] = (
                    negativos_por_coluna.get(coluna, 0)
                    + int(pd.to_numeric(lote[coluna], errors="coerce").lt(0).sum())
                )

        print(
            f"{nome_view} | Lote {numero_lote} | "
            f"Registros acumulados: {total_registros:,}"
        )

    resultados = [
        {
            "View": nome_view,
            "Indicador": "Total de registros",
            "Coluna": "",
            "Quantidade": total_registros,
        },
        {
            "View": nome_view,
            "Indicador": "Lotes processados",
            "Coluna": "",
            "Quantidade": numero_lotes,
        },
        {
            "View": nome_view,
            "Indicador": "Duplicados identificados dentro dos lotes",
            "Coluna": "",
            "Quantidade": total_duplicados_lotes,
        },
    ]

    if not encontrou_registros:
        resultados.append({
            "View": nome_view,
            "Indicador": "View sem registros",
            "Coluna": "",
            "Quantidade": 0,
        })

    for coluna, quantidade in sorted(nulos_por_coluna.items()):
        resultados.append({
            "View": nome_view,
            "Indicador": "Valores nulos",
            "Coluna": coluna,
            "Quantidade": quantidade,
        })

    for coluna, quantidade in sorted(negativos_por_coluna.items()):
        resultados.append({
            "View": nome_view,
            "Indicador": "Valores negativos",
            "Coluna": coluna,
            "Quantidade": quantidade,
        })

    return resultados


def executar_auditoria():
    """Executa a auditoria de todas as views configuradas e exporta o CSV."""
    engine = None
    resultados = []
    erros = []

    try:
        print("=== INICIANDO AUDITORIA DO CONTOSO ===")
        engine = criar_engine()

        # Confere quais views da lista realmente existem no banco.
        inspetor = inspect(engine)
        views_existentes = set(inspetor.get_view_names(schema="dbo"))

        for nome_view in VIEWS:
            if nome_view not in views_existentes:
                mensagem = "View não encontrada no banco"
                print(f"[AVISO] dbo.{nome_view}: {mensagem}")
                erros.append({
                    "View": nome_view,
                    "Erro": mensagem,
                })
                continue

            print(f"\nAuditoria da view: dbo.{nome_view}")

            try:
                resultados.extend(auditar_view(engine, nome_view))
            except Exception as erro_view:
                mensagem = str(erro_view)
                print(f"[ERRO] dbo.{nome_view}: {mensagem}")
                erros.append({
                    "View": nome_view,
                    "Erro": mensagem,
                })

        relatorio = pd.DataFrame(
            resultados,
            columns=["View", "Indicador", "Coluna", "Quantidade"],
        )

        if erros:
            erros_df = pd.DataFrame(erros)
            erros_df["Indicador"] = "Erro na auditoria"
            erros_df["Coluna"] = ""
            erros_df["Quantidade"] = ""
            erros_df = erros_df[
                ["View", "Indicador", "Coluna", "Quantidade"]
            ]
            relatorio = pd.concat(
                [relatorio, erros_df],
                ignore_index=True,
            )

        relatorio.to_csv(
            ARQUIVO_RELATORIO,
            index=False,
            encoding="utf-8-sig",
        )

        print("\n=== AUDITORIA FINALIZADA ===")
        print(f"Views configuradas: {len(VIEWS)}")
        print(f"Views encontradas: {len(VIEWS) - len(erros)}")
        print(f"Relatório: {ARQUIVO_RELATORIO}")

        if erros:
            print(f"Atenção: {len(erros)} view(s) apresentaram erro ou não foram encontradas.")

    finally:
        if engine is not None:
            engine.dispose()


if __name__ == "__main__":
    executar_auditoria()
