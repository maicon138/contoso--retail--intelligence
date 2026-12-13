USE ContosoBI_Analytics;
GO

WITH VendasSubcategoria AS (
    SELECT
        s.ProductSubcategoryName,
        SUM(v.SalesAmount) AS ReceitaTotal
    FROM dbo.vw_vendas_online v
    INNER JOIN dbo.vw_dim_produtos p
        ON v.ProductKey = p.ProductKey
    INNER JOIN dbo.vw_dim_subcategorias s
        ON p.ProductSubcategoryKey = s.ProductSubcategoryKey
    GROUP BY
        s.ProductSubcategoryName
)
SELECT
    ProductSubcategoryName,
    ReceitaTotal,

    SUM(ReceitaTotal) OVER () AS ReceitaGeral,

    CAST(
        ReceitaTotal * 100.0 /
        NULLIF(SUM(ReceitaTotal) OVER (), 0)
        AS DECIMAL(10,2)
    ) AS ParticipacaoReceitaPct

FROM VendasSubcategoria
ORDER BY ReceitaTotal DESC;
