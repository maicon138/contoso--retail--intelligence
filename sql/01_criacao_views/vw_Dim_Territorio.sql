USE ContosoBI_Analytics;
GO

CREATE OR ALTER VIEW dbo.vw_dim_territorios AS
SELECT
    SalesTerritoryKey,
    GeographyKey,
    SalesTerritoryLabel,
    SalesTerritoryName,
    SalesTerritoryRegion,
    SalesTerritoryCountry,
    SalesTerritoryGroup,
    SalesTerritoryLevel,
    SalesTerritoryManager,
    StartDate,
    EndDate,
    Status
FROM ContosoRetailDW.dbo.DimSalesTerritory;
GO

SELECT TOP 10 *
FROM dbo.vw_dim_territorios;
