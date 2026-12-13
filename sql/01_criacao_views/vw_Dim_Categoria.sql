USE ContosoBI_Analytics;
GO

CREATE OR ALTER VIEW dbo.vw_dim_categorias AS
SELECT
    ProductCategoryKey,
    ProductCategoryLabel,
    ProductCategoryName,
    ProductCategoryDescription
FROM ContosoRetailDW.dbo.DimProductCategory;
GO

SELECT TOP 10 *
FROM dbo.vw_dim_categorias
