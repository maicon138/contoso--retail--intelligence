USE ContosoBI_Analytics;
GO

WITH VendasGeograficas AS (
    SELECT
        g.ContinentName,
        g.RegionCountryName,

        SUM(v.SalesAmount) AS ReceitaTotal,
        SUM(v.TotalCost) AS CustoTotal,
        SUM(v.SalesAmount - v.TotalCost) AS LucroBruto,

        COUNT(DISTINCT v.CustomerKey) AS TotalClientes

    FROM dbo.vw_vendas_online v

    INNER JOIN dbo.vw_dim_clientes c
        ON v.CustomerKey = c.CustomerKey

    INNER JOIN dbo.vw_dim_geografia g
        ON c.GeographyKey = g.GeographyKey

    GROUP BY
        g.ContinentName,
        g.RegionCountryName
)

SELECT
    ContinentName,
    RegionCountryName,
    ReceitaTotal,
    CustoTotal,
    LucroBruto,
    TotalClientes,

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

FROM VendasGeograficas
ORDER BY ReceitaTotal DESC;
