
-- ============================================================
-- HealthcarePABen
-- Complete Database Creation Script
-- Tables + Updated Patient/Insurance Mock Data
-- SQL Server
-- ============================================================

USE master;
GO

IF DB_ID(N'HealthcarePABen') IS NOT NULL
BEGIN
    THROW 50001,
    'HealthcarePABen already exists. Script stopped.',
    1;
END;
GO

CREATE DATABASE HealthcarePABen;
GO

USE HealthcarePABen;
GO

SET QUOTED_IDENTIFIER ON;
GO

-- ============================================================
-- 1. ADMIN TABLE
-- ============================================================

CREATE TABLE dbo.Admin
(
    AdminId INT IDENTITY(1,1) PRIMARY KEY,
    LoginId NVARCHAR(100) NOT NULL UNIQUE,
    MemberId NVARCHAR(100) NOT NULL UNIQUE,
    Username NVARCHAR(100) NOT NULL,
    Email NVARCHAR(150) NOT NULL UNIQUE,
    PasswordHash NVARCHAR(500) NOT NULL,
    Role NVARCHAR(50),
    IsActive BIT NOT NULL,
    FailedLoginAttempts INT NOT NULL,
    LockoutUntil DATETIME2(7),
    AccessTokenVersion INT NOT NULL,
    RefreshTokenHash NVARCHAR(500),
    RefreshTokenExpiry DATETIME2(7),
    OtpHash NVARCHAR(500),
    OtpExpiry DATETIME2(7),
    ResetTokenHash NVARCHAR(500),
    ResetTokenExpiry DATETIME2(7),
    LastLoginAt DATETIME2(7),
    CreatedAt DATETIME2(7) NOT NULL,
    UpdatedAt DATETIME2(7),
    OtpRequestCount INT NOT NULL,
    OtpBlockedUntil DATETIME2(7),
    OtpFailedAttempts INT NOT NULL,
    OtpVerificationBlocked BIT NOT NULL
);
GO

-- ============================================================
-- 2. PATIENT TABLE
-- ============================================================

CREATE TABLE dbo.Patient
(
    PatientId INT IDENTITY(1,1) PRIMARY KEY,
    MemberId NVARCHAR(100) NOT NULL UNIQUE,
    FirstName NVARCHAR(100) NOT NULL,
    LastName NVARCHAR(100) NOT NULL,
    Dob DATE,
    Gender VARCHAR(50),
    Address NVARCHAR(100),
    Country NVARCHAR(100),
    City NVARCHAR(100),
    State NVARCHAR(100),
    ZipCode NVARCHAR(20),
    DateOfService DATE,
    MobileNumber NVARCHAR(20),
    Email VARCHAR(100),

    -- Additional Patient Fields
    HomePhone NVARCHAR(40) NULL,
    WorkPhone NVARCHAR(40) NULL,
    Fax NVARCHAR(40) NULL,
    MemberSignatureDate DATE NULL,
    MemberPrimaryCardholderName NVARCHAR(400) NULL
);
GO

-- ============================================================
-- 3. AOR TABLE
-- ============================================================

CREATE TABLE dbo.Aor
(
    AorId NVARCHAR(100) PRIMARY KEY,
    MemberId NVARCHAR(100) NOT NULL,
    Name NVARCHAR(200) NOT NULL,
    RepresentativeType NVARCHAR(100),
    DateAppointed DATE,
    RepresentativeFormReceived NVARCHAR(200),
    Address NVARCHAR(500),
    AorSignDate DATE,
    MemberSignDate DATE,
    Email NVARCHAR(150),

    CONSTRAINT FK_Aor_Patient
        FOREIGN KEY (MemberId)
        REFERENCES dbo.Patient(MemberId)
);
GO

-- ============================================================
-- 4. INSURANCE TABLE
-- ============================================================

