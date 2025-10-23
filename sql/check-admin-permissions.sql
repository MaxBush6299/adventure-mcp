-- ================================================================
-- CHECK YOUR ADMIN PERMISSIONS
-- ================================================================
-- Run this script to verify if you have admin permissions
-- on the adventureworks database
-- ================================================================

-- Check 1: Who am I?
SELECT 
    SYSTEM_USER AS [My Login Name],
    USER_NAME() AS [My Database User Name],
    IS_SRVROLEMEMBER('sysadmin') AS [Am I Server Admin?],
    IS_MEMBER('db_owner') AS [Am I Database Owner?]
;

-- Check 2: What roles do I have?
SELECT 
    dp.name AS [My User Name],
    r.name AS [Role Name]
FROM sys.database_principals dp
LEFT JOIN sys.database_role_members drm ON dp.principal_id = drm.member_principal_id
LEFT JOIN sys.database_principals r ON drm.role_principal_id = r.principal_id
WHERE dp.name = USER_NAME()
ORDER BY r.name;

-- Check 3: What permissions do I have?
SELECT 
    USER_NAME() AS [My User Name],
    permission_name AS [Permission],
    state_desc AS [State]
FROM sys.database_permissions
WHERE grantee_principal_id = USER_ID()
ORDER BY permission_name;

-- Check 4: Can I create users?
SELECT 
    HAS_PERMS_BY_NAME(NULL, NULL, 'ALTER ANY USER') AS [Can Create Users?],
    HAS_PERMS_BY_NAME(NULL, NULL, 'GRANT') AS [Can Grant Permissions?],
    HAS_PERMS_BY_NAME(NULL, NULL, 'CONTROL') AS [Have CONTROL Permission?];

-- ================================================================
-- INTERPRETATION:
-- ================================================================
-- If you see:
--   - IS_MEMBER('db_owner') = 1, you're a database owner (GOOD!)
--   - Can Create Users = 1, you can create managed identity users
--   - Can Grant Permissions = 1, you can grant roles
--
-- If all these are 1, you can run the add-managed-identity script!
-- ================================================================
