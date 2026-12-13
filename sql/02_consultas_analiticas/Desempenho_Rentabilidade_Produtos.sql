USE ContosoBI_Analytics;
GO

WITH DesempenhoProdutos AS (
    SELECT
        p.ProductKey,
        p.ProductName,
        p.BrandName,
        p.Manufacturer,

        SUM(v.SalesQuantity) AS QuantidadeVendida,
        SUM(v.SalesAmount) AS ReceitaTotal,
        SUM(v.TotalCost) AS CustoTotal,

        SUM(v.SalesAmount - v.TotalCost) AS LucroBruto

    FROM dbo.vw_vendas_online v

    INNER JOIN dbo.vw_dim_produtos p
        ON v.ProductKey = p.ProductKey

    GROUP BY
        p.ProductKey,
        p.ProductName,
        p.BrandName,
        p.Manufacturer
)

SELECT
    ProductKey,
    ProductName,
    BrandName,
    Manufacturer,
    QuantidadeVendida,
    ReceitaTotal,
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

FROM DesempenhoProdutos
ORDER BY RankingReceita;
