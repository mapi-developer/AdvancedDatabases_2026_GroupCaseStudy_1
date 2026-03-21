go
declare @lower date, @upper date
select 
    @lower = datefromparts(year(min(h.StartDate)), 1, 1),
    @upper = datefromparts(year(max(h.StartDate)), 12, 31)
from Zoo.Housing h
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
using (select k.KeeperId, k.FirstName, k.LastName, k.HireDate from Zoo.Keeper k) as source
on target.KeeperId = source.keeperId
when matched then 
    update set 
        target.FirstName = source.FirstName
        ,target.LastName = source.LastName
        ,target.HireDate= source.HireDate
when not matched by target then 
    insert (KeeperId, FirstName, LastName, HireDate) 
    values (source.KeeperId, source.FirstName, source.LastName, source.HireDate)
when not matched by source then 
    delete;


merge into Zoo.HousingOccupancy as target
using (
    select h.EnclosureId, h.AnimalId, e.ZoneId, h.StartDate as [Date]
    from Zoo.Housing h
    join Zoo.Enclosure e on h.EnclosureId = e.EnclosureId
    where h.StartDate is not null
) as source
on target.EnclosureId = source.EnclosureId
    and target.AnimalId = source.AnimalId 
    and target.[Date] = source.[Date]
when matched then
    update set 
        target.EnclosureId = source.EnclosureId
        , target.AnimalId = source.AnimalId
        , target.ZoneId = source.ZoneId
        , target.[Date] = source.[Date]
when not matched by target then
    insert (EnclosureId, AnimalId, ZoneId, [Date]) 
    values (source.EnclosureId, source.AnimalId, source.ZoneId, source.[Date])
when not matched by source then
    delete;
