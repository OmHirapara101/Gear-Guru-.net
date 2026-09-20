/* ============================================================================
   GearGuru - Equipment Maintenance & Asset Management System
   Script 01: Database creation and table schema
   Target   : Microsoft SQL Server 2019
   ============================================================================ */

IF DB_ID('GearGuruDB') IS NOT NULL
BEGIN
    ALTER DATABASE GearGuruDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE GearGuruDB;
END
GO

CREATE DATABASE GearGuruDB;
GO

USE GearGuruDB;
GO

/* ----------------------------------------------------------------------------
   Users  -- Admin / Technician / User (End Requester) accounts
   ---------------------------------------------------------------------------- */
CREATE TABLE dbo.Users
(
    UserId            INT             IDENTITY(1,1)   NOT NULL,
    FullName          NVARCHAR(120)   NOT NULL,
    Email             NVARCHAR(150)   NOT NULL,
    PasswordHash      NVARCHAR(200)   NOT NULL,      -- BCrypt hash
    Role              NVARCHAR(20)    NOT NULL,      -- Admin | Technician | User
    Phone             NVARCHAR(30)    NULL,
    Department         NVARCHAR(80)   NULL,
    Location          NVARCHAR(120)   NULL,
    Bio               NVARCHAR(400)   NULL,
    EmployeeCode      NVARCHAR(20)    NULL,          -- e.g. T001, EMP-ADM-001
    Specialization    NVARCHAR(120)   NULL,          -- technicians only
    TechStatus        NVARCHAR(20)    NULL,          -- Available | On Task | Off Duty
    IsActive          BIT             NOT NULL        CONSTRAINT DF_Users_IsActive DEFAULT (1),
    CreatedAt         DATETIME2       NOT NULL        CONSTRAINT DF_Users_CreatedAt DEFAULT (SYSUTCDATETIME()),
    LastLoginAt       DATETIME2       NULL,
    CONSTRAINT PK_Users PRIMARY KEY CLUSTERED (UserId),
    CONSTRAINT UQ_Users_Email UNIQUE (Email),
    CONSTRAINT CK_Users_Role CHECK (Role IN ('Admin','Technician','User'))
);
GO

/* ----------------------------------------------------------------------------
   Equipment (Assets)
   ---------------------------------------------------------------------------- */
CREATE TABLE dbo.Equipment
(
    EquipmentId       INT             IDENTITY(1,1)   NOT NULL,
    EquipmentCode     NVARCHAR(20)    NOT NULL,       -- EQ-001
    Name              NVARCHAR(150)   NOT NULL,
    Category          NVARCHAR(80)    NOT NULL,
    Location          NVARCHAR(150)   NOT NULL,
    Status            NVARCHAR(30)    NOT NULL        CONSTRAINT DF_Equipment_Status DEFAULT ('Active'),
    SerialNumber      NVARCHAR(60)    NULL,
    Manufacturer      NVARCHAR(100)   NULL,
    Model             NVARCHAR(100)   NULL,
    PurchaseDate      DATE            NULL,
    WarrantyExpiry    DATE            NULL,
    LastServiceDate   DATE            NULL,
    AssignedToUserId  INT             NULL,
    Notes             NVARCHAR(1000)  NULL,
    CreatedAt         DATETIME2       NOT NULL        CONSTRAINT DF_Equipment_CreatedAt DEFAULT (SYSUTCDATETIME()),
    UpdatedAt         DATETIME2       NULL,
    IsDeleted         BIT             NOT NULL        CONSTRAINT DF_Equipment_IsDeleted DEFAULT (0),
    CONSTRAINT PK_Equipment PRIMARY KEY CLUSTERED (EquipmentId),
    CONSTRAINT UQ_Equipment_Code UNIQUE (EquipmentCode),
    CONSTRAINT CK_Equipment_Status CHECK (Status IN ('Active','Under Maintenance','Inactive')),
    CONSTRAINT FK_Equipment_AssignedTo FOREIGN KEY (AssignedToUserId) REFERENCES dbo.Users(UserId)
);
GO

/* ----------------------------------------------------------------------------
   MaintenanceRequests
   ---------------------------------------------------------------------------- */