CREATE TABLE dbo.Insurance
(
    InsuranceId NVARCHAR(100) PRIMARY KEY,
    InsuranceCode VARCHAR(100) UNIQUE,
    MemberId NVARCHAR(100) NOT NULL,
    RelationalCode INT,
    Client NVARCHAR(150),
    ClientType VARCHAR(100),
    ClientCode NVARCHAR(50),
    GroupNumber NVARCHAR(100),
    ClientPlan NVARCHAR(100),
    Relation NVARCHAR(50),
    PlanCode NVARCHAR(100),
    PlanType VARCHAR(100),
    PlanRenewal VARCHAR(100),
    EligibilityEffectiveDate DATE,
    EligibilityStatus NVARCHAR(50),
    EligibilityStartDate DATE,
    EligibilityEndDate DATE,
    Source NVARCHAR(255),
    CmsNumber NVARCHAR(30),
    MmisNumber NVARCHAR(30),
    FormularyCoverageCode NVARCHAR(30),
    CmsContactNumber NVARCHAR(30),
    MbiHicn NVARCHAR(100),
    IsPrimaryCardholder BIT NULL,
    GroupType NVARCHAR(100) NULL,

    -- Additional Insurance Fields
    AltMemberId NVARCHAR(200) NULL,
    Article NVARCHAR(200) NULL,
    ERISA BIT NULL,
    Formulary NVARCHAR(200) NULL,
    Grandfathered BIT NULL,
    GroupSize INT NULL,
    LegalEntity NVARCHAR(300) NULL,
    PBPId NVARCHAR(100) NULL,
    PersonNumber NVARCHAR(100) NULL,
    PFFSStatus BIT NULL,
    SendToMemberPortal BIT NULL,
    SoldInState NVARCHAR(200) NULL,

    CONSTRAINT FK_Insurance_Patient
        FOREIGN KEY (MemberId)
        REFERENCES dbo.Patient(MemberId)
);
GO

-- ============================================================
-- 5. DOSAGE FORM TABLE
-- ============================================================

CREATE TABLE dbo.DosageForm
(
    DosageFormId NVARCHAR(100) PRIMARY KEY,
    DosageFormName NVARCHAR(100),
    IsActive BIT
);
GO

-- ============================================================
-- 6. ROUTE TABLE
-- ============================================================

CREATE TABLE dbo.Route
(
    RouteId NVARCHAR(100) PRIMARY KEY,
    RouteName NVARCHAR(100),
    IsActive BIT
);
GO

-- ============================================================
-- 7. DRUG CLASS TABLE
-- ============================================================

CREATE TABLE dbo.DrugClass
(
    DrugClassId NVARCHAR(100) PRIMARY KEY,
    DrugClassName NVARCHAR(150),
    Description NVARCHAR(255)
);
GO

-- ============================================================
-- 8. DRUG TABLE
-- ============================================================

CREATE TABLE dbo.Drug
(
    DrugId NVARCHAR(100) PRIMARY KEY,
    DrugName NVARCHAR(255) NOT NULL,
    GenericName NVARCHAR(255),
    BrandName NVARCHAR(255),
    Strength NVARCHAR(100),
    DosageFormId NVARCHAR(100),
    RouteId NVARCHAR(100),
    DrugClassId NVARCHAR(100),
    Gni NVARCHAR(100),
    MultiSourceCode NVARCHAR(100),
    RxOtcIndicator NVARCHAR(30),
    IsActive BIT,
    CreatedAt DATETIME2(7),
    UpdatedAt DATETIME2(7),

    CONSTRAINT FK_Drug_DosageForm
        FOREIGN KEY (DosageFormId)
        REFERENCES dbo.DosageForm(DosageFormId),

    CONSTRAINT FK_Drug_Route
        FOREIGN KEY (RouteId)
        REFERENCES dbo.Route(RouteId),

    CONSTRAINT FK_Drug_DrugClass
        FOREIGN KEY (DrugClassId)
        REFERENCES dbo.DrugClass(DrugClassId)
);
GO

-- ============================================================
-- 9. DRUG CODE TABLE
-- ============================================================

