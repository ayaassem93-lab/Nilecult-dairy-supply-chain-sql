------------------------------------------------------------------------------------------------------------
/* 6.1 Easy - 7 Questions */
------------------------------------------------------------------------------------------------------------
/*1. Supplier Shortlist 
Return Active Dairy Farm suppliers from Beheira, Sharqia, or Dakahlia with QualityRating >= 4.30. Display 
SupplierCode, SupplierName, Governorate, LeadTimeDays, QualityRating. Show the highest rating first. */
------------------------------------------------------------------------------------------------------------
	SELECT
		SupplierCode,
		SupplierName,
		Governorate,
		LeadTimeDays,
		QualityRating
	FROM
		Suppliers
	where 
		status='Active'
		and SupplierType='Dairy Farm'
		and Governorate in ('Beheira','Sharqia','Dakahlia')
		and QualityRating>=4.30
	order by 
		QualityRating desc

---------------------------------------------------------------------------------------------------------------------
/*2. Sensitive Materials 
Return Active materials stored as Chilled or Frozen with ShelfLifeDays <= 180. Display MaterialCode, MaterialName, 
MaterialCategory, StorageType, ShelfLifeDays, StandardCost. Sort by the shortest shelf life first. */
---------------------------------------------------------------------------------------------------------------------
	select
		MaterialCode, 
		MaterialName, 
		MaterialCategory, 
		StorageType, 
		ShelfLifeDays, 
		StandardCost
	from 
		Materials
	where
		Status='Active'
		and 
		StorageType in('Chilled','Frozen')
		and ShelfLifeDays <= 180
	order by 
		ShelfLifeDays
--------------------------------------------------------------------------------------------------------------------
/*3. Pack Portfolio 
Return Active products with PackSizeG equal to 170 or 400. Display ProductCode, ProductName, ProductFamily, 
Flavor, PackSizeG, UnitsPerCase, ShelfLifeDays. Sort by PackSizeG then ProductName. */
--------------------------------------------------------------------------------------------------------------------
	select
		ProductCode, 
		ProductName, 
		ProductFamily, 
		Flavor, 
		PackSizeG, 
		UnitsPerCase, 
		ShelfLifeDays
	from
		Products
	where 
		Status = 'Active'
		and
		PackSizeG in (170 ,400)
	order by 
		PackSizeG,
		ProductName
-----------------------------------------------------------------------------------------------------------------------
/*4. Q2 Purchase Orders  
Return purchase orders placed from 2026-04-01 up to but not including 2026-07-01 where POStatus is Closed or 
Partial. Join Suppliers and display PONumber, PODate, ExpectedDate, SupplierName, SupplierType, POStatus, 
Currency, FreightCost. Show the newest orders first. */
-----------------------------------------------------------------------------------------------------------------------
	select
		PONumber, 
		PODate, 
		ExpectedDate, 
		SupplierName, 
		SupplierType, 
		POStatus, 
		Currency, 
		FreightCost
		from 
			PurchaseOrders po
			join Suppliers s
			on po.SupplierID=s.SupplierID
	where
		PODate>='2026-04-01' and PODate<'2026-07-01'
		and 
		POStatus in ('Closed','Partial')
	order by 
		PODate desc

------------------------------------------------------------------------------------------------------------------------
/*5. Largest Purchase Lines 
Calculate LineValue = OrderedQty * UnitCost. Return the 20 purchase order lines with the highest LineValue together 
with PONumber, MaterialName, OrderedQty, UnitCost, LineValue. */
------------------------------------------------------------------------------------------------------------------------
	select top 20
		PONumber,
		MaterialName,
		OrderedQty,
		UnitCost,
		OrderedQty * UnitCost as LineValue
	from 
		PurchaseOrderLines pol
		join
		Materials m
		on 
		m.MaterialID=pol.MaterialID
		join
		PurchaseOrders po
		on
		po.POID=pol.POID
	order by
		LineValue desc

