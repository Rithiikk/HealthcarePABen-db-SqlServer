
USE HealthcarePABen;
GO

CREATE OR ALTER PROCEDURE dbo.usp_GetPatientSearchResults_BL10
(
    @MemberId     NVARCHAR(100) = NULL,
    @FirstName    NVARCHAR(100) = NULL,
    @LastName     NVARCHAR(100) = NULL,
    @DOB          DATE = NULL,
    @Country      NVARCHAR(100) = N'USA',
    @City         NVARCHAR(100) = NULL,
    @State        NVARCHAR(100) = NULL,
    @ZipCode      NVARCHAR(20) = NULL,
    @PageNumber   INT = 1,
    @PageSize     INT = 2
)
AS
BEGIN
    SET NOCOUNT ON;

    -- Validate pagination
    IF @PageNumber < 1
    BEGIN
        THROW 50001, 'Page number must be greater than or equal to 1.', 1;
    END;

    IF @PageSize < 1 OR @PageSize > 100
    BEGIN
        THROW 50002, 'Page size must be between 1 and 100.', 1;
    END;

    -- Normalize blank input values
    SET @MemberId  = NULLIF(LTRIM(RTRIM(@MemberId)), '');
    SET @FirstName = NULLIF(LTRIM(RTRIM(@FirstName)), '');
    SET @LastName  = NULLIF(LTRIM(RTRIM(@LastName)), '');
    SET @Country   = NULLIF(LTRIM(RTRIM(@Country)), '');
    SET @City      = NULLIF(LTRIM(RTRIM(@City)), '');
    SET @State     = NULLIF(LTRIM(RTRIM(@State)), '');
    SET @ZipCode   = NULLIF(LTRIM(RTRIM(@ZipCode)), '');

    -- Filter matching patients and assign row numbers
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
        I.EligibilityEndDate,
        ROW_NUMBER() OVER
        (
            ORDER BY
                P.FirstName,
                P.LastName,
                I.InsuranceId
        ) AS RowNum
    INTO #FilteredResults
    FROM dbo.Patient P
    LEFT JOIN dbo.Insurance I
        ON P.MemberId = I.MemberId
    WHERE
        (@MemberId IS NULL
            OR P.MemberId = @MemberId)
        AND (@FirstName IS NULL
            OR P.FirstName LIKE N'%' + @FirstName + N'%')
        AND (@LastName IS NULL
            OR P.LastName LIKE N'%' + @LastName + N'%')
        AND (@DOB IS NULL
            OR CAST(P.Dob AS DATE) = @DOB)
        AND (@Country IS NULL
            OR P.Country = @Country)
        AND (@City IS NULL
            OR P.City LIKE N'%' + @City + N'%')
        AND (@State IS NULL
            OR P.State LIKE N'%' + @State + N'%')
        AND (@ZipCode IS NULL
            OR P.ZipCode LIKE N'%' + @ZipCode + N'%');

    -- Result set 1: Paginated patient results
    SELECT
        PatientId,
        InsuranceId,
        MemberId,
        PatientName,
        FirstName,
        LastName,
        Dob,
        IsPrimaryCardholder,
        Relation,
        Client,
        ClientCode,
        PlanCode,
        GroupNumber,
        GroupType,
        PlanType,
        Source,
        EligibilityStatus,
        EligibilityEffectiveDate,
        EligibilityEndDate
    FROM #FilteredResults
    WHERE RowNum BETWEEN
        ((@PageNumber - 1) * @PageSize + 1)
        AND (@PageNumber * @PageSize)
    ORDER BY RowNum;

    -- Result set 2: Pagination metadata
    SELECT
        COUNT(*) AS TotalRecords,
        @PageNumber AS CurrentPage,
        @PageSize AS PageSize,
        CASE
            WHEN COUNT(*) = 0 THEN 0
            ELSE CEILING(
                COUNT(*) * 1.0 / @PageSize
            )
        END AS TotalPages
    FROM #FilteredResults;

    DROP TABLE #FilteredResults;
END;
GO
