create trigger trg_UpdateTimestamp
on Zoo.Animal
for insert, update
as
begin
    SET NOCOUNT ON;

    UPDATE zoo.Animal
    SET LastModified = SYSDATETIME()
    FROM zoo.Animal t
    INNER JOIN inserted i ON t.AnimalId = i.AnimalId;
END

select * from zoo.DimDate