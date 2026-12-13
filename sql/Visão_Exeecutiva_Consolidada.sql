
/* =====================================================
   PROJETO: CONTOSO RETAIL INTELLIGENCE
   CONSULTA 15: VISAO EXECUTIVA CONSOLIDADA

   OBJETIVO:
   Consolidar os principais indicadores comerciais
   e financeiros da operacao da Contoso.

   FONTE:
   dbo.vw_vendas_loja
   ===================================================== */

USE ContosoBI_Analytics;
GO

WITH IndicadoresExecutivos AS (
    SELECT

        COUNT(*) AS TotalRegistros,

        COUNT(DISTINCT ProductKey) AS TotalProdutos,

        COUNT(DISTINCT ChannelKey) AS TotalCanais,

        SUM(SalesQuantity) AS QuantidadeVendida,

        SUM(SalesAmount) AS ReceitaTotal,

        SUM(TotalCost) AS CustoTotal,

        SUM(SalesAmount - TotalCost) AS LucroBruto,

        SUM(ISNULL(DiscountAmount, 0)) AS TotalDescontos,

        SUM(ISNULL(ReturnQuantity, 0)) AS QuantidadeDevolvida,

        SUM(ISNULL(ReturnAmount, 0)) AS ValorDevolvido

    FROM dbo.vw_vendas_loja
)

SELECT

    TotalRegistros,

    TotalProdutos,

    TotalCanais,

    QuantidadeVendida,

    ReceitaTotal,

    CustoTotal,

    LucroBruto,

    CAST(
        LucroBruto * 100.0 /
        NULLIF(ReceitaTotal, 0)
        AS DECIMAL(10,2)
    ) AS MargemBrutaPct,

    TotalDescontos,

    QuantidadeDevolvida,

    ValorDevolvido,

    CAST(
        QuantidadeDevolvida * 100.0 /
        NULLIF(QuantidadeVendida, 0)
        AS DECIMAL(10,2)
    ) AS TaxaDevolucaoPct,

    CAST(
        ValorDevolvido * 100.0 /
        NULLIF(ReceitaTotal, 0)
        AS DECIMAL(10,2)
    ) AS ImpactoDevolucaoPct

FROM IndicadoresExecutivos;
GO