------------------------------------------------------------------------------------------------------------------------
/*6. August Batch Yield 
For Released batches produced in August 2026, calculate YieldPct = ActualQtyKg * 100.0 / PlannedQtyKg and 
RejectRatePct = RejectQtyKg * 100.0 / ActualQtyKg. Display BatchCode, ProductName, LineCode, PlannedQtyKg, 
ActualQtyKg, RejectQtyKg, YieldPct, RejectRatePct. Show the highest YieldPct first. */
------------------------------------------------------------------------------------------------------------------------

	select
		BatchCode,
		ProductName,
		LineCode,
		PlannedQtyKg, 
		ActualQtyKg,
		RejectQtyKg,
		ActualQtyKg * 100.0 / PlannedQtyKg as YieldPct,
		RejectQtyKg * 100.0 / ActualQtyKg as RejectRatePct
	from
			ProductionBatches pb
			join
			ProductionLines pl
			on pb.LineID=pl.LineID
			join
			Products p
			on
			p.ProductID=pb.ProductID
	where 
		BatchStatus='Released'
		and
		ProductionDate>='2026-08-01' and ProductionDate<'2026-09-01'
	order by 
		YieldPct desc

------------------------------------------------------------------------------------------------------------------------
/*7. Cold Dispatch Review 
Return Delivered dispatches sent to Cairo, Giza, or Alexandria during July and August 2026. Join through 
ProductionBatches to Products. Display DispatchNumber, DispatchDateTime, ProductName, DestinationGovernorate, 
QuantityCases, TruckCode, DispatchTemperatureC. */
-------------------------------------------------------------------------------------------------------------------------
	select
		DispatchNumber, 
		DispatchDateTime, 
		ProductName, 
		DestinationGovernorate, 
		QuantityCases, 
		TruckCode, 
		DispatchTemperatureC
	from
			Dispatches d
		join
			ProductionBatches pb
		on 
			d.BatchID=pb.BatchID
		join
			Products p
		on
			p.ProductID=pb.ProductID
	where 
		DeliveryStatus ='Delivered'
		and
		DestinationGovernorate in ('Cairo','Giza','Alexandria')
		and 
		DispatchDateTime>='2026-07-01' and DispatchDateTime<'2026-09-01'


------------------------------------------------------------------------------------------------------------------
/*6.2 Medium - 8 Questions */
------------------------------------------------------------------------------------------------------------------
/*8. Supplier Procurement Summary 
For purchase orders dated in 2026, calculate for each supplier: NumberOfPOs, TotalProcurementValue from purchase 
lines, and AverageFreightCost per purchase order. Return suppliers with at least 10 purchase orders and sort by 
TotalProcurementValue descending. */
------------------------------------------------------------------------------------------------------------------
	select 
		SupplierName,
		count(po.POID) as NumberOfPOs,
		sum(x.TotalPO) as TotalProcurementValue,
		avg(FreightCost) as AverageFreightCost
	from 
		Suppliers s
		 join
		PurchaseOrders po
		on
		s.SupplierID=po.SupplierID
		join
			(
			select 
			POID,
			sum(OrderedQty*UnitCost) as TotalPO
			from PurchaseOrderLines
			group by 
			POID
			) x
		on 
		x.POID=po.POID
	where 
		PODate>='2026-01-01' and PODate<'2027-01-01'
	group by 
		SupplierName
	having 
		count(po.POID)>=10
	order by 
		TotalProcurementValue desc
------------------------------------------------------------------------------------------------------------------
/*9. Material Fill Rate 
For each material, calculate TotalOrderedQty, TotalReceivedQty, and FillRatePct = TotalReceivedQty * 100.0 / 
TotalOrderedQty using all non-cancelled purchase lines. Return only materials with at least 20 purchase lines and 
FillRatePct < 95. */
-------------------------------------------------------------------------------------------------------------------
select
	pol.MaterialID,
	m.MaterialName,
	sum(OrderedQty) as TotalOrderedQty,
	sum(ReceivedQty) as TotalReceivedQty,
	sum(ReceivedQty) * 100.0 / sum(OrderedQty) as FillRatePct
