USE ContosoBI_Analytics;
GO


create or alter  view dbo.vw_vendas_online AS

SELECT 
	SalesOrderNumber,
	SalesOrderLineNumber,
	DateKey,
	StoreKey,
	ProductKey,
	PromotionKey,
	CurrencyKey,
	SalesQuantity,
	SalesAmount,
	DiscountAmount,
	ReturnQuantity,
	ReturnAmount,
	TotalCost
FROM ContosoRetailDW.dbo.FactOnlineSales
GO


select TOP 10 *
FROM dbo.vw_vendas_online

