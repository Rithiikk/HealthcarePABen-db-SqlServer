
USE HealthcarePABen;
GO

CREATE OR ALTER PROCEDURE dbo.usp_SearchPatients_BL09
(
    @MemberNumber NVARCHAR(100) = NULL,
    @FirstName    NVARCHAR(100) = NULL,
    @LastName     NVARCHAR(100) = NULL,
    @DOB          DATE = NULL,
    @Country      NVARCHAR(100) = NULL,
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

    -- Prevent empty searches
    IF (
        @MemberNumber IS NULL
        AND @FirstName IS NULL
        AND @LastName IS NULL
        AND @DOB IS NULL
        AND @Country IS NULL
        AND @City IS NULL
        AND @State IS NULL
        AND @ZipCode IS NULL
    )
    BEGIN
        THROW 50001, 'At least one search criteria is required.', 1;
    END;

    SELECT
        -- Patient Information
        P.PatientId,
        P.MemberId,
        P.FirstName,
        P.LastName,
        CONCAT(P.FirstName, N' ', P.LastName) AS PatientName,
        P.Dob,
        P.Country,
        P.City,
        P.State,
        P.ZipCode,

        -- Insurance Information
        I.InsuranceId,
        I.Client,
        I.ClientCode,
        I.GroupNumber,
        I.PlanCode,
        I.PlanType,
        I.ClientType,
        I.GroupType,
        I.Relation,
        I.EligibilityStatus,
        I.EligibilityEffectiveDate,
        I.EligibilityEndDate,
        I.Source,
        I.IsPrimaryCardholder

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
