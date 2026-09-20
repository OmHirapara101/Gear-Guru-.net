/* ============================================================================
   GearGuru - Script 02: Stored Procedures - Users, Authentication, Equipment
   ============================================================================ */
USE GearGuruDB;
GO

/* =============== USERS / AUTH =============== */

CREATE OR ALTER PROCEDURE dbo.sp_User_GetByEmail
    @Email NVARCHAR(150)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT UserId, FullName, Email, PasswordHash, Role, Phone, Department, Location, Bio,
           EmployeeCode, Specialization, TechStatus, IsActive, CreatedAt, LastLoginAt
    FROM dbo.Users
    WHERE Email = @Email;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_User_GetById
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT UserId, FullName, Email, PasswordHash, Role, Phone, Department, Location, Bio,
           EmployeeCode, Specialization, TechStatus, IsActive, CreatedAt, LastLoginAt
    FROM dbo.Users
    WHERE UserId = @UserId;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_User_UpdateLastLogin
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Users SET LastLoginAt = SYSUTCDATETIME() WHERE UserId = @UserId;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_User_GetAllByRole
    @Role NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT UserId, FullName, Email, Role, Phone, Department, Location, Bio,
           EmployeeCode, Specialization, TechStatus, IsActive, CreatedAt, LastLoginAt
    FROM dbo.Users
    WHERE Role = @Role AND IsActive = 1
    ORDER BY FullName;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_User_Insert
    @FullName NVARCHAR(120), @Email NVARCHAR(150), @PasswordHash NVARCHAR(200),
    @Role NVARCHAR(20), @Phone NVARCHAR(30) = NULL, @Department NVARCHAR(80) = NULL,
    @EmployeeCode NVARCHAR(20) = NULL, @Specialization NVARCHAR(120) = NULL,
    @TechStatus NVARCHAR(20) = NULL,
    @NewUserId INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.Users (FullName, Email, PasswordHash, Role, Phone, Department, EmployeeCode, Specialization, TechStatus)
    VALUES (@FullName, @Email, @PasswordHash, @Role, @Phone, @Department, @EmployeeCode, @Specialization, @TechStatus);
    SET @NewUserId = SCOPE_IDENTITY();
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_User_UpdateProfile
    @UserId INT, @FullName NVARCHAR(120), @Email NVARCHAR(150), @Phone NVARCHAR(30) = NULL,
    @Department NVARCHAR(80) = NULL, @Location NVARCHAR(120) = NULL, @Bio NVARCHAR(400) = NULL,
    @Specialization NVARCHAR(120) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Users
    SET FullName = @FullName, Email = @Email, Phone = @Phone, Department = @Department,
        Location = @Location, Bio = @Bio, Specialization = ISNULL(@Specialization, Specialization)
    WHERE UserId = @UserId;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_User_ChangePassword
    @UserId INT, @NewPasswordHash NVARCHAR(200)
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Users SET PasswordHash = @NewPasswordHash WHERE UserId = @UserId;
END
GO

/* =============== TECHNICIAN / TEAM specific views over Users =============== */

CREATE OR ALTER PROCEDURE dbo.sp_Team_GetAll
AS
BEGIN
    SET NOCOUNT ON;
    SELECT u.UserId, u.EmployeeCode, u.FullName, u.Role, u.Specialization, u.TechStatus,
           u.Email, u.Phone,
           (SELECT COUNT(*) FROM dbo.MaintenanceRequests r
             WHERE r.AssignedToUserId = u.UserId AND r.Status IN ('Assigned','In Progress') AND r.IsDeleted = 0) AS TasksActive
    FROM dbo.Users u
    WHERE u.Role = 'Technician' AND u.IsActive = 1
    ORDER BY u.FullName;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Team_UpdateStatus
    @UserId INT, @TechStatus NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Users SET TechStatus = @TechStatus WHERE UserId = @UserId AND Role = 'Technician';
END
GO

/* =============== EQUIPMENT =============== */

