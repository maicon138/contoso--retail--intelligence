


USE ContosoBI_Analytics;
GO


/* =====================================================
   ETAPA 1 - DIAGNOSTICO INICIAL DO ESTOQUE
   Visualizacao dos registros e indicadores historicos
   ===================================================== */

SELECT TOP 10 *
FROM dbo.vw_estoque;
GO


SELECT
    ProductKey,
    COUNT(*) AS TotalRegistros,

    SUM(OnHandQuantity) AS EstoqueDisponivel,

    SUM(OnOrderQuantity) AS QuantidadeEncomendada,

    SUM(SafetyStockQuantity) AS EstoqueSeguranca,

    SUM(OnHandQuantity * UnitCost) AS ValorEstoque,

    SUM(
        CASE
            WHEN OnHandQuantity < SafetyStockQuantity
            THEN 1 ELSE 0
        END
    ) AS RegistrosAbaixoSeguranca,

    SUM(
        CASE
            WHEN OnHandQuantity = SafetyStockQuantity
            THEN 1 ELSE 0
        END
    ) AS RegistrosNoNivelSeguranca,

    SUM(
        CASE
            WHEN OnHandQuantity > SafetyStockQuantity
            THEN 1 ELSE 0
        END
    ) AS RegistrosAcimaSeguranca

FROM dbo.vw_estoque
GROUP BY ProductKey
ORDER BY ValorEstoque DESC;
GO


/* =====================================================
   ETAPA 2 - AUDITORIA TEMPORAL DO ESTOQUE
   Identificacao do periodo e volume de registros
   ===================================================== */

SELECT
    MIN(DateKey) AS PrimeiraData,
    MAX(DateKey) AS UltimaData,
    COUNT(DISTINCT DateKey) AS TotalDatas,
    COUNT(*) AS TotalRegistros
FROM dbo.vw_estoque;
GO


/* =====================================================
   ETAPA 3 - ANALISE DO ESTOQUE NA ULTIMA DATA
   Considera somente a ultima fotografia disponivel
   ===================================================== */

WITH UltimaData AS (
    SELECT
        MAX(DateKey) AS DataReferencia
    FROM dbo.vw_estoque
),

EstoqueAtual AS (
    SELECT
        e.ProductKey,

        COUNT(*) AS TotalRegistros,

        SUM(e.OnHandQuantity) AS EstoqueDisponivel,

        SUM(e.OnOrderQuantity) AS QuantidadeEncomendada,

        SUM(e.SafetyStockQuantity) AS EstoqueSeguranca,

        SUM(
            e.OnHandQuantity * e.UnitCost
        ) AS ValorEstoque,

        SUM(
            CASE
                WHEN e.OnHandQuantity < e.SafetyStockQuantity
                THEN 1 ELSE 0
            END
        ) AS RegistrosAbaixoSeguranca

    FROM dbo.vw_estoque e

    INNER JOIN UltimaData u
        ON e.DateKey = u.DataReferencia

    GROUP BY
        e.ProductKey
)

SELECT
    ProductKey,
    TotalRegistros,
    EstoqueDisponivel,
    QuantidadeEncomendada,
    EstoqueSeguranca,
    ValorEstoque,
    RegistrosAbaixoSeguranca,

    DENSE_RANK() OVER (
        ORDER BY ValorEstoque DESC
    ) AS RankingValorEstoque

FROM EstoqueAtual
ORDER BY ValorEstoque DESC;
GO
