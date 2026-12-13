USE ContosoBI_Analytics;
GO

CREATE OR ALTER VIEW dbo.vw_dim_produtos AS
SELECT
    ProductKey,
    ProductLabel,
    ProductName,
    ProductDescription,
    ProductSubcategoryKey,
    Manufacturer,
    BrandName,
    ClassName,
    ColorName,
    Size
FROM ContosoRetailDW.dbo.DimProduct;
GO


SELECT TOP 10 *
FROM dbo.vw_dim_produtos;