from 
	PurchaseOrderLines pol
	join
	Materials m
	on 
	m.MaterialID=pol.MaterialID
where
	LineStatus != 'Cancelled'
group by 
	MaterialName,
	pol.MaterialID
having 
	count(POID)>=20 and
	sum(pol.ReceivedQty) * 100.0 / sum(pol.OrderedQty)<95

-------------------------------------------------------------------------------------------------------------------
/*10. Product Family Production 
For Q2 2026, summarize production by ProductFamily. Calculate TotalBatches, TotalPlannedKg, TotalActualKg, 
TotalRejectKg, and YieldPct = TotalActualKg * 100.0 / TotalPlannedKg. Sort by TotalActualKg descending. */
--------------------------------------------------------------------------------------------------------------------
select
	ProductFamily,
	count(*) as TotalBatches,
	sum(PlannedQtyKg) as TotalPlannedKg,
	sum(ActualQtyKg) as TotalActualKg,
	sum(RejectQtyKg) as TotalRejectKg,
	sum(ActualQtyKg)*100/sum(PlannedQtyKg) as YieldPct
from
	Products p
	join
	ProductionBatches pb
	on p.ProductID=pb.ProductID
where
	ProductionDate>='2026-04-01' and ProductionDate<'2026-07-01'
group by
	ProductFamily
order by 
	TotalActualKg desc

--------------------------------------------------------------------------------------------------------------------
/*11. Raw Milk Supplier Quality 
For IncomingMilk inspections, summarize each Dairy Farm supplier with TotalInspections, FailedInspections, 
HoldInspections, FailRatePct, AverageTemperatureC, and AverageBacteriaCountCFU. Return suppliers with at least 
100 inspections and show the highest FailRatePct first. */
--------------------------------------------------------------------------------------------------------------------
	select
		s.SupplierID,
		s.SupplierCode,
		s.SupplierName,
		count(q.InspectionID) as TotalInspections,
		sum
			(
			case 
				when q.Result='Fail' then 1
				else 0 
				end 
			)as FailedInspections,
		sum
			(
			case 
				when q.Result='Hold' then 1
				else 0
				end
			) as HoldInspections,
	
			sum
			(
			case 
				when q.Result='Fail' then 1
				else 0 
				end 
			) * 100.0 / count(q.InspectionID) as FailRatePct,
			avg(TemperatureC) as AverageTemperatureC,
			avg(BacteriaCountCFU) as AverageBacteriaCountCFU
	
	from Suppliers s 
		inner join
			QualityInspections q
		on s.SupplierID=q.SupplierID
	where 
		InspectionType='IncomingMilk' and
		SupplierType='Dairy Farm'
	group by
		s.SupplierID,
		s.SupplierCode,
		s.SupplierName
	having
		count(q.InspectionID) >= 100
	order by 
		FailRatePct desc 
--------------------------------------------------------------------------------------------------------------------
/*12. Products Above the Overall Reject Benchmark 
Create an intermediate product-level summary that calculates AverageRejectRatePct for each product. Return only 
products whose AverageRejectRatePct is greater than the overall average of the product-level reject rates. Do not use 
a CTE for this question. */
---------------------------------------------------------------------------------------------------------------------
	select
		p.ProductID,
		ProductName,
		ps.AvgRejectRate
	from (
			select
				ProductID,
				avg(RejectQtyKg*100.0/nullif(ActualQtyKg,0)) as AvgRejectRate
			from
			ProductionBatches 
			group by ProductID
			 )  ps
	join 
		Products p
		on p.ProductID=ps.ProductID
	where
		ps.AvgRejectRate>
		(
		select avg(AvgRejectRate) from(
		select
		ProductID,
		avg(RejectQtyKg*100.0/nullif(ActualQtyKg,0)) as AvgRejectRate
		from
		ProductionBatches 
		group by ProductID
		)y
		)
