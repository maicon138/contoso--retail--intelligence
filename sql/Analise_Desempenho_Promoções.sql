
/* =====================================================
   PROJETO: CONTOSO RETAIL INTELLIGENCE
   CONSULTA 12: ANALISE DE PROMOCOES
   OBJETIVO: Avaliar receita, descontos e rentabilidade
   das campanhas promocionais.
   ===================================================== */

USE ContosoBI_Analytics;
GO

WITH DesempenhoPromocoes AS (
    SELECT
        v.PromotionKey,

        COALESCE(
            p.PromotionName,
            'Sem promocao'
        ) AS PromotionName,

        p.PromotionType,
        p.PromotionCategory,
        p.DiscountPercent,

        COUNT(DISTINCT v.SalesOrderNumber) AS TotalPedidos,

        SUM(v.SalesQuantity) AS QuantidadeVendida,

        SUM(v.SalesAmount) AS ReceitaTotal,

        SUM(ISNULL(v.DiscountAmount, 0)) AS TotalDescontos,

        SUM(v.TotalCost) AS CustoTotal,

        SUM(v.SalesAmount - v.TotalCost) AS LucroBruto

    FROM dbo.vw_vendas_online v

    LEFT JOIN dbo.vw_dim_promocoes p
        ON v.PromotionKey = p.PromotionKey

    GROUP BY
        v.PromotionKey,
        p.PromotionName,
        p.PromotionType,
        p.PromotionCategory,
        p.DiscountPercent
)

SELECT
    PromotionKey,
    PromotionName,
    PromotionType,
    PromotionCategory,
    DiscountPercent,

    TotalPedidos,
    QuantidadeVendida,
    ReceitaTotal,
    TotalDescontos,
    CustoTotal,
    LucroBruto,

    CAST(
        LucroBruto * 100.0 /
        NULLIF(ReceitaTotal, 0)
        AS DECIMAL(10,2)
    ) AS MargemBrutaPct,

    DENSE_RANK() OVER (
        ORDER BY ReceitaTotal DESC
    ) AS RankingReceita,

    DENSE_RANK() OVER (
        ORDER BY LucroBruto DESC
    ) AS RankingLucro

FROM DesempenhoPromocoes
ORDER BY RankingReceita;
GO
