EXEC sp_configure 'show advanced options', 1;
GO

RECONFIGURE;
GO 

EXEC sp_configure  'xp_cmdshell',1;
GO

RECONFIGURE;
GO

DECLARE @FilesCmdshell TABLE (
outputCmd NVARCHAR(255)
)
DECLARE @PathForBackUp VARCHAR(255)
DECLARE @FilesCmdshellCursor CURSOR
DECLARE @FilesCmdshellOutputCmd AS NVARCHAR(255)
DECLARE @xp_command as NVARCHAR(255)

SET @PathForBackUp = CONVERT(NVARCHAR(255), SERVERPROPERTY('InstanceDefaultBackupPath')) + '\';
--PRINT @PathForBackUp

SET @xp_command = 'dir /B ' +'"'+ @PathForBackup+ '*.bak"'
PRINT @xp_command
INSERT INTO @FilesCmdshell (outputCmd) EXEC master.sys.xp_cmdshell @xp_command
SELECT * FROM  @FilesCmdshell
SET @FilesCmdshellCursor = CURSOR FOR SELECT outputCmd FROM @FilesCmdshell

OPEN @FilesCmdshellCursor
FETCH NEXT FROM @FilesCmdshellCursor INTO @FilesCmdshellOutputCmd
WHILE @@FETCH_STATUS = 0

BEGIN
DECLARE @cmd NVARCHAR(MAX) = 'RESTORE DATABASE ['+SUBSTRING(@FilesCmdshellOutputCmd, 0, CHARINDEX('.', @FilesCmdshellOutputCmd)) + '] 
FROM DISK = N''' + @PathForBackUp + SUBSTRING(@FilesCmdshellOutputCmd, 0, CHARINDEX('.', @FilesCmdshellOutputCmd)) + '.bak'' WITH RECOVERY;'
PRINT @cmd

EXEC(@cmd)

FETCH NEXT FROM @FilesCmdshellCursor INTO @FilesCmdshellOutputCmd
END
