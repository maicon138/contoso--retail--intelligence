USE ContosoBI_Analytics;
GO

WITH ReceitaClientes AS (
    SELECT
        c.CustomerKey,
        c.CustomerLabel,
        SUM(v.SalesAmount) AS ReceitaTotal,
        SUM(v.SalesQuantity) AS QuantidadeComprada,
        COUNT(DISTINCT v.SalesOrderNumber) AS TotalPedidos
    FROM dbo.vw_vendas_online v

    INNER JOIN dbo.vw_dim_clientes c
        ON v.CustomerKey = c.CustomerKey

    GROUP BY
        c.CustomerKey,
        c.CustomerLabel
),

RankingClientes AS (
    SELECT
        CustomerKey,
        CustomerLabel,
        ReceitaTotal,
        QuantidadeComprada,
        TotalPedidos,

        DENSE_RANK() OVER (
            ORDER BY ReceitaTotal DESC
        ) AS RankingCliente,

        SUM(ReceitaTotal) OVER () AS ReceitaGeral

    FROM ReceitaClientes
)

SELECT TOP 100
    CustomerKey,
    CustomerLabel,
    ReceitaTotal,
    QuantidadeComprada,
    TotalPedidos,
    RankingCliente,

    CAST(
        ReceitaTotal * 100.0 /
        NULLIF(ReceitaGeral, 0)
        AS DECIMAL(10,2)
    ) AS ParticipacaoReceitaPct

FROM RankingClientes
ORDER BY RankingCliente;
