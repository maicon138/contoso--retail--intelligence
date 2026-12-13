

USE ContosoBI_Analytics;
GO

CREATE OR ALTER VIEW dbo.vw_dim_calendario AS
SELECT
    Datekey,
    FullDateLabel,
    DateDescription,
    CalendarYear,
    CalendarYearLabel,
    CalendarHalfYear,
    CalendarHalfYearLabel,
    CalendarQuarter,
    CalendarQuarterLabel,
    CalendarMonth,
    CalendarMonthLabel,
    CalendarWeek,
    CalendarWeekLabel,
    CalendarDayOfWeek,
    CalendarDayOfWeekLabel,
    FiscalYear
FROM ContosoRetailDW.dbo.DimDate;


SELECT TOP 10 *
FROM dbo.vw_dim_calendario
ORDER BY Datekey;
