declare @lower date, @upper date
select 
    @lower = datefromparts(year(min(o.ObservationDate)), 1, 1),
    @upper = datefromparts(year(max(o.ObservationDate)), 12, 31)
from Zoo.Observation o
declare @actualdate date 
set @actualdate = @lower
while @actualdate <= @upper
begin 
    insert Zoo.DimDate values(
        @actualdate,
        datepart(quarter, @actualdate),
        year(@actualdate),
        month(@actualdate),
        day(@actualdate)
    )

    set @actualdate = dateadd(day, 1, @actualdate)
end

merge into Zoo.DimZone as target
using (select z.ZoneId, z.Name from Zoo.Zone z) as source
on target.ZoneId = source.ZoneId
when matched then 
    update set target.Name = source.Name
when not matched by target then 
    insert (ZoneId, Name) 
    values (source.ZoneId, source.Name)
when not matched by source then 
    delete;


merge into Zoo.DimKeeper as target
using (select z.KeeperId, z.FirstName,z.LastName,HireDate from Zoo.Keeper z) as source
on target.KeeperId = source.keeperId
when matched then 
    update set target.FirstName = source.FirstName,target.LastName = source.LastName,target.HireDate= source.HireDate
when not matched by target then 
    insert (KeeperId, FirstName,LastName,HireDate) 
    values (source.KeeperId, source.FirstName,source.LastName,source.HireDate)
when not matched by source then 
    delete;




merge into Zoo.DimKeeper as target
using (select z.KeeperId, z.FirstName,z.LastName,HireDate from Zoo.Keeper z) as source
on target.KeeperId = source.keeperId
when matched then 
    update set target.FirstName = source.FirstName,target.LastName = source.LastName,target.HireDate= source.HireDate
when not matched by target then 
    insert (KeeperId, FirstName,LastName,HireDate) 
    values (source.KeeperId, source.FirstName,source.LastName,source.HireDate)
when not matched by source then 
    delete;


merge into Zoo.HousingOccupancy as target
using (select z.AnimalId, z.ZoneId,z.Date
from zoo.Enclosure z
left join zoo.DimAnimal a on z.AnimalId = a.AnimalId
left join zoo.DimZone zo on z.ZoneId = zo.ZoneId
left join zoo.DimDate d on z.Date = d.Date) as source
on target.EnclosureId = source.EndclosureId
when matched then 
    update set target.AnimalId= source.AnimalId,target.ZoneId = source.ZoneID,target.Date= source.Date
when not matched by target then 
    insert (AnimalId, ZoneId,Date) 
    values (source.AnimalId, source.ZoneId,source.Date)
when not matched by source then 
    delete;


DROP TABLE IF EXISTS Zoo.HousingOccupancy;

CREATE TABLE Zoo.HousingOccupancy(
    EnclosureId int NOT NULL,
    AnimalId int NOT NULL,
    ZoneId int NOT NULL,
    [Date] datetime NOT NULL,
    
    -- FIX: Composite Primary Key allows multiple records per enclosure
    CONSTRAINT PK_HousingOccupancy PRIMARY KEY CLUSTERED (EnclosureId, AnimalId, [Date]),
    
    CONSTRAINT FK_HousingOccupancy_Animal FOREIGN KEY (AnimalId) REFERENCES Zoo.DimAnimal(AnimalId),
    CONSTRAINT FK_HousingOccupancy_Zone FOREIGN KEY (ZoneId) REFERENCES Zoo.DimZone(ZoneId),
    CONSTRAINT FK_HousingOccupancy_Date FOREIGN KEY ([Date]) REFERENCES Zoo.DimDate([Date])
);

-- 1. Force insert any missing dates into DimDate
INSERT INTO Zoo.DimDate ([Date], [Quarter], [Year], [Month], [Day])
SELECT DISTINCT 
    StartDate, 
    DATEPART(QUARTER, StartDate), 
    YEAR(StartDate), 
    MONTH(StartDate), 
    DAY(StartDate)
FROM Zoo.Housing
WHERE StartDate IS NOT NULL 
  AND StartDate NOT IN (SELECT [Date] FROM Zoo.DimDate);

-- 2. Run the HousingOccupancy Merge
MERGE INTO Zoo.HousingOccupancy AS target
USING (
    SELECT h.EnclosureId, h.AnimalId, e.ZoneId, h.StartDate AS [Date]
    FROM Zoo.Housing h
    JOIN Zoo.Enclosure e ON h.EnclosureId = e.EnclosureId
    WHERE h.StartDate IS NOT NULL
) AS source
ON target.EnclosureId = source.EnclosureId 
   AND target.AnimalId = source.AnimalId 
   AND target.[Date] = source.[Date]
WHEN NOT MATCHED BY TARGET THEN 
    INSERT (EnclosureId, AnimalId, ZoneId, [Date]) 
    VALUES (source.EnclosureId, source.AnimalId, source.ZoneId, source.[Date])
WHEN NOT MATCHED BY SOURCE THEN 
    DELETE;

select * from zoo.HousingOccupancy


