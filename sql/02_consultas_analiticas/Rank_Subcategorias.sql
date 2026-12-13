USE ContosoBI_Analytics;
GO

WITH VendasSubcategoria AS (
    SELECT
        s.ProductSubcategoryName,
        SUM(v.SalesAmount) AS ReceitaTotal,
        SUM(v.TotalCost) AS CustoTotal,
        SUM(v.SalesAmount - v.TotalCost) AS LucroBruto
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
    CustoTotal,
    LucroBruto,
    RANK() OVER (
        ORDER BY ReceitaTotal DESC
    ) AS RankingReceita
FROM VendasSubcategoria
ORDER BY RankingReceita;
