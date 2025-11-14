--To view the existing keys and certificates
SELECT * FROM SYS.SYMMETRIC_KEYS
SELECT * FROM SYS.CERTIFICATES
--DROP MASTER KEY

--Create the Database Master Key
USE MASTER;
GO
CREATE MASTER KEY ENCRYPTION
BY PASSWORD='ThisIsNotMyStrongPassword#';
GO

--View the keys
SELECT * FROM SYS.SYMMETRIC_KEYS

--Create the Server Certificate
CREATE CERTIFICATE [AWS-CHENNAI-UG-CRET]
WITH 
SUBJECT='THIS CERTIFICATE WILL BE USED FOR DATABASE ENCRYPTION';
GO

--View the certificates
SELECT * FROM SYS.CERTIFICATES

--Try dropping the master key now
DROP MASTER KEY


--Create a new database for the demo
CREATE DATABASE [AWS-Chennai-UG];
GO

--Show the encryption status
SELECT name, is_encrypted
FROM sys.databases
WHERE name = 'AWS-Chennai-UG';

USE [AWS-Chennai-UG]
GO
CREATE DATABASE ENCRYPTION KEY
WITH ALGORITHM = AES_256
ENCRYPTION BY SERVER CERTIFICATE [AWS-CHENNAI-UG-CRET]
GO

ALTER DATABASE [AWS-Chennai-UG]
SET ENCRYPTION ON;
GO

--Show the encryption status
SELECT name, is_encrypted
FROM sys.databases
WHERE name = 'AWS-Chennai-UG';

--Turn off encryption
ALTER DATABASE [AWS-Chennai-UG]
SET ENCRYPTION OFF;
GO




/*
############  BONUS  ############
Backing up and restoring TDE enabled database to another server
*/
--On the source server
USE MASTER;

BACKUP CERTIFICATE [AWS-CHENNAI-UG-CRET]
TO FILE = 'C:\Temp\AWS-CHENNAI-UG-CRET'
WITH PRIVATE KEY (file='C:\Temp\AWS-CHENNAI-UG-CRET-Key.pvk', ENCRYPTION BY PASSWORD='PlsDontUseThisPassword!')
GO

BACKUP DATABASE [AWS-Chennai-UG] TO  DISK = N'C:\Temp\AWS_Chennai_UG_Full_15Nov2025.bak'

--Restore the database on a new SQL Instance
USE Master;
GO

RESTORE DATABASE [AWS-Chennai-UG] FROM  DISK = N'C:\Temp\AWS_Chennai_UG_Full_15Nov2025.bak'


CREATE MASTER KEY ENCRYPTION
BY PASSWORD='ThisIsAnotherWeakPassword#';
GO

USE MASTER
GO
CREATE CERTIFICATE TDETest_Certificate
FROM FILE = 'C:\Temp\AWS-CHENNAI-UG-CRET'
WITH PRIVATE KEY (FILE = 'C:\Temp\AWS-CHENNAI-UG-CRET-Key.pvk',
DECRYPTION BY PASSWORD = 'PlsDontUseThisPassword!' );
 

--Then do the restore 
USE [master]
RESTORE DATABASE [AWS-Chennai-UG] 
FROM  DISK = N'C:\Temp\AWS_Chennai_UG_Full_15Nov2025.bak' WITH  FILE = 1,  
MOVE N'AWS-Chennai-UG' TO N'C:\Inst2\AWS-Chennai-UG.mdf',  
MOVE N'AWS-Chennai-UG_log' TO N'C:\Inst2\AWS-Chennai-UG_log.ldf'
GO