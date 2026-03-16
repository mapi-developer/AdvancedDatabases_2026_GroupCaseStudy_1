declare @AnimalTarget int = (select count(*) from Zoo.Animal)
declare @AnimalSource int = (select count(distinct animal_id) from Zoo.Zoo)

declare @BioClassTarget int = (select count(*) from Zoo.BiologicalClass)
declare @BioClassSource int = (select count(distinct species_bio_class) from Zoo.Zoo)

declare @ClimateTarget int = (select count(*) from Zoo.Climate)
declare @ClimateSource int = (select count(distinct zone_climate) from Zoo.Zoo)

declare @EnclosureTarget int = (select count(*) from Zoo.Enclosure)
declare @EnclosureSource int = (select count(distinct current_enclosure_id) from Zoo.Zoo)

declare @EnclosureTypeTarget int = (select count(*) from Zoo.EnclosureType)
declare @EnclosureTypeSource int = (select count(distinct current_enclosure_type) from Zoo.Zoo)

declare @HousingTarget int = (select count(*) from Zoo.Housing)
declare @HousingSource int;

;with HousingUnpacked as (
    select distinct
        cast(substring(z.animal_id, 2, len(z.animal_id)-1) as int) [animal_id],
        cast(replace(left(s.value, charindex('@', s.value) - 1), 'E', '') as int) as EnclosureId,
        cast(substring(s.value, charindex('[', s.value) + 1, 10) as date) as StartDate,
        cast(nullif(substring(s.value, charindex('..', s.value) + 2, charindex(']', s.value) - charindex('..', s.value) - 2), '') as date) as EndDate
    from Zoo.Zoo z
    cross apply string_split(z.assignment_history_packed, '|') as s
    where z.assignment_history_packed is not null and s.value <> ''
)
select @HousingSource = count(*) from HousingUnpacked 
where EnclosureId in (select e.EnclosureId from Zoo.Enclosure e);

declare @KeeperTarget int = (select count(*) from Zoo.Keeper)
declare @KeeperSource int = (
    select count(*)
    from (
        select distinct 
            designated_keeper_first_name, 
            designated_keeper_last_name, 
            designated_keeper_specialty, 
            designated_keeper_hire_date 
        from Zoo.Zoo
    ) as UniqueKeeper
)

declare @ObservationTarget int = (select count(*) from Zoo.Observation)
declare @ObservationSource int = (
    select count(*)
    from (
        select distinct
            observation_note,
            observation_date,
            k.KeeperId,
            a.AnimalId
        from Zoo.Zoo
        join Zoo.Keeper k on k.FirstName = observing_keeper_first_name and k.LastName = observing_keeper_last_name
        join Zoo.Animal a on a.AnimalId = cast(substring(animal_id, 2, len(animal_id)-1) as int)
    ) as UniqueObservations
)

declare @ObservationTypeTarget int = (select count(*) from Zoo.ObservationType)
declare @ObservationTypeSource int = (select count(distinct observation_type) from Zoo.Zoo)

declare @SpeciesTarget int = (select count(*) from Zoo.Species)
declare @SpeciesSource int = (select count(distinct species_scientific_name) from Zoo.Zoo)

declare @ZoneTarget int = (select count(*) from Zoo.Zone)
declare @ZoneSource int = (select count(distinct zone_name) from Zoo.Zoo)

declare @ZoneSpeciesTarget int = (select count(*) from Zoo.ZoneSpecies)
declare @ZoneSpeciesSource int = (
    select count(*)
    from (
        select distinct z.ZoneId, s.SpeciesId from Zoo.Zoo
        join Zoo.Zone z on z.Name = zone_name
        join Zoo.Species s on s.ScientificName = species_scientific_name
    ) as ZoneSpeciesUnique
)

select 
    case when @AnimalTarget = @AnimalSource then 'True' else 'False' end [AnimalMatch],
    case when @BioClassTarget = @BioClassSource then 'True' else 'False' end [BioClassMatch],
    case when @ClimateTarget = @ClimateSource then 'True' else 'False' end [ClimateMatch],
    case when @EnclosureTarget = @EnclosureSource then 'True' else 'False' end [EnclosureMatch],
    case when @EnclosureTypeTarget = @EnclosureTypeSource then 'True' else 'False' end [EnclosureTypeMatch],
    case when @HousingTarget = @HousingSource then 'True' else 'False' end [HousingMatch],
    case when @KeeperTarget = @KeeperSource then 'True' else 'False' end [KeeperMatch],
    case when @ObservationTarget = @ObservationSource then 'True' else 'False' end [ObservationMatch],
    case when @ObservationTypeTarget = @ObservationTypeSource then 'True' else 'False' end [ObservationTypeMatch],
    case when @SpeciesTarget = @SpeciesSource then 'True' else 'False' end [SpeciesMatch],
    case when @ZoneTarget = @ZoneSource then 'True' else 'False' end [ZoneMatch],
    case when @ZoneSpeciesTarget = @ZoneSpeciesSource then 'True' else 'False' end [ZoneSpeciesMatch]

-- BUSINESS NEEDS QUERIES
select a.AnimalId
from Zoo.Animal a
join Zoo.Housing h on h.AnimalId = a.AnimalId
join Zoo.Enclosure e on e.EnclosureId = h.EnclosureId
where e.ZoneId = 2

select 
    a.Name [AnimalName],
    ot.Name [ObservationType],
    o.Description [ObservationDescription],
    o.ObservationDate [ObservationDate],
    isnull(k.FirstName, '') + ' ' + isnull(k.LastName, '') [KeeperName]
from Zoo.Observation o
join Zoo.Keeper k on k.KeeperId = o.KeeperId
join Zoo.ObservationType ot on ot.TypeId = o.TypeId
join Zoo.Animal a on a.AnimalId = o.AnimalId
where o.AnimalId = 2

select *
from Zoo.Animal a
join (select
        AnimalId,
        count(distinct KeeperId) [KeepersAmount]
    from zoo.Observation
    group by AnimalId
    having count(distinct KeeperId) > 1
) a_2 on a.AnimalId = a_2.AnimalId

select
    h.EnclosureId,
    count(distinct AnimalId) [AnimalsAmount],
    e.MaxCapacity
from Zoo.Housing h
join Zoo.Enclosure e on h.EnclosureId = e.EnclosureId
group by h.EnclosureId, e.MaxCapacity
having count(distinct h.AnimalId) = e.MaxCapacity
