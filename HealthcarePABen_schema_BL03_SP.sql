-- =========================================================================
-- Ticket: BL-03 | Home - See the signed-in home page (FR-02)
-- Database: HealthcarePABen
-- Description: Returns the signed-in user's welcome info, assigned role,
--              and last login timestamp converted to Eastern Time (ET).
-- =========================================================================
USE HealthcarePABen;
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_BL03_GetHomeSessionInfo
    @LoginId NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        a.AdminId,
        a.LoginId,
        a.MemberId,
        a.Username,
        a.Email,
        ISNULL(a.Role, 'User') AS AssignedRole,
        a.IsActive,
        -- Raw UTC timestamp
        a.LastLoginAt AS LastLoginAtUtc,
        -- Converted to Eastern Time (ET)
        CAST(
            (a.LastLoginAt AT TIME ZONE 'UTC') AT TIME ZONE 'Eastern Standard Time'
            AS DATETIME2(7)
        ) AS LastLoginAtET,
        -- Formatted ET display string (e.g., 10/13/2026 04:04:23)
        FORMAT(
            (a.LastLoginAt AT TIME ZONE 'UTC') AT TIME ZONE 'Eastern Standard Time',
            'MM/dd/yyyy HH:mm:ss'
        ) AS LastLoginDisplayET,
        'All Timestamps in ET' AS TimezoneLabel
    FROM dbo.Admin AS a
    WHERE a.LoginId = @LoginId
      AND a.IsActive = 1;
END;
GO