CREATE TABLE dbo.DrugCode
(
    DrugCodeId NVARCHAR(100) PRIMARY KEY,
    DrugId NVARCHAR(100) NOT NULL,
    Gcn VARCHAR(50),
    GcnSeqNo VARCHAR(50),
    Gpi VARCHAR(50),
    HcpcsCode VARCHAR(50),
    CptCode VARCHAR(50),
    CreatedAt DATETIME2(7),
    UpdatedAt DATETIME2(7),

    CONSTRAINT FK_DrugCode_Drug
        FOREIGN KEY (DrugId)
        REFERENCES dbo.Drug(DrugId)
);
GO

-- ============================================================
-- 10. DRUG CODE STATUS HISTORY TABLE
-- ============================================================

CREATE TABLE dbo.DrugCodeStatusHistory
(
    DrugCodeStatusHistoryId NVARCHAR(100) PRIMARY KEY,
    DrugCodeId NVARCHAR(100) NOT NULL,
    CodeStatus NVARCHAR(20),
    ActiveDate DATE,
    InactiveDate DATE,

    CONSTRAINT FK_DrugCodeStatusHistory_DrugCode
        FOREIGN KEY (DrugCodeId)
        REFERENCES dbo.DrugCode(DrugCodeId)
);
GO

-- ============================================================
-- 11. DRUG NDC TABLE
-- ============================================================

CREATE TABLE dbo.DrugNdc
(
    DrugNdcId NVARCHAR(100) PRIMARY KEY,
    DrugId NVARCHAR(100) NOT NULL,
    DrugCodeId NVARCHAR(100),
    Ndc VARCHAR(20) NOT NULL UNIQUE,
    CasePack INT,
    PackageSize NVARCHAR(100),
    PackageDescription NVARCHAR(255),
    NdcStatus NVARCHAR(20),
    ObsoleteDate DATE,
    IsRepackaged BIT,
    MultiSourceCode NVARCHAR(100),
    NdcGi1 NVARCHAR(50),
    Gmi NVARCHAR(100),
    RxOtcIndicator NVARCHAR(20),
    CreatedAt DATETIME2(7),
    UpdatedAt DATETIME2(7),

    CONSTRAINT FK_DrugNdc_Drug
        FOREIGN KEY (DrugId)
        REFERENCES dbo.Drug(DrugId),

    CONSTRAINT FK_DrugNdc_DrugCode
        FOREIGN KEY (DrugCodeId)
        REFERENCES dbo.DrugCode(DrugCodeId)
);
GO

-- ============================================================
-- 12. HCS TABLE
-- ============================================================

CREATE TABLE dbo.Hcs
(
    HcsId NVARCHAR(100) PRIMARY KEY,
    DrugNdcId NVARCHAR(100) NOT NULL,
    DrugName NVARCHAR(255) NOT NULL,
    HcpcsOrCptCode NVARCHAR(50),
    Product NVARCHAR(100),

    CONSTRAINT FK_Hcs_DrugNdc
        FOREIGN KEY (DrugNdcId)
        REFERENCES dbo.DrugNdc(DrugNdcId)
);
GO

-- ============================================================
-- 13. PHARMACY TABLE
-- ============================================================

CREATE TABLE dbo.Pharmacy
(
    PharmacyId NVARCHAR(100) PRIMARY KEY,
    Npi NVARCHAR(20),
    PharmacyName NVARCHAR(200) NOT NULL,
    PhoneNumber NVARCHAR(20),
    FaxNumber NVARCHAR(20),
    Address NVARCHAR(255),
    City NVARCHAR(100),
    State NVARCHAR(100),
    ZipCode NVARCHAR(20)
);
GO

-- ============================================================
-- 14. PRESCRIBER TABLE
-- ============================================================

CREATE TABLE dbo.Prescriber
(
    PrescriberId NVARCHAR(100) PRIMARY KEY,
    FirstName NVARCHAR(100),
    LastName NVARCHAR(100),
    Gender VARCHAR(50),
    Npi NVARCHAR(20),
    Dea NVARCHAR(50),
    Tin NVARCHAR(50),
    Address NVARCHAR(255),
    City NVARCHAR(100),
    State NVARCHAR(100),
    ZipCode NVARCHAR(20),
    PhoneNumber NVARCHAR(20),
    FaxNumber NVARCHAR(20)
);
GO

