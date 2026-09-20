/* ============================================================================
   GearGuru - Script 06: Adds sp_Timeline_GetByUser (incremental upgrade)
   ----------------------------------------------------------------------------
   Run this once against an existing GearGuruDB if you already ran scripts
   01-05 previously. It only adds one new stored procedure used by the
   "Activity" tab on each user's Profile page - it does not touch any table
   or existing data. Safe to run multiple times (CREATE OR ALTER).
   ============================================================================ */
USE GearGuruDB;
GO

CREATE OR ALTER PROCEDURE dbo.sp_Timeline_GetByUser
    @ByUserId INT, @TopN INT = 20
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP (@TopN) t.TimelineId, t.RequestId, r.RequestCode, t.Action, t.ByUserId, u.FullName AS ByUserName, t.Note, t.CreatedAt
    FROM dbo.RequestTimeline t
    JOIN dbo.Users u ON u.UserId = t.ByUserId
    JOIN dbo.MaintenanceRequests r ON r.RequestId = t.RequestId
    WHERE t.ByUserId = @ByUserId
    ORDER BY t.CreatedAt DESC;
END
GO

PRINT 'sp_Timeline_GetByUser added.';
GO
