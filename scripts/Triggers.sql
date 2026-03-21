create trigger trg_UpdateTimestamp
on Zoo.Animal
for insert, update
as
begin
    set nocount on;

    update zoo.Animal
    set LastModified = sysdatetime()
    from zoo.Animal t
    inner join inserted i on t.AnimalId = i.AnimalId;
end
