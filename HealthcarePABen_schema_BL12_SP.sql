
USE HealthcarePABen;
GO

CREATE OR ALTER PROCEDURE dbo.usp_GetPatientSummary_BL12
(
    @MemberId NVARCHAR(100)
)
AS
BEGIN
    SET NOCOUNT ON;

    -- Normalize input
    SET @MemberId = NULLIF(LTRIM(RTRIM(@MemberId)), '');

    -- Validate input
    IF @MemberId IS NULL
    BEGIN
        THROW 50001, 'MemberId is required.', 1;
    END;

    SELECT
        -- 1. Patient Details
        P.PatientId,
        P.MemberId,
        CONCAT(P.FirstName, N' ', P.LastName) AS PatientName,
        P.Gender,

        -- 2. Plan Information
        I.InsuranceId,
        I.PersonNumber,
        I.ClientPlan AS PlanName,
        I.GroupNumber,
        I.PFFSStatus,
        I.EligibilityEffectiveDate,
        I.EligibilityEndDate,
        P.Dob,
        I.PBPId,
        I.Grandfathered,
        I.ERISA,
        I.GroupSize,
        I.Article,
        I.PlanRenewal AS PlanRenewalMonth,
        I.Client,
        I.SoldInState,
        I.LegalEntity,
        I.ClientType,
        I.PlanType,
        I.GroupType,
        I.Source,
        I.FormularyCoverageCode,
        I.AltMemberId,
        CAST(NULL AS NVARCHAR(200)) AS SPD,
        I.MbiHicn AS MedicareBeneficiaryId,
        I.SendToMemberPortal,
        I.Formulary,

        -- 3. Patient Demographic Details
        P.Address AS PatientAddress,
        P.Country AS PatientCountry,
        P.City AS PatientCity,
        P.State AS PatientState,
        P.ZipCode AS PatientZipCode,
        P.Email AS PatientEmail,
        P.MobileNumber AS PatientMobilePhone,
        P.HomePhone AS PatientHomePhone,
        P.WorkPhone AS PatientWorkPhone,
        P.Fax AS PatientFax,

        -- 4. Appointed Representative Information
        A.AorId,
        A.Name AS RepresentativeName,
        A.RepresentativeType,
        A.DateAppointed,
        A.RepresentativeFormReceived,
        A.Address AS RepresentativeAddress,
        A.AorSignDate,
        A.MemberSignDate,
        A.Email AS RepresentativeEmail,
        CAST(NULL AS NVARCHAR(40)) AS RepresentativeMobilePhone,
        CAST(NULL AS NVARCHAR(40)) AS RepresentativeHomePhone,

        -- 5. Member / Primary Cardholder Information
        P.MemberPrimaryCardholderName,
        I.IsPrimaryCardholder

    FROM dbo.Patient P

    LEFT JOIN dbo.Insurance I
        ON P.MemberId = I.MemberId

    LEFT JOIN dbo.Aor A
        ON P.MemberId = A.MemberId

    WHERE P.MemberId = @MemberId;

END;
GO