-- ============================================================
-- 15. PROVIDER TABLE
-- ============================================================

CREATE TABLE dbo.Provider
(
    ProviderId NVARCHAR(100) PRIMARY KEY,
    FirstName NVARCHAR(100),
    LastName NVARCHAR(100),
    Gender VARCHAR(50),
    Npi NVARCHAR(20),
    Dea NVARCHAR(50),
    Tin NVARCHAR(50),
    Address NVARCHAR(255),
    City NVARCHAR(100),
    State NVARCHAR(100),
    ZipCode NVARCHAR(20),
    PhoneNumber NVARCHAR(20),
    FaxNumber NVARCHAR(20)
);
GO

-- ============================================================
-- 16. EOC TABLE
-- ============================================================

CREATE TABLE dbo.Eoc
(
    EocId INT IDENTITY(1,1) PRIMARY KEY,
    EocNumber NVARCHAR(50),
    CreatedById NVARCHAR(100) NOT NULL,
    Requestor NVARCHAR(100),
    MemberId NVARCHAR(100),
    HcsId NVARCHAR(100),
    PharmacyId NVARCHAR(100),
    PrescriberId NVARCHAR(100),
    ProviderId NVARCHAR(100),
    Urgency NVARCHAR(50),
    Description NVARCHAR(2000),
    Quantity DECIMAL(18,2),
    DaysSupply INT,
    Dosage NVARCHAR(100),
    Unit INT,
    UntilDate DATE,
    DateOfService DATE,
    EndDateOfService DATE,
    PatientResidencyCode NVARCHAR(50),
    CreatedAt DATETIME2(7) NOT NULL,
    UpdatedAt DATETIME2(7),
    EocSource NVARCHAR(100),
    BenefitType NVARCHAR(100),

    CONSTRAINT FK_Eoc_Admin
        FOREIGN KEY (CreatedById)
        REFERENCES dbo.Admin(LoginId),

    CONSTRAINT FK_Eoc_Patient
        FOREIGN KEY (MemberId)
        REFERENCES dbo.Patient(MemberId),

    CONSTRAINT FK_Eoc_Hcs
        FOREIGN KEY (HcsId)
        REFERENCES dbo.Hcs(HcsId),

    CONSTRAINT FK_Eoc_Pharmacy
        FOREIGN KEY (PharmacyId)
        REFERENCES dbo.Pharmacy(PharmacyId),

    CONSTRAINT FK_Eoc_Prescriber
        FOREIGN KEY (PrescriberId)
        REFERENCES dbo.Prescriber(PrescriberId),

    CONSTRAINT FK_Eoc_Provider
        FOREIGN KEY (ProviderId)
        REFERENCES dbo.Provider(ProviderId)
);
GO

-- ============================================================
-- 17. EOC UNIQUE INDEX
-- ============================================================

CREATE UNIQUE NONCLUSTERED INDEX UX_Eoc_EocNumber
ON dbo.Eoc(EocNumber)
WHERE EocNumber IS NOT NULL;
GO

-- ============================================================
-- 18. PATIENT MOCK DATA
-- ============================================================
-- Sample names are placeholders. Replace with your actual
-- original patient mock data if you have different names.

