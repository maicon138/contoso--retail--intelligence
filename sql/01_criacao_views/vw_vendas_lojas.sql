USE ContosoBI_Analytics;
GO

CREATE OR ALTER VIEW dbo.vw_vendas_loja AS
SELECT
    SalesKey,
    DateKey,
    ChannelKey,
    StoreKey,
    ProductKey,
    PromotionKey,
    CurrencyKey,
    UnitCost,
    UnitPrice,
    SalesQuantity,
    ReturnQuantity,
    ReturnAmount,
    DiscountQuantity,
    DiscountAmount,
    TotalCost,
    SalesAmount
FROM ContosoRetailDW.dbo.FactSales;
GO

SELECT TOP 10 *
FROM dbo.vw_vendas_loja;
