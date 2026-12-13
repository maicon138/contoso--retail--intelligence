
"""
PIPELINE ETL - CONTOSO RETAIL INTELLIGENCE

Etapas:
1. Conexão com SQL Server.
2. Extração de vendas mensais.
3. Transformação dos indicadores.
4. Validação dos dados.
5. Exportação CSV.
6. Registro de logs.

Dependências:
pip install pandas sqlalchemy pyodbc

Variáveis de ambiente no PowerShell:
$env:SQL_SERVER="MAICON2303\\MSSQLSERVER01"
$env:SQL_DATABASE="ContosoBI_Analytics"
$env:SQL_DRIVER="ODBC Driver 17 for SQL Server"

Execução:
python .\pipeline_contoso_profissional.py
"""

import logging
import os
import sys
import time
from pathlib import Path

import pandas as pd
from sqlalchemy import create_engine, text
from sqlalchemy.engine import URL


# ============================================================
# 1. CONFIGURAÇÕES
# ============================================================

BASE_DIR = Path(__file__).resolve().parent

DATA_DIR = BASE_DIR / "dados"
LOG_DIR = BASE_DIR / "logs"

DATA_DIR.mkdir(parents=True, exist_ok=True)
LOG_DIR.mkdir(parents=True, exist_ok=True)

OUTPUT_CSV = DATA_DIR / "vendas_mensais_contoso.csv"
LOG_FILE = LOG_DIR / "pipeline.log"

SQL_SERVER = os.getenv("SQL_SERVER")
SQL_DATABASE = os.getenv("SQL_DATABASE")
SQL_DRIVER = os.getenv(
    "SQL_DRIVER",
    "ODBC Driver 17 for SQL Server"
)

# ============================================================
# 2. CONSULTA SQL
# ============================================================

QUERY_VENDAS = text("""
    SELECT
        YEAR(DateKey) AS Ano,
        MONTH(DateKey) AS Mes,
        SUM(SalesAmount) AS Faturamento,
        SUM(TotalCost) AS Custo,
        SUM(SalesAmount - TotalCost) AS LucroBruto,
        SUM(SalesQuantity) AS QuantidadeVendida,
        SUM(DiscountAmount) AS Descontos,
        SUM(ReturnQuantity) AS QuantidadeDevolvida,
        SUM(ReturnAmount) AS ValorDevolvido,
        COUNT(DISTINCT SalesOrderNumber) AS Pedidos

    FROM dbo.vw_vendas_online

    GROUP BY
        YEAR(DateKey),
        MONTH(DateKey)

    ORDER BY
        Ano,
        Mes;
""")


# ============================================================
# 3. CONFIGURAÇÃO DE LOGS
# ============================================================

def configurar_logging():

    logger = logging.getLogger()

    logger.setLevel(logging.INFO)
    logger.handlers.clear()

    formato = logging.Formatter(
        "%(asctime)s | %(levelname)s | %(message)s",
        datefmt="%Y-%m-%d %H:%M:%S"
    )

    arquivo = logging.FileHandler(
        LOG_FILE,
        encoding="utf-8"
    )

    terminal = logging.StreamHandler(sys.stdout)

    arquivo.setFormatter(formato)
    terminal.setFormatter(formato)

    logger.addHandler(arquivo)
    logger.addHandler(terminal)


# ============================================================
# 4. CONEXÃO COM SQL SERVER
# ============================================================

def criar_engine():

    configuracoes = {
        "SQL_SERVER": SQL_SERVER,
        "SQL_DATABASE": SQL_DATABASE,
        "SQL_DRIVER": SQL_DRIVER
    }

    ausentes = [
        nome
        for nome, valor in configuracoes.items()
        if not valor or not valor.strip()
    ]

    if ausentes:
        raise EnvironmentError(
            "Variáveis de ambiente não configuradas: "
            + ", ".join(ausentes)
        )

    url = URL.create(
        "mssql+pyodbc",
        host=SQL_SERVER,
        database=SQL_DATABASE,
        query={
            "driver": SQL_DRIVER,
            "trusted_connection": "yes"
        }
    )

    engine = create_engine(
        url,
        pool_pre_ping=True,
        connect_args={
            "timeout": 30
        }
    )

    return engine