INSERT INTO dbo.Patient
(
    MemberId,
    FirstName,
    LastName,
    Dob,
    Gender,
    Address,
    Country,
    City,
    State,
    ZipCode,
    DateOfService,
    MobileNumber,
    Email,
    HomePhone,
    WorkPhone,
    Fax,
    MemberSignatureDate,
    MemberPrimaryCardholderName
)
VALUES
(
    'MEM1001', 'Arun', 'Kumar',
    '1985-05-12', 'Male', 'Anna Nagar',
    'India', 'Chennai', 'Tamil Nadu', '600040',
    '2026-01-10', '9876543210', 'arun@example.com',
    '0444000101', '0444000201', '0444000301',
    '2026-01-10', 'Arun Kumar'
),
(
    'MEM1002', 'Priya', 'Sharma',
    '1990-08-20', 'Female', 'Gandhipuram',
    'India', 'Coimbatore', 'Tamil Nadu', '641012',
    '2026-02-14', '9876543211', 'priya@example.com',
    '04224000102', '04224000202', '04224000302',
    '2026-02-14', 'Priya Sharma'
),
(
    'MEM1003', 'Ravi', 'Kumar',
    '1988-03-15', 'Male', 'KK Nagar',
    'India', 'Madurai', 'Tamil Nadu', '625020',
    '2026-03-05', '9876543212', 'ravi@example.com',
    '04524000103', '04524000203', '04524000303',
    '2026-03-05', 'Ravi Kumar'
),
(
    'MEM1004', 'Anjali', 'Nair',
    '1992-11-10', 'Female', 'MG Road',
    'India', 'Kochi', 'Kerala', '682016',
    '2026-04-20', '9876543213', 'anjali@example.com',
    '04844000104', '04844000204', '04844000304',
    '2026-04-20', 'Anjali Nair'
),
(
    'MEM1005', 'Kiran', 'Reddy',
    '1987-07-25', 'Male', 'Banjara Hills',
    'India', 'Hyderabad', 'Telangana', '500034',
    '2026-05-11', '9876543214', 'kiran@example.com',
    '04024000105', '04024000205', '04024000305',
    '2026-05-11', 'Kiran Reddy'
);
GO

-- ============================================================
-- 19. INSURANCE MOCK DATA
-- ============================================================

INSERT INTO dbo.Insurance
(
    InsuranceId,
    MemberId,
    AltMemberId,
    Article,
    ERISA,
    Formulary,
    Grandfathered,
    GroupSize,
    LegalEntity,
    PBPId,
    PersonNumber,
    PFFSStatus,
    SendToMemberPortal,
    SoldInState
)
VALUES
(
    'INS1001', 'MEM1001', 'ALT1001', NULL, 1,
    N'Covered', 0, 250,
    N'Sample Health Chennai Pvt Ltd',
    'PBP1001', '001', 0, 1, N'Tamil Nadu'
),
(
    'INS1002', 'MEM1002', 'ALT1002', NULL, 1,
    N'Covered', 0, 150,
    N'Sample Health Kovai Pvt Ltd',
    'PBP1002', '002', 0, 1, N'Tamil Nadu'
),
(
    'INS1003', 'MEM1003', 'ALT1003', NULL, 0,
    N'Not Covered', 1, 300,
    N'Sample Care Madurai Pvt Ltd',
    'PBP1003', '003', 1, 0, N'Tamil Nadu'
),
(
    'INS1004', 'MEM1004', 'ALT1004', NULL, 1,
    N'Covered', 0, 100,
    N'Sample Care Kochi Pvt Ltd',
    'PBP1004', '004', 0, 1, N'Kerala'
),
(
    'INS1005', 'MEM1005', 'ALT1005', NULL, 0,
    N'Covered', 1, 500,
    N'Sample Health Deccan Pvt Ltd',
    'PBP1005', '005', 1, 1, N'Telangana'
);
GO

-- ============================================================
-- 20. VERIFICATION
-- ============================================================

PRINT 'HealthcarePABen database created successfully.';
PRINT 'All 16 original tables created.';
PRINT 'Patient and Insurance additional columns included.';
PRINT 'Patient and Insurance mock data inserted.';
GO

SELECT
    MemberId,
    FirstName,
    LastName,
    HomePhone,
    WorkPhone,
    Fax,
    MemberSignatureDate,
    MemberPrimaryCardholderName
FROM dbo.Patient;

SELECT
    InsuranceId,
    MemberId,
    AltMemberId,
    Article,
    ERISA,
    Formulary,
    Grandfathered,
    GroupSize,
    LegalEntity,
    PBPId,
    PersonNumber,
    PFFSStatus,
    SendToMemberPortal,
    SoldInState
FROM dbo.Insurance;
GO
