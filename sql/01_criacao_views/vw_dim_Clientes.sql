USE ContosoBI_Analytics;
GO

CREATE OR ALTER VIEW dbo.vw_dim_clientes AS
SELECT
    CustomerKey,
    GeographyKey,
    CustomerLabel,
    FirstName,
    LastName,
    BirthDate,
    MaritalStatus,
    Gender,
    YearlyIncome,
    TotalChildren,
    NumberChildrenAtHome
FROM ContosoRetailDW.dbo.DimCustomer;
GO

SELECT TOP 10 *
FROM dbo.vw_dim_clientes;
