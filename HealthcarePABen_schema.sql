-- HealthcarePABen: create database and tables only (no data). Run once.
USE master;
GO
IF DB_ID('HealthcarePABen') IS NOT NULL
BEGIN
    RAISERROR('HealthcarePABen already exists. Script stopped.', 16, 1);
    SET NOEXEC ON;
END
GO
CREATE DATABASE HealthcarePABen;
GO
USE HealthcarePABen;
GO
SET QUOTED_IDENTIFIER ON;
GO

-- ========== TABLES ==========
CREATE TABLE dbo.Admin (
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

CREATE TABLE dbo.Patient (
    PatientId INT IDENTITY(1,1) PRIMARY KEY,
    MemberId NVARCHAR(100) NOT NULL UNIQUE,
    FirstName NVARCHAR(100) NOT NULL,
    LastName NVARCHAR(100) NOT NULL,
    Dob DATE, Gender VARCHAR(50), Address NVARCHAR(100), Country NVARCHAR(100),
    City NVARCHAR(100), State NVARCHAR(100), ZipCode NVARCHAR(20),
    DateOfService DATE, MobileNumber NVARCHAR(20), Email VARCHAR(100)
);

CREATE TABLE dbo.Aor (
    AorId NVARCHAR(100) PRIMARY KEY,
    MemberId NVARCHAR(100) NOT NULL,
    Name NVARCHAR(200) NOT NULL,
    RepresentativeType NVARCHAR(100), DateAppointed DATE,
    RepresentativeFormReceived NVARCHAR(200), Address NVARCHAR(500),
    AorSignDate DATE, MemberSignDate DATE, Email NVARCHAR(150),
    CONSTRAINT FK_Aor_Patient FOREIGN KEY (MemberId) REFERENCES dbo.Patient(MemberId)
);

CREATE TABLE dbo.Insurance (
    InsuranceId NVARCHAR(100) PRIMARY KEY,
    InsuranceCode VARCHAR(100) UNIQUE,
    MemberId NVARCHAR(100) NOT NULL,
    RelationalCode INT, Client NVARCHAR(150), ClientType VARCHAR(100),
    ClientCode NVARCHAR(50), GroupNumber NVARCHAR(100), ClientPlan NVARCHAR(100),
    Relation NVARCHAR(50), PlanCode NVARCHAR(100), PlanType VARCHAR(100),
    PlanRenewal VARCHAR(100), EligibilityEffectiveDate DATE,
    EligibilityStatus NVARCHAR(50), EligibilityStartDate DATE, EligibilityEndDate DATE,
    Source NVARCHAR(255), CmsNumber NVARCHAR(30), MmisNumber NVARCHAR(30),
    FormularyCoverageCode NVARCHAR(30), CmsContactNumber NVARCHAR(30), MbiHicn NVARCHAR(100),
    IsPrimaryCardholder BIT NULL, GroupType NVARCHAR(100) NULL,
    CONSTRAINT FK_Insurance_Patient FOREIGN KEY (MemberId) REFERENCES dbo.Patient(MemberId)
);

CREATE TABLE dbo.DosageForm (DosageFormId NVARCHAR(100) PRIMARY KEY, DosageFormName NVARCHAR(100), IsActive BIT);
CREATE TABLE dbo.Route (RouteId NVARCHAR(100) PRIMARY KEY, RouteName NVARCHAR(100), IsActive BIT);
CREATE TABLE dbo.DrugClass (DrugClassId NVARCHAR(100) PRIMARY KEY, DrugClassName NVARCHAR(150), Description NVARCHAR(255));

CREATE TABLE dbo.Drug (
    DrugId NVARCHAR(100) PRIMARY KEY,
    DrugName NVARCHAR(255) NOT NULL,
    GenericName NVARCHAR(255), BrandName NVARCHAR(255), Strength NVARCHAR(100),
    DosageFormId NVARCHAR(100), RouteId NVARCHAR(100), DrugClassId NVARCHAR(100),
    Gni NVARCHAR(100), MultiSourceCode NVARCHAR(100), RxOtcIndicator NVARCHAR(30),
    IsActive BIT, CreatedAt DATETIME2(7), UpdatedAt DATETIME2(7),
    CONSTRAINT FK_Drug_DosageForm FOREIGN KEY (DosageFormId) REFERENCES dbo.DosageForm(DosageFormId),
    CONSTRAINT FK_Drug_Route FOREIGN KEY (RouteId) REFERENCES dbo.Route(RouteId),
    CONSTRAINT FK_Drug_DrugClass FOREIGN KEY (DrugClassId) REFERENCES dbo.DrugClass(DrugClassId)
);

CREATE TABLE dbo.DrugCode (
    DrugCodeId NVARCHAR(100) PRIMARY KEY,
    DrugId NVARCHAR(100) NOT NULL,
    Gcn VARCHAR(50), GcnSeqNo VARCHAR(50), Gpi VARCHAR(50), HcpcsCode VARCHAR(50),
    CptCode VARCHAR(50), CreatedAt DATETIME2(7), UpdatedAt DATETIME2(7),
    CONSTRAINT FK_DrugCode_Drug FOREIGN KEY (DrugId) REFERENCES dbo.Drug(DrugId)
);

CREATE TABLE dbo.DrugCodeStatusHistory (
    DrugCodeStatusHistoryId NVARCHAR(100) PRIMARY KEY,
    DrugCodeId NVARCHAR(100) NOT NULL,
    CodeStatus NVARCHAR(20), ActiveDate DATE, InactiveDate DATE,
    CONSTRAINT FK_DrugCodeStatusHistory_DrugCode FOREIGN KEY (DrugCodeId) REFERENCES dbo.DrugCode(DrugCodeId)
);

CREATE TABLE dbo.DrugNdc (
    DrugNdcId NVARCHAR(100) PRIMARY KEY,
    DrugId NVARCHAR(100) NOT NULL,
    DrugCodeId NVARCHAR(100),
    Ndc VARCHAR(20) NOT NULL UNIQUE,
    CasePack INT, PackageSize NVARCHAR(100), PackageDescription NVARCHAR(255),
    NdcStatus NVARCHAR(20), ObsoleteDate DATE, IsRepackaged BIT,
    MultiSourceCode NVARCHAR(100), NdcGi1 NVARCHAR(50), Gmi NVARCHAR(100),
    RxOtcIndicator NVARCHAR(20), CreatedAt DATETIME2(7), UpdatedAt DATETIME2(7),
    CONSTRAINT FK_DrugNdc_Drug FOREIGN KEY (DrugId) REFERENCES dbo.Drug(DrugId),
    CONSTRAINT FK_DrugNdc_DrugCode FOREIGN KEY (DrugCodeId) REFERENCES dbo.DrugCode(DrugCodeId)
);

CREATE TABLE dbo.Hcs (
    HcsId NVARCHAR(100) PRIMARY KEY,
    DrugNdcId NVARCHAR(100) NOT NULL,
    DrugName NVARCHAR(255) NOT NULL,
    HcpcsOrCptCode NVARCHAR(50), Product NVARCHAR(100),
    CONSTRAINT FK_Hcs_DrugNdc FOREIGN KEY (DrugNdcId) REFERENCES dbo.DrugNdc(DrugNdcId)
);

CREATE TABLE dbo.Pharmacy (
    PharmacyId NVARCHAR(100) PRIMARY KEY,
    Npi NVARCHAR(20), PharmacyName NVARCHAR(200) NOT NULL, PhoneNumber NVARCHAR(20),
    FaxNumber NVARCHAR(20), Address NVARCHAR(255), City NVARCHAR(100),
    State NVARCHAR(100), ZipCode NVARCHAR(20)
);

CREATE TABLE dbo.Prescriber (
    PrescriberId NVARCHAR(100) PRIMARY KEY,
    FirstName NVARCHAR(100), LastName NVARCHAR(100), Gender VARCHAR(50), Npi NVARCHAR(20),
    Dea NVARCHAR(50), Tin NVARCHAR(50), Address NVARCHAR(255), City NVARCHAR(100),
    State NVARCHAR(100), ZipCode NVARCHAR(20), PhoneNumber NVARCHAR(20), FaxNumber NVARCHAR(20)
);

CREATE TABLE dbo.Provider (
    ProviderId NVARCHAR(100) PRIMARY KEY,
    FirstName NVARCHAR(100), LastName NVARCHAR(100), Gender VARCHAR(50), Npi NVARCHAR(20),
    Dea NVARCHAR(50), Tin NVARCHAR(50), Address NVARCHAR(255), City NVARCHAR(100),
    State NVARCHAR(100), ZipCode NVARCHAR(20), PhoneNumber NVARCHAR(20), FaxNumber NVARCHAR(20)
);

CREATE TABLE dbo.Eoc (
    EocId INT IDENTITY(1,1) PRIMARY KEY,
    EocNumber NVARCHAR(50),
    CreatedById NVARCHAR(100) NOT NULL,
    Requestor NVARCHAR(100), MemberId NVARCHAR(100), HcsId NVARCHAR(100),
    PharmacyId NVARCHAR(100), PrescriberId NVARCHAR(100), ProviderId NVARCHAR(100),
    Urgency NVARCHAR(50), Description NVARCHAR(2000), Quantity DECIMAL(18,2),
    DaysSupply INT, Dosage NVARCHAR(100), Unit INT, UntilDate DATE, DateOfService DATE,
    EndDateOfService DATE, PatientResidencyCode NVARCHAR(50),
    CreatedAt DATETIME2(7) NOT NULL, UpdatedAt DATETIME2(7),
    EocSource NVARCHAR(100), BenefitType NVARCHAR(100),
    CONSTRAINT FK_Eoc_Admin FOREIGN KEY (CreatedById) REFERENCES dbo.Admin(LoginId),
    CONSTRAINT FK_Eoc_Patient FOREIGN KEY (MemberId) REFERENCES dbo.Patient(MemberId),
    CONSTRAINT FK_Eoc_Hcs FOREIGN KEY (HcsId) REFERENCES dbo.Hcs(HcsId),
    CONSTRAINT FK_Eoc_Pharmacy FOREIGN KEY (PharmacyId) REFERENCES dbo.Pharmacy(PharmacyId),
    CONSTRAINT FK_Eoc_Prescriber FOREIGN KEY (PrescriberId) REFERENCES dbo.Prescriber(PrescriberId),
    CONSTRAINT FK_Eoc_Provider FOREIGN KEY (ProviderId) REFERENCES dbo.Provider(ProviderId)
);

CREATE UNIQUE NONCLUSTERED INDEX UX_Eoc_EocNumber ON dbo.Eoc(EocNumber) WHERE EocNumber IS NOT NULL;
GO

SET NOEXEC OFF;
GO