----------------------------------------------------------------------------------------------------------------------
/*13. Materials Above Average Purchase Value 
For purchase orders dated in 2026, calculate TotalPurchaseValue for every material. Use a subquery to return only 
materials whose TotalPurchaseValue is greater than the average TotalPurchaseValue across materials. Do not use a 
CTE. */
----------------------------------------------------------------------------------------------------------------------
	select
		ms.MaterialID,
		m.MaterialName,
		ms.TotalPurchaseValue
	from(
	select
		MaterialID,
		sum(OrderedQty*UnitCost) as TotalPurchaseValue
		from
		PurchaseOrders po
		join
		PurchaseOrderLines pol
		on
		po.POID=pol.POID
		where PODate>='2026-01-01' and PODate<'2027-01-01'
		group by MaterialID) ms
	join
	Materials m on m.MaterialID=ms.MaterialID
	where ms.TotalPurchaseValue>
	(
		select avg(TotalPurchaseValue) from (
			select
			MaterialID,
			sum(OrderedQty*UnitCost) as TotalPurchaseValue
			from
			PurchaseOrders po
			join
			PurchaseOrderLines pol
			on
			po.POID=pol.POID
			where PODate>='2026-01-01' and PODate<'2027-01-01'
			group by MaterialID) x
	)

----------------------------------------------------------------------------------------------------------------------
/*14. High-Output Months 
Use a CTE to create a monthly 2026 production summary containing MonthStart, BatchCount, TotalPlannedKg, 
TotalActualKg, and TotalRejectKg. Return only months where TotalActualKg is greater than the average monthly 
TotalActualKg. */
-----------------------------------------------------------------------------------------------------------------------
	with High_output_Months as
	(
	select
		datetrunc(month,ProductionDate) as MonthStart,
		count(BatchID) as BatchCount,
		sum(PlannedQtyKg) as TotalPlannedKg,
		sum(ActualQtyKg) as TotalActualKg,
		sum(RejectQtyKg) as TotalRejectKg
	from 
		ProductionBatches
	where
		ProductionDate>='2026-01-01' and ProductionDate<'2027-01-01'
	group by
		datetrunc(month,ProductionDate) 
	)
	select * from High_output_Months
		where TotalActualKg > (select avg (TotalActualKg) from High_output_Months)
	
-----------------------------------------------------------------------------------------------------------------------
/*15. Dairy Supplier Performance 
Use at least two CTEs. One CTE should summarize 2026 raw-milk procurement value by Dairy Farm supplier. Another 
should summarize IncomingMilk quality results by supplier. Return suppliers whose procurement value is above the 
average dairy-supplier procurement value and whose PassRatePct is at least 90%. */
------------------------------------------------------------------------------------------------------------------------
	with DairyfarmSummary as
	(
		select
			s.SupplierName,
			s.SupplierID,
			s.SupplierType,
			m.MaterialCategory,
			sum(pol.OrderedQty*pol.UnitCost) as TotalPurchaseValue
		from
			PurchaseOrders po
			join
			Suppliers s
			on
			s.SupplierID=po.SupplierID
			join 
			PurchaseOrderLines pol
			on pol.POID=po.POID
			join
			Materials m
			on m.MaterialID=pol.MaterialID
		where 
			SupplierType='Dairy Farm'
			and PODate>='2026-01-01' and PODate<'2027-01-01'
			and MaterialCategory='Raw Milk'
		group by 
			s.SupplierName,
			s.SupplierID,
			s.SupplierType,
			m.MaterialCategory
	)
	,
	SupplierQuality as
	(
		select 
			s.SupplierName,
			s.SupplierID,
			count(q.InspectionID) as NoOfInspection,
			sum( case when Result='Pass' then 1 else 0 end ) as Totalpass,
			sum( case when Result='Pass' then 1 else 0 end )*100.0/count(q.InspectionID) as PassRatePct
			from
			QualityInspections q
			join
			Suppliers s
			on q.SupplierID=s.SupplierID
		where 
			InspectionType='IncomingMilk'
			and SupplierType='Dairy Farm'
		group by 
			s.SupplierName,
			s.SupplierID
	) 
	select 
		d.SupplierName,
		d.SupplierID,
		SupplierType,
		MaterialCategory,
		d.TotalPurchaseValue,
		PassRatePct
		from DairyfarmSummary d
		join 
		SupplierQuality sq on d.SupplierID=sq.SupplierID 
	where 
	TotalPurchaseValue > (select avg(TotalPurchaseValue) from DairyfarmSummary)
	and PassRatePct >= 90
