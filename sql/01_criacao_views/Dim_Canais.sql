USE ContosoBI_Analytics;
GO

CREATE OR ALTER VIEW dbo.vw_dim_canais AS
SELECT
    ChannelKey,
    ChannelLabel,
    ChannelName,
    ChannelDescription
FROM ContosoRetailDW.dbo.DimChannel;
GO

SELECT *
FROM dbo.vw_dim_canais;
