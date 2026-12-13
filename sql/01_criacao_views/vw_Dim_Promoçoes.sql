USE ContosoBI_Analytics;
GO

CREATE OR ALTER VIEW dbo.vw_dim_promocoes AS
SELECT
    PromotionKey,
    PromotionLabel,
    PromotionName,
    PromotionDescription,
    DiscountPercent,
    PromotionType,
    PromotionCategory,
    StartDate,
    EndDate,
    MinQuantity,
    MaxQuantity
FROM ContosoRetailDW.dbo.DimPromotion;
GO

SELECT TOP 10 *
FROM dbo.vw_dim_promocoes;
