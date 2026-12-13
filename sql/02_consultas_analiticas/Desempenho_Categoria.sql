USE ContosoBI_Analytics;
GO

WITH DesempenhoCategorias AS (
    SELECT
        c.ProductCategoryKey,
        c.ProductCategoryName,

        COUNT(DISTINCT p.ProductKey) AS TotalProdutos,

        SUM(v.SalesQuantity) AS QuantidadeVendida,

        SUM(v.SalesAmount) AS ReceitaTotal,

        SUM(v.TotalCost) AS CustoTotal,

        SUM(v.SalesAmount - v.TotalCost) AS LucroBruto

    FROM dbo.vw_vendas_online v

    INNER JOIN dbo.vw_dim_produtos p
        ON v.ProductKey = p.ProductKey

    INNER JOIN dbo.vw_dim_subcategorias s
        ON p.ProductSubcategoryKey = s.ProductSubcategoryKey

    INNER JOIN dbo.vw_dim_categorias c
        ON s.ProductCategoryKey = c.ProductCategoryKey

    GROUP BY
        c.ProductCategoryKey,
        c.ProductCategoryName
)

SELECT
    ProductCategoryKey,
    ProductCategoryName,
    TotalProdutos,
    QuantidadeVendida,
    ReceitaTotal,
    CustoTotal,
    LucroBruto,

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
    ) AS RankingReceita

FROM DesempenhoCategorias
ORDER BY RankingReceita;
