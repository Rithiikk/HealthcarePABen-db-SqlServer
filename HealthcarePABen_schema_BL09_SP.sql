
USE HealthcarePABen;
GO

CREATE OR ALTER PROCEDURE dbo.usp_SearchPatients_BL09
(
    @MemberNumber NVARCHAR(100) = NULL,
    @FirstName    NVARCHAR(100) = NULL,
    @LastName     NVARCHAR(100) = NULL,
    @DOB          DATE = NULL,
    @Country      NVARCHAR(100) = N'USA',
    @City         NVARCHAR(100) = NULL,
    @State        NVARCHAR(100) = NULL,
    @ZipCode      NVARCHAR(20) = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    -- Normalize blank input values
    SET @MemberNumber = NULLIF(LTRIM(RTRIM(@MemberNumber)), '');
    SET @FirstName    = NULLIF(LTRIM(RTRIM(@FirstName)), '');
    SET @LastName     = NULLIF(LTRIM(RTRIM(@LastName)), '');
    SET @Country      = NULLIF(LTRIM(RTRIM(@Country)), '');
    SET @City         = NULLIF(LTRIM(RTRIM(@City)), '');
    SET @State        = NULLIF(LTRIM(RTRIM(@State)), '');
    SET @ZipCode      = NULLIF(LTRIM(RTRIM(@ZipCode)), '');

    SELECT
        P.PatientId,
        I.InsuranceId,
        P.MemberId,
        CONCAT(P.FirstName, N' ', P.LastName) AS PatientName,
        P.FirstName,
        P.LastName,
        P.Dob,
        I.IsPrimaryCardholder,
        I.Relation,
        I.Client,
        I.ClientCode,
        I.PlanCode,
        I.GroupNumber,
        I.GroupType,
        I.PlanType,
        I.Source,
        I.EligibilityStatus,
        I.EligibilityEffectiveDate,
        I.EligibilityEndDate
    FROM dbo.Patient P
    LEFT JOIN dbo.Insurance I
        ON P.MemberId = I.MemberId
    WHERE
        (@MemberNumber IS NULL
            OR P.MemberId = @MemberNumber)
        AND (@FirstName IS NULL
            OR P.FirstName LIKE N'%' + @FirstName + N'%')
        AND (@LastName IS NULL
            OR P.LastName LIKE N'%' + @LastName + N'%')
        AND (@DOB IS NULL
            OR P.Dob = @DOB)
        AND (@Country IS NULL
            OR P.Country = @Country)
        AND (@City IS NULL
            OR P.City LIKE N'%' + @City + N'%')
        AND (@State IS NULL
            OR P.State LIKE N'%' + @State + N'%')
        AND (@ZipCode IS NULL
            OR P.ZipCode LIKE N'%' + @ZipCode + N'%')
    ORDER BY
        P.FirstName,
        P.LastName,
        I.InsuranceId;
END;
GO
