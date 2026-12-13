
/* =====================================================
   PROJETO: CONTOSO RETAIL INTELLIGENCE
   CONSULTA 14: DESEMPENHO DOS CANAIS DE VENDA
   OBJETIVO: Comparar resultados financeiros e
   operacionais dos canais comerciais.
   ===================================================== */

USE ContosoBI_Analytics;
GO

WITH DesempenhoCanais AS (
    SELECT
        c.ChannelKey,
        c.ChannelName,

        COUNT(*) AS TotalRegistros,

        SUM(v.SalesQuantity) AS QuantidadeVendida,

        SUM(v.SalesAmount) AS ReceitaTotal,

        SUM(v.TotalCost) AS CustoTotal,

        SUM(v.SalesAmount - v.TotalCost) AS LucroBruto,

        SUM(ISNULL(v.DiscountAmount, 0)) AS TotalDescontos,

        SUM(ISNULL(v.ReturnAmount, 0)) AS TotalDevolucoes

    FROM dbo.vw_vendas_loja v

    INNER JOIN dbo.vw_dim_canais c
        ON v.ChannelKey = c.ChannelKey

    GROUP BY
        c.ChannelKey,
        c.ChannelName
)

SELECT
    ChannelKey,
    ChannelName,
    TotalRegistros,
    QuantidadeVendida,
    ReceitaTotal,
    CustoTotal,
    LucroBruto,
    TotalDescontos,
    TotalDevolucoes,

    CAST(
        LucroBruto * 100.0 /
        NULLIF(ReceitaTotal, 0)
        AS DECIMAL(10,2)
    ) AS MargemBrutaPct,

    CAST(
        ReceitaTotal * 100.0 /
        NULLIF(SUM(ReceitaTotal) OVER (), 0)
        AS DECIMAL(10,2)
    ) AS ParticipacaoReceitaPct,

    DENSE_RANK() OVER (
        ORDER BY ReceitaTotal DESC
    ) AS RankingReceita,

    DENSE_RANK() OVER (
        ORDER BY LucroBruto DESC
    ) AS RankingLucro

FROM DesempenhoCanais
ORDER BY RankingReceita;
GO
