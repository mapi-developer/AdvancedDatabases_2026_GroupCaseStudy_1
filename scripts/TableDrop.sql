DECLARE @tableName NVARCHAR(255) = 'ZoneSpecies'; -- Database Name to DROP
DECLARE @schema     NVARCHAR(255) = 'Zoo';
DECLARE @sql        NVARCHAR(MAX) = N'';

SELECT @sql += 'ALTER TABLE ' + QUOTENAME(SCHEMA_NAME(t.schema_id)) + '.' + QUOTENAME(t.name) + 
               ' DROP CONSTRAINT ' + QUOTENAME(fk.name) + ';' + CHAR(13)
FROM sys.foreign_keys AS fk
INNER JOIN sys.tables AS t ON fk.parent_object_id = t.object_id
WHERE fk.referenced_object_id = OBJECT_ID(QUOTENAME(@schema) + '.' + QUOTENAME(@tableName));

EXEC sp_executesql @sql;

EXEC('DROP TABLE ' + @schema + '.' + @tableName);

PRINT 'Table ' + @tableName + ' and all referencing constraints have been deleted.';