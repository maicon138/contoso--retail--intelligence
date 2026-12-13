USE ContosoBI_Analytics;
GO

CREATE OR ALTER VIEW dbo.vw_estoque AS
SELECT
    InventoryKey,
    DateKey,
    StoreKey,
    ProductKey,
    CurrencyKey,
    OnHandQuantity,
    OnOrderQuantity,
    SafetyStockQuantity,
    UnitCost,
    DaysInStock,
    MinDayInStock,
    MaxDayInStock,
    Aging
FROM ContosoRetailDW.dbo.FactInventory;
GO


SELECT TOP 10 *
FROM dbo.vw_estoque;