# ============================================================
# 5. EXTRAÇÃO DE DADOS
# ============================================================

def extrair_vendas_mensais(engine):

    logging.info(
        "Iniciando extração da view dbo.vw_vendas_online."
    )

    logging.info(
        "Executando agregação mensal diretamente no SQL Server."
    )

    inicio = time.perf_counter()

    with engine.connect() as conexao:

        df = pd.read_sql_query(
            QUERY_VENDAS,
            conexao
        )

    tempo = time.perf_counter() - inicio

    logging.info(
        "Extração concluída em %.2f segundos.",
        tempo
    )

    logging.info(
        "Quantidade de meses extraídos: %s",
        len(df)
    )

    return df


# ============================================================
# 6. TRANSFORMAÇÃO DOS DADOS
# ============================================================

def transformar_vendas(df):

    logging.info("Iniciando transformação dos dados.")

    if df.empty:
        raise ValueError(
            "A consulta não retornou registros."
        )

    resultado = df.copy()

    resultado = resultado.sort_values(
        ["Ano", "Mes"]
    ).reset_index(drop=True)

    resultado["DataMes"] = pd.to_datetime(
        resultado["Ano"].astype(int).astype(str)
        + "-"
        + resultado["Mes"].astype(int).astype(str).str.zfill(2)
        + "-01"
    )

    # Margem de lucro percentual

    faturamento = resultado["Faturamento"].where(
        resultado["Faturamento"] != 0
    )

    resultado["MargemLucroPct"] = (
        resultado["LucroBruto"] / faturamento
    ) * 100

    # Crescimento mensal - MoM

    serie = resultado.set_index(
        "DataMes"
    )["Faturamento"]

    mes_anterior = serie.copy()

    mes_anterior.index = (
        mes_anterior.index + pd.DateOffset(months=1)
    )

    resultado = resultado.merge(
        mes_anterior.rename("FaturamentoMesAnterior"),
        left_on="DataMes",
        right_index=True,
        how="left",
        validate="one_to_one"
    )

    base_mom = resultado[
        "FaturamentoMesAnterior"
    ].where(
        resultado["FaturamentoMesAnterior"] != 0
    )

    resultado["CrescimentoMoM"] = (
        resultado["Faturamento"] / base_mom - 1
    ) * 100

    # Crescimento anual - YoY

    serie = resultado.set_index(
        "DataMes"
    )["Faturamento"]

    ano_anterior = serie.copy()

    ano_anterior.index = (
        ano_anterior.index + pd.DateOffset(years=1)
    )

    resultado = resultado.merge(
        ano_anterior.rename(
            "FaturamentoMesmoMesAnoAnterior"
        ),
        left_on="DataMes",
        right_index=True,
        how="left",
        validate="one_to_one"
    )

    base_yoy = resultado[
        "FaturamentoMesmoMesAnoAnterior"
    ].where(
        resultado["FaturamentoMesmoMesAnoAnterior"] != 0
    )

    resultado["CrescimentoYoY"] = (
        resultado["Faturamento"] / base_yoy - 1
    ) * 100

    # Identificação do período

    resultado["MesAno"] = (
        resultado["Ano"].astype(int).astype(str)
        + "-"
        + resultado["Mes"].astype(int).astype(str).str.zfill(2)
    )

    resultado.drop(
        columns=[
            "DataMes",
            "FaturamentoMesAnterior",
            "FaturamentoMesmoMesAnoAnterior"
        ],
        inplace=True
    )

    # Padronização numérica

    colunas_numericas = resultado.select_dtypes(
        include="number"
    ).columns

    resultado[colunas_numericas] = (
        resultado[colunas_numericas].round(2)
    )

    logging.info(
        "Transformação concluída com sucesso."
    )

    return resultado


