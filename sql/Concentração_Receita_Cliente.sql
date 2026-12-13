USE ContosoBI_Analytics;
GO

WITH ReceitaClientes AS (
    SELECT
        CustomerKey,
        SUM(SalesAmount) AS ReceitaTotal
    FROM dbo.vw_vendas_online
    GROUP BY CustomerKey
),

ParticipacaoClientes AS (
    SELECT
        CustomerKey,
        ReceitaTotal,

        DENSE_RANK() OVER (
            ORDER BY ReceitaTotal DESC
        ) AS RankingCliente,

        SUM(ReceitaTotal) OVER () AS ReceitaGeral

    FROM ReceitaClientes
),

Concentracao AS (
    SELECT
        CustomerKey,
        ReceitaTotal,
        RankingCliente,
        ReceitaGeral,

        ReceitaTotal * 100.0 /
        NULLIF(ReceitaGeral, 0) AS ParticipacaoPct,

        SUM(ReceitaTotal) OVER (
            ORDER BY ReceitaTotal DESC, CustomerKey
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS ReceitaAcumulada

    FROM ParticipacaoClientes
)

SELECT TOP 100
    CustomerKey,
    RankingCliente,
    ReceitaTotal,

    CAST(
        ParticipacaoPct AS DECIMAL(10,2)
    ) AS ParticipacaoPct,

    ReceitaAcumulada,

    CAST(
        ReceitaAcumulada * 100.0 /
        NULLIF(ReceitaGeral, 0)
        AS DECIMAL(10,2)
    ) AS ParticipacaoAcumuladaPct

FROM Concentracao
ORDER BY RankingCliente, CustomerKey;