CREATE TABLE dbo.MaintenanceRequests
(
    RequestId         INT             IDENTITY(1,1)   NOT NULL,
    RequestCode       NVARCHAR(20)    NOT NULL,       -- MR-2026-001
    Title             NVARCHAR(200)   NOT NULL,
    EquipmentId       INT             NOT NULL,
    Location          NVARCHAR(150)   NULL,
    Priority          NVARCHAR(20)    NOT NULL        CONSTRAINT DF_Requests_Priority DEFAULT ('Medium'),
    Status            NVARCHAR(20)    NOT NULL        CONSTRAINT DF_Requests_Status DEFAULT ('Pending'),
    Description       NVARCHAR(2000)  NULL,
    SubmittedByUserId INT             NOT NULL,
    AssignedToUserId  INT             NULL,
    CreatedAt         DATETIME2       NOT NULL        CONSTRAINT DF_Requests_CreatedAt DEFAULT (SYSUTCDATETIME()),
    UpdatedAt         DATETIME2       NOT NULL        CONSTRAINT DF_Requests_UpdatedAt DEFAULT (SYSUTCDATETIME()),
    ResolvedAt        DATETIME2       NULL,
    IsDeleted         BIT             NOT NULL        CONSTRAINT DF_Requests_IsDeleted DEFAULT (0),
    CONSTRAINT PK_MaintenanceRequests PRIMARY KEY CLUSTERED (RequestId),
    CONSTRAINT UQ_Requests_Code UNIQUE (RequestCode),
    CONSTRAINT CK_Requests_Priority CHECK (Priority IN ('Low','Medium','High','Critical')),
    CONSTRAINT CK_Requests_Status CHECK (Status IN ('Pending','Assigned','In Progress','Completed','Rejected')),
    CONSTRAINT FK_Requests_Equipment FOREIGN KEY (EquipmentId) REFERENCES dbo.Equipment(EquipmentId),
    CONSTRAINT FK_Requests_SubmittedBy FOREIGN KEY (SubmittedByUserId) REFERENCES dbo.Users(UserId),
    CONSTRAINT FK_Requests_AssignedTo FOREIGN KEY (AssignedToUserId) REFERENCES dbo.Users(UserId)
);
GO

/* ----------------------------------------------------------------------------
   RequestTimeline -- audit trail / activity feed per request
   ---------------------------------------------------------------------------- */
CREATE TABLE dbo.RequestTimeline
(
    TimelineId        INT             IDENTITY(1,1)   NOT NULL,
    RequestId         INT             NOT NULL,
    Action            NVARCHAR(200)   NOT NULL,        -- e.g. 'Status updated to In Progress'
    ByUserId          INT             NOT NULL,
    Note              NVARCHAR(1000)  NULL,
    CreatedAt         DATETIME2       NOT NULL        CONSTRAINT DF_Timeline_CreatedAt DEFAULT (SYSUTCDATETIME()),
    CONSTRAINT PK_RequestTimeline PRIMARY KEY CLUSTERED (TimelineId),
    CONSTRAINT FK_Timeline_Request FOREIGN KEY (RequestId) REFERENCES dbo.MaintenanceRequests(RequestId),
    CONSTRAINT FK_Timeline_ByUser FOREIGN KEY (ByUserId) REFERENCES dbo.Users(UserId)
);
GO

/* ----------------------------------------------------------------------------
   RequestComments
   ---------------------------------------------------------------------------- */
CREATE TABLE dbo.RequestComments
(
    CommentId         INT             IDENTITY(1,1)   NOT NULL,
    RequestId         INT             NOT NULL,
    UserId            INT             NOT NULL,
    CommentText       NVARCHAR(1000)  NOT NULL,
    CreatedAt         DATETIME2       NOT NULL        CONSTRAINT DF_Comments_CreatedAt DEFAULT (SYSUTCDATETIME()),
    CONSTRAINT PK_RequestComments PRIMARY KEY CLUSTERED (CommentId),
    CONSTRAINT FK_Comments_Request FOREIGN KEY (RequestId) REFERENCES dbo.MaintenanceRequests(RequestId),
    CONSTRAINT FK_Comments_User FOREIGN KEY (UserId) REFERENCES dbo.Users(UserId)
);
GO

/* ----------------------------------------------------------------------------
   Attachments -- files linked to a maintenance request
   ---------------------------------------------------------------------------- */
CREATE TABLE dbo.Attachments
(
    AttachmentId      INT             IDENTITY(1,1)   NOT NULL,
    RequestId         INT             NOT NULL,
    FileName          NVARCHAR(260)   NOT NULL,
    FileType          NVARCHAR(20)    NOT NULL,        -- PDF | Image | Excel | File
    FileSizeKB        INT             NOT NULL,
    FilePath          NVARCHAR(400)   NOT NULL,
    UploadedByUserId  INT             NOT NULL,
    UploadedAt        DATETIME2       NOT NULL        CONSTRAINT DF_Attachments_UploadedAt DEFAULT (SYSUTCDATETIME()),
    CONSTRAINT PK_Attachments PRIMARY KEY CLUSTERED (AttachmentId),
    CONSTRAINT FK_Attachments_Request FOREIGN KEY (RequestId) REFERENCES dbo.MaintenanceRequests(RequestId),
    CONSTRAINT FK_Attachments_User FOREIGN KEY (UploadedByUserId) REFERENCES dbo.Users(UserId)
);
GO

