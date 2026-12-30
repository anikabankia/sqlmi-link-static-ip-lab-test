SET NOCOUNT ON; USE master;
IF NOT EXISTS (SELECT * FROM sys.symmetric_keys WHERE symmetric_key_id=101) CREATE MASTER KEY ENCRYPTION BY PASSWORD='***set-your-own***';
GO
IF NOT EXISTS (SELECT 1 FROM sys.certificates WHERE name=N'Cert_win_client_endpoint') CREATE CERTIFICATE [Cert_win_client_endpoint] WITH SUBJECT='Certificate for win-client endpoint', EXPIRY_DATE='12/31/2030';
IF NOT EXISTS (SELECT 1 FROM sys.database_mirroring_endpoints) CREATE ENDPOINT database_mirroring_endpoint STATE=STARTED AS TCP (LISTENER_PORT=5022, LISTENER_IP=ALL) FOR DATABASE_MIRRORING (ROLE=ALL, AUTHENTICATION=CERTIFICATE [Cert_win_client_endpoint], ENCRYPTION=REQUIRED ALGORITHM AES);
GO
DECLARE @i int=1,@d sysname,@s nvarchar(max);
WHILE @i<=3 BEGIN SET @d=N'HowtoDB'+CAST(@i AS nvarchar(1));
 IF DB_ID(@d) IS NULL BEGIN
  EXEC(N'CREATE DATABASE '+@d+N'; ALTER DATABASE '+@d+N' SET RECOVERY FULL;'); EXEC(N'USE '+@d+N'; CREATE TABLE dbo.t(id int IDENTITY PRIMARY KEY,p nvarchar(100)); INSERT dbo.t(p) SELECT TOP(1000) CONVERT(nvarchar(100),NEWID()) FROM sys.all_objects;');
  EXEC(N'BACKUP DATABASE '+@d+N' TO DISK=N''C:\lab\'+@d+N'.bak'' WITH INIT,FORMAT;'); END
 IF NOT EXISTS (SELECT 1 FROM sys.availability_groups WHERE name=N'AG_'+@d)
  EXEC(N'CREATE AVAILABILITY GROUP [AG_'+@d+N'] WITH (CLUSTER_TYPE=NONE) FOR DATABASE '+@d+N' REPLICA ON N'''+@@SERVERNAME+N''' WITH (ENDPOINT_URL=''TCP://10.1.1.10:5022'',AVAILABILITY_MODE=SYNCHRONOUS_COMMIT,FAILOVER_MODE=MANUAL,SEEDING_MODE=AUTOMATIC);');
 SET @i+=1; END
GO
SELECT @@SERVERNAME srv, SERVERPROPERTY('ProductVersion') v; SELECT name,state_desc FROM sys.database_mirroring_endpoints; SELECT name FROM sys.availability_groups;
SELECT 'CERT:'+CONVERT(varchar(max),CERTENCODED(CERT_ID(N'Cert_win_client_endpoint')),1);
