USE ContosoBI_Analytics;
GO

WITH VendasMensais AS (
    SELECT
        YEAR(DateKey) AS Ano,
        MONTH(DateKey) AS Mes,
        SUM(SalesAmount) AS ReceitaMensal
    FROM dbo.vw_vendas_online
    GROUP BY
        YEAR(DateKey),
        MONTH(DateKey)
),

Comparativo AS (
    SELECT
        Ano,
        Mes,
        ReceitaMensal,

        LAG(ReceitaMensal) OVER (
            ORDER BY Ano, Mes
        ) AS ReceitaMesAnterior

    FROM VendasMensais
)

SELECT
    Ano,
    Mes,
    ReceitaMensal,
    ReceitaMesAnterior,

    CAST(
        (ReceitaMensal - ReceitaMesAnterior) * 100.0
        / NULLIF(ReceitaMesAnterior, 0)
        AS DECIMAL(10,2)
    ) AS CrescimentoMoM

FROM Comparativo
ORDER BY Ano, Mes;
