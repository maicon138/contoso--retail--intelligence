USE ContosoBI_Analytics;
GO

CREATE OR ALTER VIEW dbo.vw_dim_subcategorias AS
SELECT
    ProductSubcategoryKey,
    ProductSubcategoryLabel,
    ProductSubcategoryName,
    ProductSubcategoryDescription,
    ProductCategoryKey
FROM ContosoRetailDW.dbo.DimProductSubcategory;
GO

SELECT TOP 10*
FROM dbo.vw_dim_subcategorias


