-- ================================================================
-- ADD CONTAINER MANAGED IDENTITY TO SQL DATABASE (SIMPLE METHOD)
-- ================================================================
-- 
-- Container: mssql-mcp-server-v2
-- Object ID: b1ec1f0d-0083-4dcd-95f5-6162577c9f5a
-- 
-- ⚠️ IMPORTANT: Run this script as SQL ADMIN user!
-- Connect to: adventureworks8700.database.windows.net
-- Database: adventureworks
-- Authentication: Azure Active Directory - Universal with MFA
-- 
-- This method uses FROM EXTERNAL PROVIDER which is much simpler!
-- ================================================================

-- Step 1: Drop existing user if it exists
IF EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'mssql-mcp-server-v2')
BEGIN
    DROP USER [mssql-mcp-server-v2];
    SELECT 'Dropped existing user: mssql-mcp-server-v2' AS Status;
END
ELSE
BEGIN
    SELECT 'User does not exist yet' AS Status;
END
GO

-- Step 2: Create the managed identity user using FROM EXTERNAL PROVIDER
-- This automatically handles the SID conversion!
CREATE USER [mssql-mcp-server-v2] FROM EXTERNAL PROVIDER;
SELECT 'Created managed identity user: mssql-mcp-server-v2' AS Status;
GO

-- Step 3: Grant db_datareader role (read data from tables)
ALTER ROLE db_datareader ADD MEMBER [mssql-mcp-server-v2];
SELECT 'Granted db_datareader role' AS Status;
GO

-- Step 4: Grant db_datawriter role (insert, update, delete data)
ALTER ROLE db_datawriter ADD MEMBER [mssql-mcp-server-v2];
SELECT 'Granted db_datawriter role' AS Status;
GO

-- Step 5: Grant db_ddladmin role (create/drop tables and indexes)
ALTER ROLE db_ddladmin ADD MEMBER [mssql-mcp-server-v2];
SELECT 'Granted db_ddladmin role' AS Status;
GO

-- Step 6: Grant EXECUTE permission (run stored procedures)
GRANT EXECUTE TO [mssql-mcp-server-v2];
SELECT 'Granted EXECUTE permission' AS Status;
GO

-- Step 7: Grant VIEW DEFINITION (view schemas and metadata)
GRANT VIEW DEFINITION TO [mssql-mcp-server-v2];
SELECT 'Granted VIEW DEFINITION permission' AS Status;
GO

-- Step 8: Grant VIEW DATABASE STATE (for DBA monitoring tools)
GRANT VIEW DATABASE STATE TO [mssql-mcp-server-v2];
SELECT 'Granted VIEW DATABASE STATE permission' AS Status;
GO

-- Step 9: Verify the user and permissions
SELECT '================================================================' AS Status;
SELECT 'VERIFICATION: User and Role Memberships' AS Status;
SELECT '================================================================' AS Status;

SELECT 
    dp.name AS UserName,
    dp.type_desc AS UserType,
    dp.authentication_type_desc AS AuthType,
    CONVERT(VARCHAR(MAX), dp.sid, 1) AS SID_Hex,
    ISNULL(r.name, 'No role') AS RoleName
FROM sys.database_principals dp
LEFT JOIN sys.database_role_members drm ON dp.principal_id = drm.member_principal_id
LEFT JOIN sys.database_principals r ON drm.role_principal_id = r.principal_id
WHERE dp.name = 'mssql-mcp-server-v2'
ORDER BY RoleName;

SELECT '' AS Spacer;
SELECT '================================================================' AS Status;
SELECT 'VERIFICATION: Direct Permissions' AS Status;
SELECT '================================================================' AS Status;

SELECT 
    dp.name AS UserName,
    perm.permission_name AS Permission,
    perm.state_desc AS State
FROM sys.database_permissions perm
INNER JOIN sys.database_principals dp ON perm.grantee_principal_id = dp.principal_id
WHERE dp.name = 'mssql-mcp-server-v2'
ORDER BY perm.permission_name;

SELECT '' AS Spacer;
SELECT '================================================================' AS Status;
SELECT 'SETUP COMPLETE!' AS Status;
SELECT 'The managed identity can now connect to SQL.' AS Status;
SELECT 'Container Object ID: b1ec1f0d-0083-4dcd-95f5-6162577c9f5a' AS Status;
SELECT '================================================================' AS Status;
GO
