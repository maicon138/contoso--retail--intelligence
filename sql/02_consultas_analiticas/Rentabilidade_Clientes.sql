USE ContosoBI_Analytics;
GO

WITH RentabilidadeClientes AS (
    SELECT
        CustomerKey,

        SUM(SalesAmount) AS ReceitaTotal,

        SUM(TotalCost) AS CustoTotal,

        SUM(SalesAmount - TotalCost) AS LucroBruto,

        COUNT(DISTINCT SalesOrderNumber) AS TotalPedidos

    FROM dbo.vw_vendas_online

    GROUP BY CustomerKey
),

RankingRentabilidade AS (
    SELECT
        *,

        DENSE_RANK() OVER (
            ORDER BY LucroBruto DESC
        ) AS RankingLucro,

        DENSE_RANK() OVER (
            ORDER BY
                (LucroBruto * 100.0) /
                NULLIF(ReceitaTotal, 0) DESC
        ) AS RankingMargem

    FROM RentabilidadeClientes
)

SELECT TOP 100
    r.CustomerKey,
    c.CustomerLabel,

    r.ReceitaTotal,
    r.CustoTotal,
    r.LucroBruto,

    CAST(
        r.LucroBruto * 100.0 /
        NULLIF(r.ReceitaTotal, 0)
        AS DECIMAL(10,2)
    ) AS MargemBrutaPct,

    r.TotalPedidos,
    r.RankingLucro,
    r.RankingMargem

FROM RankingRentabilidade r

INNER JOIN dbo.vw_dim_clientes c
    ON r.CustomerKey = c.CustomerKey

ORDER BY r.RankingLucro;
