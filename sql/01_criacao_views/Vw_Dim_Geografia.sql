USE ContosoBI_Analytics;
GO

CREATE OR ALTER VIEW dbo.vw_dim_geografia AS
SELECT
    GeographyKey,
    GeographyType,
    ContinentName,
    CityName,
    StateProvinceName,
    RegionCountryName
FROM ContosoRetailDW.dbo.DimGeography;
GO
SELECT TOP 10 *
FROM dbo.vw_dim_geografia;
