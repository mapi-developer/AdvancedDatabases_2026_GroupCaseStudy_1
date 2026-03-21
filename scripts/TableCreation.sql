create table Zoo.BiologicalClass(
  BiologicalClassId int identity(1,1) not null,
  Name varchar(100) not null,
  LastModified datetime default sysdatetime(),

  constraint PK_BiologicalClass primary key clustered (BiologicalClassId)
)
GO

create table Zoo.Climate(
  ClimateId int identity(1,1) not null,
  Name varchar(100) not null,
  LastModified datetime default sysdatetime(),

  constraint PK_Climate primary key clustered (ClimateId)
)
GO

create table Zoo.ObservationType(
  TypeId int identity(1,1) not null,
  Name varchar(100) not null,
  LastModified datetime default sysdatetime(),

  constraint PK_ObservationType primary key clustered (TypeId)
)
GO

create table Zoo.EnclosureType(
  TypeId int identity(1,1) not null,
  Name varchar(100) not null,
  LastModified datetime default sysdatetime(),

  constraint PK_EnclosureType primary key clustered (TypeId)
)
GO

create table Zoo.Zone(
  ZoneId int identity(1,1) not null,
  ClimateId int not null,
  Name varchar(100) not null,
  LastModified datetime default sysdatetime(),

  constraint PK_Zone primary key clustered (ZoneId),
  constraint FK_Zone_Climate foreign key (ClimateId)
    references Zoo.Climate(ClimateId)
    on delete no action
)
GO

create table Zoo.Species(
  SpeciesId int identity(1,1) not null,
  BiologicalClassId int not null,
  ScientificName varchar(100) not null,
  CommonName varchar(100),
  LastModified datetime default sysdatetime(),

  constraint PK_Species primary key clustered (SpeciesId),
  constraint FK_Species_BiologicaslClass foreign key (BiologicalClassId)
    references Zoo.BiologicalClass(BiologicalClassId)
    on delete no action
)
GO

create table Zoo.ZoneSpecies(
  ZoneId int not null,
  SpeciesId int not null,
  LastModified datetime default sysdatetime(),

  constraint PK_ZoneSpecies primary key clustered (ZoneId, Speciesid),
  constraint FK_ZoneSpecies_Zone foreign key (ZoneId)
    references Zoo.Zone(ZoneId)
    on delete no action,
  constraint FK_ZoneSpecies_Species foreign key (SpeciesId)
    references Zoo.Species(SpeciesId)
    on delete no action
)
GO

create table Zoo.Keeper(
  KeeperId int identity(1,1) not null,
  Specialty int not null,
  FirstName varchar(100) not null,
  LastName varchar(100) not null,
  HireDate date not null
    constraint DF_Species_HireDate default (sysdatetime()),
  LastModified datetime default sysdatetime(),

  constraint PK_Keeper primary key clustered (KeeperId),
  constraint FK_Keeper_BiologicalClass foreign key (Specialty)
    references Zoo.BiologicalClass(BiologicalClassId)
    on delete no action
)
GO

create table Zoo.Animal(
  AnimalId int identity(1,1) not null,
  DesignedKeeperId int not null,
  SpeciesId int not null,
  Name varchar(100) not null,
  Origin varchar(100) not null,
  BirthYear int not null,
  LastModified datetime default sysdatetime(),

  constraint PK_Animal primary key clustered (AnimalId),
  constraint FK_Animal_Keeper foreign key (DesignedKeeperId)
    references Zoo.Keeper(KeeperId)
    on delete no action,
  constraint FK_Animal_Species foreign key (SpeciesId)
    references Zoo.Species(SpeciesId)
    on delete no action
)
GO

create table Zoo.Observation(
  ObservationId int identity(1,1) not null,
  KeeperId int not null,
  AnimalId int not null,
  TypeId int not null,
  Description varchar(200),
  ObservationDate date not null
    constraint DF_Observation_ObservationDate default (sysdatetime()),
  LastModified datetime default sysdatetime(),

  constraint PK_Observation primary key clustered (ObservationId),
  constraint FK_Observation_Keeper foreign key (KeeperId)
    references Zoo.Keeper(KeeperId)
    on delete no action,
  constraint FK_Observation_Animal foreign key (AnimalId)
    references Zoo.Animal(AnimalId)
    on delete no action,
  constraint FK_Observation_ObservationType foreign key (TypeId)
    references Zoo.ObservationType(TypeId)
    on delete no action
)
GO

create table Zoo.Enclosure(
  EnclosureId int identity(1,1) not null,
  ZoneId int not null,
  TypeId int not null,
  MaxCapacity int not null,
  LastModified datetime default sysdatetime(),

  constraint PK_Enclosure primary key clustered (EnclosureId),
  constraint FK_Enclosure_Zone foreign key (ZoneId)
    references Zoo.Zone(ZoneId)
    on delete no action,
  constraint FK_Enclosure_EnclosureType foreign key (TypeId)
    references Zoo.EnclosureType(TypeId)
    on delete no action
)
GO

create table Zoo.Housing(
  HousingId int identity(1,1) not null,
  AnimalId int not null,
  EnclosureId int not null,
  StartDate date,
  EndDate date,
  LastModified datetime default sysdatetime(),

  constraint PK_Housing primary key (HousingId),
  constraint FK_Housing_Animal foreign key (AnimalId)
    references Zoo.Animal(AnimalId)
    on delete no action,
  constraint FK_Housing_Enclosure foreign key (EnclosureId)
    references Zoo.Enclosure(EnclosureId)
    on delete no action
)
GO

create table Zoo.DimKeeper(
  KeeperId int not null,
  FirstName varchar(100) not null,
  LastName varchar(100) not null,
  HireDate datetime not null,

  constraint PK_DimKeeper primary key clustered(KeeperId)
)

create table Zoo.DimSpecies(
  Speciesid int not null,
  ScientificName varchar(100) not null,
  CommonName varchar(100) not null,

  constraint PK_DimSpecies primary key clustered(Speciesid)
)

create table Zoo.DimZone(
  ZoneId int,
  Name varchar(100) not null,

  constraint PK_DimZone primary key clustered(ZoneId)
)

create table Zoo.DimDate(
  [Date] datetime,
  Quarter int not null,
  Year int not null,
  Month int not null,
  Day int not null,

  constraint PK_DimDate primary key clustered([Date])
)

create table Zoo.DimAnimal(
  AnimalId int not null,
  DesignatedKeeperId int,
  SpeciesId int,
  [Name] varchar(100) not null,
  Origin varchar(100) not null,
  Birthyear int

  constraint PK_DimAnimal primary key clustered (AnimalId),
  constraint FK_DimAnimal_DimKeeper foreign key (DesignatedKeeperId) 
    references Zoo.DimKeeper(KeeperID),
  constraint FK_DimAnimal_DimSpecies foreign key (SpeciesId) 
    references Zoo.DimSpecies(SpeciesId)
)

create table Zoo.HousingOccupancy(
  EnclosureId int not null,
  AnimalId int not null,
  ZoneId int not null,
  [Date] datetime,

  constraint PK_HousingOccupancy primary key clustered(EnclosureId, AnimalId, [Date]),
  constraint FK_HousingOccupancy_DimAnimal foreign key (AnimalId)
    references Zoo.DimAnimal(AnimalId)
    on delete no action,
  constraint FK_HousingOccupancy_DimZone foreign key (ZoneId)
    references Zoo.DimZone(ZoneId)
    on delete no action,
  constraint FK_HousingOccupancy_DimDate foreign key ([Date])
    references Zoo.DimDate([Date])
    on delete no action
)
