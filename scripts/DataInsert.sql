insert into Zoo.BiologicalClass(Name)
select distinct species_bio_class from Zoo.Zoo
GO

insert into Zoo.Climate(Name)
select distinct zone_climate from Zoo.Zoo
GO

insert into Zoo.ObservationType(Name)
select distinct observation_type from Zoo.Zoo
GO

insert into Zoo.EnclosureType(Name)
select distinct current_enclosure_type from Zoo.Zoo
GO

insert into Zoo.Zone(ClimateId, Name)
select distinct c.ClimateId, zone_name from Zoo.Zoo
join Zoo.Climate c on c.Name = zone_climate 
go

insert into Zoo.Species(BiologicalClassId, ScientificName, CommonName)
select distinct b.BiologicalClassId, species_scientific_name, species_common_name from Zoo.Zoo
join Zoo.BiologicalClass b on b.Name = species_bio_class
GO

insert into Zoo.ZoneSpecies(ZoneId, SpeciesId)
select distinct z.ZoneId, s.SpeciesId from Zoo.Zoo
join Zoo.Zone z on z.Name = zone_name
join Zoo.Species s on s.ScientificName = species_scientific_name
GO

insert into Zoo.Keeper(FirstName, LastName, HireDate, Specialty)
select distinct designated_keeper_first_name, designated_keeper_last_name, designated_keeper_hire_date, b.BiologicalClassId from Zoo.Zoo
join Zoo.BiologicalClass b on b.Name = designated_keeper_specialty
GO

set IDENTITY_INSERT Zoo.Animal on;
with RankedAnimals as (
    select 
        cast(substring(z.animal_id, 2, len(z.animal_id)-1) as int) [animal_id],
        z.animal_given_name,
        z.animal_place_of_origin,
        z.animal_year_of_birth,
        k.KeeperId,
        s.SpeciesId,
        row_number() over(partition by z.animal_id order by z.observation_date desc) as RowNum
    from Zoo.Zoo z
    join Zoo.Keeper k 
        on k.FirstName = z.designated_keeper_first_name 
        and k.LastName = z.designated_keeper_last_name
    join Zoo.Species s 
        on s.ScientificName = z.species_scientific_name
)
insert into Zoo.Animal(AnimalId, Name, Origin, BirthYear, DesignedKeeperId, SpeciesId)
select distinct
    animal_id,
    animal_given_name,
    animal_place_of_origin,
    animal_year_of_birth,
    KeeperId,
    SpeciesId
from RankedAnimals
where RowNum = 1
set IDENTITY_INSERT Zoo.Animal off;
GO

insert into Zoo.Observation(TypeId, Description, ObservationDate, KeeperId, AnimalId)
select distinct 
    ot.TypeId,
    observation_note,
    observation_date,
    k.KeeperId,
    a.AnimalId
from Zoo.Zoo
join Zoo.ObservationType ot on ot.Name = observation_type
join Zoo.Keeper k on k.FirstName = observing_keeper_first_name and k.LastName = observing_keeper_last_name
join Zoo.Animal a on a.AnimalId = cast(substring(animal_id, 2, len(animal_id)-1) as int)
GO

set IDENTITY_INSERT Zoo.Enclosure on;
with RankedEnclosure as (
    select distinct
        cast(current_enclosure_id as int) [enclosure_id], 
        et.TypeId, 
        z.ZoneId, 
        current_enclosure_max_capacity, 
        row_number() over(partition by current_enclosure_id order by observation_date desc) as RowNum
    from Zoo.Zoo
    join Zoo.EnclosureType et on et.Name = current_enclosure_type
    join Zoo.Zone z on z.name = zone_name
)
insert into Zoo.Enclosure(EnclosureId, TypeId, ZoneId, MaxCapacity)
select distinct
    enclosure_id,
    TypeId,
    ZoneId,
    current_enclosure_max_capacity
from RankedEnclosure
where RowNum = 1
set IDENTITY_INSERT Zoo.Enclosure off;
GO

with HousingUnpacked as (
    select distinct
        cast(substring(z.animal_id, 2, len(z.animal_id)-1) as int) [animal_id],
        cast(replace(left(s.value, charindex('@', s.value) - 1), 'E', '') as int) as EnclosureId,
        cast(substring(s.value, charindex('[', s.value) + 1, 10) as date) as StartDate,
        cast(nullif(substring(s.value, charindex('..', s.value) + 2, charindex(']', s.value) - charindex('..', s.value) - 2), '') as date) as EndDate
    from Zoo.Zoo z
    cross apply string_split(z.assignment_history_packed, '|') as s
    where z.assignment_history_packed is not null and s.value <> ''
)
insert into Zoo.Housing(AnimalId, EnclosureId, StartDate, EndDate)
select distinct
    animal_id,
    EnclosureId,
    StartDate,
    EndDate
from HousingUnpacked
where EnclosureId in (select e.EnclosureId from Zoo.Enclosure e)
GO
