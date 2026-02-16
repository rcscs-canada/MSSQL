USE master;
GO

DECLARE @DBName VARCHAR(255)
DECLARE @PathForBackUp VARCHAR(255)
DECLARE @FileName VARCHAR(255)
DECLARE @DateFile VARCHAR(255)
DECLARE @SQL NVARCHAR(2048)

-- Set the backup directory
SET @PathForBackUp = CONVERT(NVARCHAR(255), SERVERPROPERTY('InstanceDefaultBackupPath'));

SET @DateFile = REPLACE(REPLACE(CONVERT(VARCHAR(20), GETDATE(), 120), ' ', 'T'), ':', '')

-- Cursor to loop through all databases (excluding temp)
DECLARE backupCursor CURSOR FOR
SELECT name
FROM sys.databases
WHERE   state = 0  -- Online databases only
  AND name NOT IN ('master', 'model', 'msdb', 'tempdb')

OPEN backupCursor
FETCH NEXT FROM backupCursor INTO @DBName

WHILE @@FETCH_STATUS = 0
BEGIN
    SET @FileName = @PathForBackUp + '\' + @DBName + '_' + @DateFile + '.bak'
    SET @SQL = 'BACKUP DATABASE [' + @DBName + '] TO DISK = ''' + @FileName + ''' WITH COMPRESSION, STATS = 10'

    PRINT @SQL
    EXEC sp_executesql @SQL

    FETCH NEXT FROM backupCursor INTO @DBName
END

CLOSE backupCursor
DEALLOCATE backupCursor   