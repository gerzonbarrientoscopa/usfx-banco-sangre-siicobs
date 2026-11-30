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
GRANT SELECT, INSERT, UPDATE, DELETE
    ON SCHEMA::[dbo] TO [rol_backend_siicobs];
GO
