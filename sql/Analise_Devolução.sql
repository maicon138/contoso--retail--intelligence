
/* =====================================================
   PROJETO: CONTOSO RETAIL INTELLIGENCE
   CONSULTA 13: ANALISE DE DEVOLUCOES
   OBJETIVO: Identificar volume e impacto financeiro
   das devolucoes por produto.
   ===================================================== */

USE ContosoBI_Analytics;
GO

WITH DevolucoesProdutos AS (
    SELECT
        ProductKey,

        SUM(SalesQuantity) AS QuantidadeVendida,

        SUM(ReturnQuantity) AS QuantidadeDevolvida,

        SUM(SalesAmount) AS ReceitaTotal,

        SUM(ReturnAmount) AS ValorDevolvido,

        COUNT(*) AS TotalRegistros

    FROM dbo.vw_vendas_online

    GROUP BY ProductKey
)

SELECT
    ProductKey,
    TotalRegistros,
    QuantidadeVendida,
    QuantidadeDevolvida,
    ReceitaTotal,
    ValorDevolvido,

    CAST(
        QuantidadeDevolvida * 100.0 /
        NULLIF(QuantidadeVendida, 0)
        AS DECIMAL(10,2)
    ) AS TaxaDevolucaoPct,

    CAST(
        ValorDevolvido * 100.0 /
        NULLIF(ReceitaTotal, 0)
        AS DECIMAL(10,2)
    ) AS ImpactoFinanceiroPct,

    DENSE_RANK() OVER (
        ORDER BY QuantidadeDevolvida DESC
    ) AS RankingDevolucoes,

    DENSE_RANK() OVER (
        ORDER BY ValorDevolvido DESC
    ) AS RankingImpactoFinanceiro

FROM DevolucoesProdutos

ORDER BY QuantidadeDevolvida DESC;
GO