CREATE OR ALTER PROCEDURE dbo.sp_Equipment_GetAll
    @Search NVARCHAR(150) = NULL,
    @Category NVARCHAR(80) = NULL,
    @Status NVARCHAR(30) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT e.EquipmentId, e.EquipmentCode, e.Name, e.Category, e.Location, e.Status,
           e.SerialNumber, e.Manufacturer, e.Model, e.PurchaseDate, e.WarrantyExpiry,
           e.LastServiceDate, e.AssignedToUserId, u.FullName AS AssignedToName, e.Notes, e.CreatedAt
    FROM dbo.Equipment e
    LEFT JOIN dbo.Users u ON u.UserId = e.AssignedToUserId
    WHERE e.IsDeleted = 0
      AND (@Search IS NULL OR e.Name LIKE '%' + @Search + '%' OR e.EquipmentCode LIKE '%' + @Search + '%')
      AND (@Category IS NULL OR @Category = 'All' OR e.Category = @Category)
      AND (@Status IS NULL OR @Status = 'All' OR e.Status = @Status)
    ORDER BY e.EquipmentId DESC;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Equipment_GetById
    @EquipmentId INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT e.EquipmentId, e.EquipmentCode, e.Name, e.Category, e.Location, e.Status,
           e.SerialNumber, e.Manufacturer, e.Model, e.PurchaseDate, e.WarrantyExpiry,
           e.LastServiceDate, e.AssignedToUserId, u.FullName AS AssignedToName, e.Notes, e.CreatedAt
    FROM dbo.Equipment e
    LEFT JOIN dbo.Users u ON u.UserId = e.AssignedToUserId
    WHERE e.EquipmentId = @EquipmentId AND e.IsDeleted = 0;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Equipment_Insert
    @EquipmentCode NVARCHAR(20), @Name NVARCHAR(150), @Category NVARCHAR(80), @Location NVARCHAR(150),
    @Status NVARCHAR(30), @SerialNumber NVARCHAR(60) = NULL, @Manufacturer NVARCHAR(100) = NULL,
    @Model NVARCHAR(100) = NULL, @PurchaseDate DATE = NULL, @WarrantyExpiry DATE = NULL,
    @AssignedToUserId INT = NULL, @Notes NVARCHAR(1000) = NULL,
    @NewEquipmentId INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.Equipment (EquipmentCode, Name, Category, Location, Status, SerialNumber,
                                Manufacturer, Model, PurchaseDate, WarrantyExpiry, AssignedToUserId, Notes)
    VALUES (@EquipmentCode, @Name, @Category, @Location, @Status, @SerialNumber,
            @Manufacturer, @Model, @PurchaseDate, @WarrantyExpiry, @AssignedToUserId, @Notes);
    SET @NewEquipmentId = SCOPE_IDENTITY();
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Equipment_Update
    @EquipmentId INT, @Name NVARCHAR(150), @Category NVARCHAR(80), @Location NVARCHAR(150),
    @Status NVARCHAR(30), @SerialNumber NVARCHAR(60) = NULL, @Manufacturer NVARCHAR(100) = NULL,
    @Model NVARCHAR(100) = NULL, @PurchaseDate DATE = NULL, @WarrantyExpiry DATE = NULL,
    @AssignedToUserId INT = NULL, @Notes NVARCHAR(1000) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Equipment
    SET Name = @Name, Category = @Category, Location = @Location, Status = @Status,
        SerialNumber = @SerialNumber, Manufacturer = @Manufacturer, Model = @Model,
        PurchaseDate = @PurchaseDate, WarrantyExpiry = @WarrantyExpiry,
        AssignedToUserId = @AssignedToUserId, Notes = @Notes, UpdatedAt = SYSUTCDATETIME()
    WHERE EquipmentId = @EquipmentId;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Equipment_Delete
    @EquipmentId INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Equipment SET IsDeleted = 1 WHERE EquipmentId = @EquipmentId;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Equipment_UpdateServiceDate
    @EquipmentId INT, @LastServiceDate DATE
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Equipment SET LastServiceDate = @LastServiceDate WHERE EquipmentId = @EquipmentId;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Equipment_NextCode
    @NextCode NVARCHAR(20) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaxNum INT;
    SELECT @MaxNum = ISNULL(MAX(CAST(SUBSTRING(EquipmentCode, 4, 10) AS INT)), 0) FROM dbo.Equipment;
    SET @NextCode = 'EQ-' + RIGHT('000' + CAST(@MaxNum + 1 AS VARCHAR(10)), 3);
END
GO

PRINT 'Users / Equipment stored procedures created.';
GO
