USE ContosoBI_Analytics;
GO

CREATE OR ALTER VIEW dbo.vw_dim_lojas AS
SELECT
    StoreKey,
    GeographyKey,
    StoreManager,
    StoreType,
    StoreName,
    StoreDescription,
    Status,
    OpenDate,
    CloseDate,
    ZipCode,
    ZipCodeExtension,
    AddressLine1,
    AddressLine2
FROM ContosoRetailDW.dbo.DimStore;
GO

SELECT TOP 10 *
FROM dbo.vw_dim_lojas;