-----------------------------------------------------------------------------------------------------------------
/*6.3 Hard - 9 Questions */
/*Use only the window-function families covered in class: aggregate windows and ranking windows 
(ROW_NUMBER, RANK, DENSE_RANK). Do not use NTILE.*/ 
-----------------------------------------------------------------------------------------------------------------
/*16. Top Suppliers Inside Each Supplier Type 
Create a 2026 supplier procurement summary, then use DENSE_RANK to rank suppliers by TotalProcurementValue 
inside each SupplierType. Return only the top 3 ranks from each type.*/
-----------------------------------------------------------------------------------------------------------------
	with Supplier_Summary as
	(
	select 
		s.SupplierID,
		s.SupplierName,
		s.SupplierType,
		sum(pol.OrderedQty*pol.UnitCost) as TotalProcurementValue
		from
		Suppliers s
		 join
		PurchaseOrders po
		on 
		s.SupplierID=po.SupplierID
		 join
		PurchaseOrderLines pol
		on
		po.POID=pol.POID
	where 
		PODate>= '2026-01-01' and PODate<'2027-01-01'
	group by
		s.SupplierID,
		s.SupplierName,
		s.SupplierType
	),
	DR as 
	(
	select *, dense_rank()over(partition by SupplierType
								order by TotalProcurementValue desc ) as DenseRankinType
	from Supplier_Summary
	)
	select * from DR where DenseRankinType<=3

------------------------------------------------------------------------------------------------------------------
/*17. Latest Three Purchase Orders per Supplier 
Use ROW_NUMBER to number purchase orders from newest to oldest inside each SupplierID. Return only the latest 3 
purchase orders for every supplier, including SupplierName, PONumber, PODate, POStatus, and FreightCost.*/
------------------------------------------------------------------------------------------------------------------
	with Purchase_Orders_Supplier as
	(
	select
		s.SupplierID,
		s.SupplierName,
		PONumber,
		PODate,
		POStatus,
		FreightCost,
		row_number()over(partition by s.SupplierID order by PODate desc,POID desc) as rowNum
	from
		Suppliers s
		join
		PurchaseOrders po
	on
		s.SupplierID=po.SupplierID
	)
		select * from Purchase_Orders_Supplier
		where rowNum <=3
------------------------------------------------------------------------------------------------------------------
/*18. Best Batches per Product 
For 2026 batches, calculate YieldPct for every batch. Use RANK or DENSE_RANK to rank batches by YieldPct inside 
each ProductID. Return the top 5 ranked batches for every product. YieldPct = TotalActualKg * 100.0 / TotalPlannedKg.*/
-------------------------------------------------------------------------------------------------------------------
	with Product_Batches as
	(
	select 
		pb.BatchCode,
		p.ProductID,
		p.ProductName,
		ActualQtyKg * 100.0 / PlannedQtyKg as YieldPct
	from 
		Products p
		join
		productionBatches pb
		on p.ProductID=pb.ProductID
	where 
		ProductionDate>= '2026-01-01' and ProductionDate<'2027-01-01'
	),
	DR_Batches as 
	(
		select *, dense_rank()over(partition by ProductID order by YieldPct desc) as BatchRanking
		from Product_Batches
	)
		select * from DR_Batches where BatchRanking<=5

