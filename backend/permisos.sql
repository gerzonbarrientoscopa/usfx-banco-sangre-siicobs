/*
  Login de mínimo privilegio para el backend SIICOBS.

  Ejecutar con una cuenta administradora de SQL Server.
  Si la base tiene otro nombre, cambiar [siicobs] para que coincida con DB_NAME.
  La contraseña aleatoria solo se muestra al crear el login. Guardarla fuera
  del repositorio y configurarla como DB_PASSWORD en el entorno del backend.
  Si el login ya existe, este script no cambia ni revela su contraseña.
*/
USE [master];
GO

IF SUSER_ID(N'usrweb_siicobs') IS NULL
BEGIN
    DECLARE @web_password nvarchar(28);
    DECLARE @create_login_sql nvarchar(max);

    -- 24 caracteres hexadecimales aleatorios más los cuatro grupos de complejidad.
    SET @web_password = N'A7z!' +
        CONVERT(nvarchar(24), CONVERT(varchar(24), CRYPT_GEN_RANDOM(12), 2));

    SET @create_login_sql =
        N'CREATE LOGIN [usrweb_siicobs] WITH PASSWORD = ' +
        QUOTENAME(@web_password, '''') +
        N', CHECK_POLICY = ON, CHECK_EXPIRATION = OFF;';
    EXEC sys.sp_executesql @create_login_sql;

    SELECT N'usrweb_siicobs' AS SQLSERVER_USER,
           @web_password AS SQLSERVER_PASSWORD;
END
ELSE
BEGIN
    PRINT N'El login usrweb_siicobs ya existe; no se cambió ni se mostró su contraseña.';
END
GO

GRANT CONNECT SQL TO [usrweb_siicobs];
GO

USE [siicobs];
GO

IF DATABASE_PRINCIPAL_ID(N'rol_backend_siicobs') IS NULL
    CREATE ROLE [rol_backend_siicobs] AUTHORIZATION [dbo];
GO

IF DATABASE_PRINCIPAL_ID(N'usrweb_siicobs') IS NULL
    CREATE USER [usrweb_siicobs] FOR LOGIN [usrweb_siicobs];
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.database_role_members AS drm
    INNER JOIN sys.database_principals AS role_principal
        ON role_principal.principal_id = drm.role_principal_id
    INNER JOIN sys.database_principals AS user_principal
        ON user_principal.principal_id = drm.member_principal_id
    WHERE role_principal.name = N'rol_backend_siicobs'
      AND user_principal.name = N'usrweb_siicobs'
)
    ALTER ROLE [rol_backend_siicobs] ADD MEMBER [usrweb_siicobs];
GO

GRANT CONNECT TO [rol_backend_siicobs];
GO

/*
  El backend usa tablas del esquema dbo. Se conceden permisos por tabla
  para que las tablas futuras no reciban permisos automáticamente.
  DELETE se concede por separado solo donde hay una operación que lo requiere.
*/
REVOKE SELECT, INSERT, UPDATE, DELETE
    ON SCHEMA::[dbo] FROM [rol_backend_siicobs];
GO

GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[auth_group] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[auth_group_permissions] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[auth_permission] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[auth_user] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[auth_user_groups] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[auth_user_user_permissions] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[authtoken_token] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[django_admin_log] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[django_content_type] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[django_session] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[donations_donation] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[donations_exam] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[donations_physicalanalysis] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[donations_rejected] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[donors_donor] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[donors_donorhistory] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[distributions_distribution] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[distributions_distributionitemfragmentation] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[distributions_distributionitemfragmentationrefunded] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[extractions_adversereaction] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[extractions_adversereaction_type] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[extractions_extraction] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[extractions_selfexclusion] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[extractions_typeadversereaction] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[extractions_typeanticoagulant] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[fragmentations_discard] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[fragmentations_fragmentation] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[fragmentations_itemfragmentation] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[fragmentations_release] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[fragmentations_releaserequest] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[fragmentations_releasetypehemocomponent] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[fragmentations_typeirregularantibody] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[insurance_typepatient] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[laboratories_immunohematology] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[laboratories_immunoserology] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[laboratories_serologyprotocol] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[packages_package] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[packages_typediscard] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[packages_typehemocomponent] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[promotions_event] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[provisions_provision] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[refreshments_extractionrefreshment] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[refreshments_menu] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[settings_place] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[settings_reason] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[settings_settingphisical] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[sieves_clinicalhistoryanswer] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[sieves_clinicalhistoryquestion] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[users_employee] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[users_institution] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[users_medical] TO [rol_backend_siicobs];
GRANT SELECT, INSERT, UPDATE ON OBJECT::[dbo].[users_patient] TO [rol_backend_siicobs];
GO

/*
  Borrados usados por operaciones normales del backend:
  - tokens/sesiones al cerrar sesión;
  - componentes reemplazados al editar fraccionamiento, distribución o solicitud;
  - unión de donantes;
  - vínculos de grupos/permisos y reacciones adversas editados en administración;
  - eliminaciones explícitas ofrecidas por la API.
*/
GRANT DELETE ON OBJECT::[dbo].[auth_group_permissions] TO [rol_backend_siicobs];
GRANT DELETE ON OBJECT::[dbo].[auth_user_groups] TO [rol_backend_siicobs];
GRANT DELETE ON OBJECT::[dbo].[auth_user_user_permissions] TO [rol_backend_siicobs];
GRANT DELETE ON OBJECT::[dbo].[authtoken_token] TO [rol_backend_siicobs];
GRANT DELETE ON OBJECT::[dbo].[django_session] TO [rol_backend_siicobs];
GRANT DELETE ON OBJECT::[dbo].[distributions_distributionitemfragmentation] TO [rol_backend_siicobs];
GRANT DELETE ON OBJECT::[dbo].[donations_rejected] TO [rol_backend_siicobs];
GRANT DELETE ON OBJECT::[dbo].[donors_donor] TO [rol_backend_siicobs];
GRANT DELETE ON OBJECT::[dbo].[extractions_adversereaction_type] TO [rol_backend_siicobs];
GRANT DELETE ON OBJECT::[dbo].[fragmentations_discard] TO [rol_backend_siicobs];
GRANT DELETE ON OBJECT::[dbo].[fragmentations_itemfragmentation] TO [rol_backend_siicobs];
GRANT DELETE ON OBJECT::[dbo].[fragmentations_release] TO [rol_backend_siicobs];
GRANT DELETE ON OBJECT::[dbo].[fragmentations_releasetypehemocomponent] TO [rol_backend_siicobs];
GRANT DELETE ON OBJECT::[dbo].[laboratories_serologyprotocol] TO [rol_backend_siicobs];
GRANT DELETE ON OBJECT::[dbo].[promotions_event] TO [rol_backend_siicobs];
GRANT DELETE ON OBJECT::[dbo].[refreshments_extractionrefreshment] TO [rol_backend_siicobs];
GRANT DELETE ON OBJECT::[dbo].[users_institution] TO [rol_backend_siicobs];
GO

/*
  DELETE no se concede a auth_user ni users_employee. El backend no tiene
  una operación normal para borrar cuentas; sus relaciones en cascada deben
  tratarse como una operación administrativa independiente.
*/
GO
