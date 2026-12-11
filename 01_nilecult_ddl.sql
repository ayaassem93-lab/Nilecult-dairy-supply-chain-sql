
CREATE DATABASE DairySupplyChainDB
USE DairySupplyChainDB

CREATE TABLE Suppliers 
(
SupplierID int primary key,
SupplierCode varchar(10) not null unique,
SupplierName varchar(120) not null,
SupplierType varchar(20) not null check(SupplierType in ('Dairy Farm', 'Ingredient', 'Packaging')),
Governorate varchar(50) not null,
LeadTimeDays TINYINT not null check  (LeadTimeDays>0),
QualityRating decimal(3,2) check (QualityRating>=1 and QualityRating<=5),
status varchar(10) default 'Active' check (status in ('Active','Inactive'))
)

CREATE TABLE Materials
(
MaterialID int primary key,
MaterialCode varchar(12) not null unique,
MaterialName varchar(120) not null,
MaterialCategory varchar(30) check(MaterialCategory in ('Raw Milk', 'Ingredient', 'Culture', 'Fruit Preparation', 'Flavor', 'Packaging')),
UOM varchar(10) check (UOM in( 'L', 'KG', 'PCS')),
StorageType varchar(15) check (StorageType in ('Chilled','Frozen','Ambient')),
ShelfLifeDays smallint check(ShelfLifeDays>0),
Standardcost decimal(12,4) check(Standardcost>0),
Status varchar(10)  default 'Active' check (status in ('Active','Inactive'))
)

CREATE TABLE Products
(
ProductID int primary key,
ProductCode varchar(12) not null unique,
ProductName varchar(120) not null,
ProductFamily varchar(30) check (ProductFamily in ('Set Yoghurt','Stirred Yoghurt','Family Tub')),
Flavor varchar(30) check (Flavor in ('Plain', 'Strawberry', 'Mango', 'Blueberry', 'Vanilla')),
PackSizeG smallint check (PackSizeG>0),
UnitsPerCase smallint check(UnitsPerCase>0),
TargetPH decimal(3,2) check(TargetPH>=4.00 and TargetPH<=4.80),
ShelfLifeDays smallint check (ShelfLifeDays>0),
Status varchar(10) default 'Active' check (status in ('Active','Inactive'))
)

CREATE TABLE ProductionLines
(
LineID int primary key,
LineCode varchar(10) not null unique,
LineName varchar(80) not null,
RatedCapacityKgPerHour decimal(10,2) check (RatedCapacityKgPerHour>0),
Status varchar(10) default 'Active' check (status in ('Active','Inactive'))
)

CREATE TABLE PurchaseOrders
(
POID bigint primary key,
PONumber varchar(20) not null unique,
SupplierID int not null foreign key references Suppliers (SupplierID),
PODate date not null,
ExpectedDate date not null  ,
POStatus varchar(15) check (POStatus in ('Open', 'Partial', 'Closed', 'Cancelled')),
Currency char(3) check (Currency in('EGP', 'USD', 'EUR')),
FreightCost decimal(12,2) check (FreightCost>=0),
check(ExpectedDate>=PODate)
)

CREATE TABLE PurchaseOrderLines
(
POLineID bigint primary key,
POID bigint not null foreign key references PurchaseOrders(POID) ,
MaterialID int not null foreign key references Materials (MaterialID),
OrderedQty decimal(14,3) check (OrderedQty>0),
ReceivedQty decimal(14,3) check (ReceivedQty>=0),
UnitCost decimal(12,4) check(UnitCost>0),
LineStatus varchar(15) check (LineStatus in ('Open', 'Partial', 'Received', 'Cancelled')),
unique (POID,MAterialID)
)

CREATE TABLE ProductionBatches
(
BatchID bigint primary key,
BatchCode varchar (20) not null unique,
ProductID int not null foreign key references Products (ProductID) ,
LineID int not null foreign key references ProductionLines (LineID),
ProductionDate date not null,
PlannedQtyKg decimal(14,2) check (PlannedQtyKg>0) ,
ActualQtyKg decimal(14,2) check (ActualQtyKg>=0),
RejectQtyKg decimal(14,2),
StartDateTime datetime2 not null,
EndDateTime datetime2 not null  ,
BatchStatus varchar(15) check(BatchStatus in ('In Process','Released','On Hold','Rejected')),
check(EndDateTime>StartDateTime),
 check (RejectQtyKg>=0 and RejectQtyKg<=ActualQtyKg)
)

CREATE TABLE BatchMaterialUsage
(
UsageID bigint primary key,
BatchID bigint not null foreign key references ProductionBatches (BatchID) ,
MaterialID int not null foreign key references Materials (MaterialID),
MaterialLotNo varchar(25) not null,
PlannedQty decimal(14,3) check (PlannedQty>0),
ActualQty decimal(14,3) check (ActualQty>=0),
WasteQty decimal(14,3) check(WasteQty>=0),
UnitCost decimal(12,4) check (UnitCost>0),
unique (BatchID,MaterialID,MaterialLotNo) 
)

CREATE TABLE QualityInspections
(
InspectionID bigint primary key,
InspectionType varchar(20) check (InspectionType in ('IncomingMilk','InProcess','FinishedProduct')),
SupplierID int foreign key references Suppliers(SupplierID),
BatchID bigint foreign key references ProductionBatches (BatchID),
InspectionDateTime datetime2 not null,
TemperatureC decimal(4,1) not null,
PHValue decimal(3,2) not null check (PHValue>=0 and PHValue<=14),
FatPct decimal(4,2) check (FatPct>=0 and FatPct<=100),
BacteriaCountCFU int check (BacteriaCountCFU>=0),
Result varchar(10) check(Result in ('Pass','Hold','Fail')),
InspectorCode varchar(10) not null,
Notes varchar(200),
check
(
(InspectionType='IncomingMilk' and SupplierID is not null and BatchID is null)
or
(InspectionType in ('InProcess','FinishedProduct') and SupplierID is null and BatchID is not null)
)
)

CREATE TABLE Dispatches
(
DispatchID bigint primary key,
DispatchNumber varchar (20) not null unique,
BatchID bigint not null foreign key references ProductionBatches (BatchID),
DispatchDateTime datetime2 not null,
DestinationGovernorate varchar(50) not null,
DistributorName varchar(120) not null,
QuantityCases int check(QuantityCases>0) ,
TruckCode varchar (15) not null,
DispatchTemPeratureC decimal(4,1) not null,
DeliveryStatus varchar(25) check (DeliveryStatus in ('Delivered','Returned','RejectedAtDestination'))
)