-------------------------------------------------------------------------------------------------------------------
/*19. Running Production Output 
For every product, show each 2026 batch in production-date order and calculate RunningActualKg using SUM as a 
window function partitioned by ProductID. Include ProductName, BatchCode, ProductionDate, ActualQtyKg, and 
RunningActualKg. */
--------------------------------------------------------------------------------------------------------------------
	select
		ProductName,
		BatchCode,
		ProductionDate,
		ActualQtyKg,
		sum(ActualQtyKg) over(partition by p.ProductID order by ProductionDate, pb.BatchID
										 rows between unbounded preceding and current row) as RunningActualKg
	from
		ProductionBatches pb
		join
		Products p
		on
		p.ProductID=pb.ProductID
	where
		ProductionDate>= '2026-01-01' and ProductionDate<'2027-01-01'

--------------------------------------------------------------------------------------------------------------------
/*20. Material Usage Variance Benchmark 
Use a CTE to calculate each batch total MaterialVarianceCost = SUM((ActualQty - PlannedQty) * UnitCost). Then add 
the product average MaterialVarianceCost using AVG as a window function partitioned by ProductID. Return batches 
above their product average and rank them from highest variance cost to lowest within each product. */
--------------------------------------------------------------------------------------------------------------------
	 with MaterialVariance as 
	 (
	 select
		 ProductID,
		 p.BatchID,
		 BatchCode,
		 SUM((ActualQty - PlannedQty) * UnitCost) as MaterialVarianceCost
	 from 
		 ProductionBatches p
	 join
		 BatchMaterialUsage bm
		 on
		 p.BatchID=bm.BatchID
	 group by
		 ProductID,
		 p.BatchID,
		 BatchCode
	 ),
	 Mat_Avg as
	 (
	 select * , avg(MaterialVarianceCost) over(partition by ProductID) as Average_MaterialVarianceCost
	 from MaterialVariance
	 )
	 select *, dense_rank()over(partition by ProductID order by MaterialVarianceCost desc) as rankinginProduct
	 from Mat_Avg 
	 where 
		 MaterialVarianceCost>Average_MaterialVarianceCost
---------------------------------------------------------------------------------------------------------------------
/*21. Cumulative Quality Failures 
Create a monthly quality summary by InspectionType with TotalChecks and FailedChecks. Then calculate 
CumulativeFailures using SUM as a window function partitioned by InspectionType and ordered by MonthStart. 
Return all months from 2026.*/
----------------------------------------------------------------------------------------------------------------------
	with InspectionSummary as
	(
	select
		InspectionType,
		datetrunc(month,InspectionDateTime) as MonthStart,
		count(InspectionID) as TotalChecks,
		sum(
		case when Result='Fail' then 1 else 0 end) as FailedChecks
	from
		QualityInspections
	where
		InspectionDateTime>= '2026-01-01' and InspectionDateTime<'2027-01-01'
	group by
		InspectionType,datetrunc(month,InspectionDateTime)
	)
	select *,
	sum(FailedChecks) over (partition by InspectionType order by MonthStart) as CumulativeFailures
	from InspectionSummary