/* ----------------------------------------------------------------------------
   CalendarEvents -- scheduled / preventive maintenance & request due dates
   ---------------------------------------------------------------------------- */
CREATE TABLE dbo.CalendarEvents
(
    EventId           INT             IDENTITY(1,1)   NOT NULL,
    EventCode         NVARCHAR(20)    NOT NULL,        -- PM-001 or MR-2026-001
    Title             NVARCHAR(200)   NOT NULL,
    EventDate         DATE            NOT NULL,
    RequestId         INT             NULL,
    AssignedToUserId  INT             NULL,
    Priority          NVARCHAR(20)    NOT NULL        CONSTRAINT DF_CalendarEvents_Priority DEFAULT ('Medium'),
    EventType         NVARCHAR(30)    NOT NULL        CONSTRAINT DF_CalendarEvents_Type DEFAULT ('Maintenance'),
    CreatedAt         DATETIME2       NOT NULL        CONSTRAINT DF_CalendarEvents_CreatedAt DEFAULT (SYSUTCDATETIME()),
    CONSTRAINT PK_CalendarEvents PRIMARY KEY CLUSTERED (EventId),
    CONSTRAINT FK_CalendarEvents_Request FOREIGN KEY (RequestId) REFERENCES dbo.MaintenanceRequests(RequestId),
    CONSTRAINT FK_CalendarEvents_AssignedTo FOREIGN KEY (AssignedToUserId) REFERENCES dbo.Users(UserId)
);
GO

/* ----------------------------------------------------------------------------
   Notifications
   ---------------------------------------------------------------------------- */
CREATE TABLE dbo.Notifications
(
    NotificationId    INT             IDENTITY(1,1)   NOT NULL,
    UserId            INT             NOT NULL,
    Message           NVARCHAR(300)   NOT NULL,
    IsRead            BIT             NOT NULL        CONSTRAINT DF_Notifications_IsRead DEFAULT (0),
    CreatedAt         DATETIME2       NOT NULL        CONSTRAINT DF_Notifications_CreatedAt DEFAULT (SYSUTCDATETIME()),
    CONSTRAINT PK_Notifications PRIMARY KEY CLUSTERED (NotificationId),
    CONSTRAINT FK_Notifications_User FOREIGN KEY (UserId) REFERENCES dbo.Users(UserId)
);
GO

/* ----------------------------------------------------------------------------
   SystemSettings -- key/value store for org + SLA + notification preferences
   ---------------------------------------------------------------------------- */
CREATE TABLE dbo.SystemSettings
(
    SettingKey        NVARCHAR(80)    NOT NULL,
    SettingValue      NVARCHAR(400)   NULL,
    CONSTRAINT PK_SystemSettings PRIMARY KEY CLUSTERED (SettingKey)
);
GO

/* ----------------------------------------------------------------------------
   Indexes to support common filters
   ---------------------------------------------------------------------------- */
CREATE INDEX IX_Equipment_Status        ON dbo.Equipment(Status)              WHERE IsDeleted = 0;
CREATE INDEX IX_Equipment_Category      ON dbo.Equipment(Category)            WHERE IsDeleted = 0;
CREATE INDEX IX_Requests_Status         ON dbo.MaintenanceRequests(Status)    WHERE IsDeleted = 0;
CREATE INDEX IX_Requests_Priority       ON dbo.MaintenanceRequests(Priority)  WHERE IsDeleted = 0;
CREATE INDEX IX_Requests_AssignedTo     ON dbo.MaintenanceRequests(AssignedToUserId);
CREATE INDEX IX_Requests_SubmittedBy    ON dbo.MaintenanceRequests(SubmittedByUserId);
CREATE INDEX IX_Timeline_RequestId      ON dbo.RequestTimeline(RequestId);
CREATE INDEX IX_Comments_RequestId      ON dbo.RequestComments(RequestId);
CREATE INDEX IX_Attachments_RequestId   ON dbo.Attachments(RequestId);
CREATE INDEX IX_CalendarEvents_Date     ON dbo.CalendarEvents(EventDate);
GO

PRINT 'GearGuruDB schema created successfully.';
GO