# ============================================================
# 7. VALIDAÇÃO DOS DADOS
# ============================================================

def validar_dados(df):

    logging.info("Iniciando validação dos dados.")

    if df.empty:
        raise ValueError(
            "DataFrame vazio."
        )

    if df.duplicated(
        subset=["Ano", "Mes"]
    ).any():

        raise ValueError(
            "Existem meses duplicados."
        )

    if df[["Ano", "Mes"]].isna().any().any():

        raise ValueError(
            "Existem valores nulos em Ano ou Mes."
        )

    if (
        df["Mes"].lt(1) |
        df["Mes"].gt(12)
    ).any():

        raise ValueError(
            "Existem meses inválidos."
        )

    total_nulos = int(
        df.isna().sum().sum()
    )

    if total_nulos > 0:

        logging.warning(
            "Foram encontrados %s valores nulos.",
            total_nulos
        )

    else:

        logging.info(
            "Nenhum valor nulo encontrado."
        )

    logging.info(
        "Validação concluída. Registros: %s.",
        len(df)
    )


# ============================================================
# 8. EXPORTAÇÃO CSV
# ============================================================

def exportar_dados(df):

    logging.info(
        "Iniciando exportação do arquivo CSV."
    )

    df.to_csv(
        OUTPUT_CSV,
        index=False,
        encoding="utf-8-sig",
        decimal="."
    )

    logging.info(
        "Arquivo exportado: %s",
        OUTPUT_CSV
    )


# ============================================================
# 9. EXECUÇÃO DO PIPELINE
# ============================================================

def executar_pipeline():

    configurar_logging()

    engine = None

    inicio_total = time.perf_counter()

    logging.info("=" * 60)
    logging.info(
        "INÍCIO DO PIPELINE CONTOSO RETAIL INTELLIGENCE"
    )

    logging.info(
        "Servidor: %s | Banco: %s",
        SQL_SERVER,
        SQL_DATABASE
    )

    try:

        # Conexão

        logging.info(
            "Estabelecendo conexão com SQL Server."
        )

        engine = criar_engine()

        with engine.connect() as conexao:

            conexao.execute(
                text("SELECT 1")
            )

        logging.info(
            "Conexão estabelecida com sucesso."
        )

        # Extração

        dados = extrair_vendas_mensais(
            engine
        )

        # Transformação

        dados = transformar_vendas(
            dados
        )

        # Validação

        validar_dados(
            dados
        )

        # Exportação

        exportar_dados(
            dados
        )

        tempo_total = (
            time.perf_counter() - inicio_total
        )

        logging.info(
            "PIPELINE EXECUTADO COM SUCESSO."
        )

        logging.info(
            "Tempo total: %.2f segundos.",
            tempo_total
        )

        print("\n" + "=" * 55)
        print("CONTOSO RETAIL INTELLIGENCE")
        print("=" * 55)
        print("STATUS: SUCESSO")
        print(f"Meses processados: {len(dados)}")
        print(
            f"Período: {dados['MesAno'].iloc[0]} "
            f"até {dados['MesAno'].iloc[-1]}"
        )
        print(f"Arquivo CSV: {OUTPUT_CSV}")
        print(f"Log: {LOG_FILE}")
        print(f"Tempo total: {tempo_total:.2f} segundos")
        print("=" * 55)

    except Exception:

        logging.exception(
            "ERRO DURANTE A EXECUÇÃO DO PIPELINE."
        )

        print(
            "\nFalha na execução. Consulte o arquivo de log:"
        )

        print(LOG_FILE)

        raise

    finally:

        if engine is not None:
            engine.dispose()

        logging.info(
            "Conexão com SQL Server encerrada."
        )


# ============================================================
# 10. PONTO DE ENTRADA
# ============================================================

if __name__ == "__main__":

    executar_pipeline()