----------------------------------------------------------------------------------------------------------------------
/*22. Monthly Production Line Ranking 
Use a CTE to summarize each ProductionLine by month in 2026 with BatchCount, TotalActualKg, TotalRejectKg, and 
AverageYieldPct. Rank lines inside each month by TotalActualKg using DENSE_RANK and return only the top 2 ranks 
per month.YieldPct = TotalActualKg * 100.0 / TotalPlannedKg*/
----------------------------------------------------------------------------------------------------------------------
	with ProductionLSummary as
	(
	select
		LineID,
		DATETRUNC(month,ProductionDate) as Monthstart,
		count(BatchID) as BatchCount,
		sum(ActualQtyKg) as TotalActualKg,
		sum(RejectQtyKg) as TotalRejectKg,
		avg(ActualQtyKg * 100.0 / PlannedQtyKg) as AverageYieldPct
	from
		ProductionBatches 
	where
		ProductionDate>= '2026-01-01' and ProductionDate<'2027-01-01'
	group by 
		LineID,
		DATETRUNC(month,ProductionDate)
	),
	RankinginMonth as
	(
	select *,
		DENSE_RANK()over(partition by Monthstart  order by TotalActualKg desc) as rankinginmonth
	from 
		ProductionLSummary
	)
	select * from RankinginMonth 
		where 
			rankinginmonth <=2
-----------------------------------------------------------------------------------------------------------------------
/*23. Distributor Product Mix 
Join Dispatches -> ProductionBatches -> Products. For each DistributorName and ProductFamily, calculate TotalCases. 
Use a window SUM to calculate the distributor total cases and derive ContributionPct. Then rank ProductFamily 
inside each distributor by TotalCases and return the top 2 ranks.*/
------------------------------------------------------------------------------------------------------------------------
	with DistributorSummary as
	(
	select
		DistributorName,
		ProductFamily,
		sum(QuantityCases) as TotalCases
		from
		Dispatches d
	join
		ProductionBatches pb
		on
		d.BatchID=pb.BatchID
	join
		Products p
		on
		p.ProductID=pb.ProductID
	group by
		DistributorName,
		ProductFamily
	),
	CTE2 as (
		select *,
			sum(TotalCases)over(partition by DistributorName ) as TotalCasesofDistributor,
			TotalCases*100.0/sum(TotalCases)over(partition by DistributorName ) as ContributionPct
		from DistributorSummary
			), 
	ranking as (
		select *,
			dense_rank()over(partition by DistributorName order by TotalCases desc) as rankinfamily
		from CTE2
			)
	select * from ranking
		where rankinfamily<=2
-------------------------------------------------------------------------------------------------------------------------
/*24. Purchased vs Consumed Material Balance 
Use one CTE to summarize 2026 ReceivedQty from PurchaseOrderLines by MaterialID, and a second CTE to 
summarize 2026 ActualQty from BatchMaterialUsage by MaterialID using ProductionBatches for the date. Join the 
summaries, calculate NetBalanceQty = ReceivedQty - UsedQty and UsageToReceiptPct. Return materials where 
UsedQty > ReceivedQty and rank the shortages from most severe to least severe using a ranking window. */
-------------------------------------------------------------------------------------------------------------------------
with ReceivedQtySummary as
(
select 
pl.MaterialID,
sum(ReceivedQty) as totReceivedQty
from
PurchaseOrderLines pl
join
PurchaseOrders po
on 
pl.POID=po.POID
where
PODate>= '2026-01-01' and PODate<'2027-01-01'
group by pl.MaterialID
),
ActualQtySummary as
(
select
bm.MaterialID,
sum(bm.ActualQty) as totUsedQty
from 
BatchMaterialUsage bm
join
ProductionBatches pb
on
bm.BatchID=pb.BatchID
where
ProductionDate>= '2026-01-01' and ProductionDate<'2027-01-01'
group by
bm.MaterialID
),
Balance as 
(
select
r.MaterialID,
totReceivedQty,
totUsedQty,
totReceivedQty-totUsedQty as NetBalanceQty,
totUsedQty*100.0/nullif(totReceivedQty,0) as UsageToReceiptPct
from
ReceivedQtySummary r
join
ActualQtySummary a
on
a.MaterialID=r.MaterialID
)
select*,
dense_rank()over( order by UsageToReceiptPct desc ) as rankshortages
from Balance
where totUsedQty > totReceivedQty
order by
 rankshortages 

