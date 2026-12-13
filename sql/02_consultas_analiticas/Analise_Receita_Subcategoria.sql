USE ContosoBI_Analytics;
GO

SELECT
    s.ProductSubcategoryName,
    COUNT(DISTINCT v.ProductKey) AS TotalProdutos,
    SUM(v.SalesQuantity) AS QuantidadeVendida,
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

ORDER BY
    ReceitaTotal DESC;
