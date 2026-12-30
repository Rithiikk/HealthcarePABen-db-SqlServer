-- =========================================================================
-- Ticket: BL-15 | Healthcare service - Select a drug from the results (FR-04)
-- Database: HealthcarePABen
-- Description: Searches matching drugs and retrieves full selected drug
--              details including FR-04 fields and Screenshot 7 extras
--              (HCPCS/CPT code, code status, active/inactive date, drug
--              class, case pack, and GNI).
-- =========================================================================
USE HealthcarePABen;
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

-- 1. Search matching drugs (all parameters optional)
CREATE OR ALTER PROCEDURE dbo.usp_BL15_SearchDrugs
    @DrugName       NVARCHAR(255) = NULL,
    @Ndc            VARCHAR(20)   = NULL,
    @Gcn            VARCHAR(50)   = NULL,
    @Gpi            VARCHAR(50)   = NULL,
    @HcpcsOrCptCode NVARCHAR(50)  = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        h.HcsId,
        dn.DrugNdcId,
        d.DrugId,
        dc.DrugCodeId,
        COALESCE(h.DrugName, d.DrugName)           AS DrugName,
        d.GenericName,
        d.BrandName,
        d.Strength,
        dn.Ndc,
        dn.PackageSize,
        dn.PackageDescription,
        dn.CasePack,
        dc.Gcn,
        dc.GcnSeqNo,
        dc.Gpi,
        d.Gni,
        dn.NdcStatus,
        CASE
            WHEN UPPER(LTRIM(RTRIM(dn.NdcStatus))) = 'ACTIVE'   THEN 'green'
            WHEN UPPER(LTRIM(RTRIM(dn.NdcStatus))) = 'OBSOLETE' THEN 'red'
            ELSE 'default'
        END                                        AS NdcStatusColor,
        dn.ObsoleteDate,
        df.DosageFormName                          AS DosageForm,
        r.RouteName                                AS [Route],
        COALESCE(dn.MultiSourceCode, d.MultiSourceCode) AS MultiSourceCode,
        CASE
            WHEN dn.IsRepackaged = 1 THEN 'Yes'
            WHEN dn.IsRepackaged = 0 THEN 'No'
            ELSE NULL
        END                                        AS Repackaged,
        dn.IsRepackaged,
        -- Screenshot 7 extra fields
        COALESCE(h.HcpcsOrCptCode, dc.HcpcsCode, dc.CptCode) AS HcpcsCptCode,
        dc.HcpcsCode,
        dc.CptCode,
        csh.CodeStatus                             AS HcpcsCptCodeStatus,
        csh.ActiveDate                             AS CodeActiveDate,
        csh.InactiveDate                           AS CodeInactiveDate,
        dcl.DrugClassName                          AS DrugClass,
        h.Product
    FROM dbo.Hcs AS h
    INNER JOIN dbo.DrugNdc AS dn
        ON h.DrugNdcId = dn.DrugNdcId
    INNER JOIN dbo.Drug AS d
        ON dn.DrugId = d.DrugId
    LEFT JOIN dbo.DrugCode AS dc
        ON dn.DrugCodeId = dc.DrugCodeId
    LEFT JOIN dbo.DosageForm AS df
        ON d.DosageFormId = df.DosageFormId
    LEFT JOIN dbo.Route AS r
        ON d.RouteId = r.RouteId
    LEFT JOIN dbo.DrugClass AS dcl
        ON d.DrugClassId = dcl.DrugClassId
    OUTER APPLY (
        SELECT TOP 1
            hist.CodeStatus,
            hist.ActiveDate,
            hist.InactiveDate
        FROM dbo.DrugCodeStatusHistory AS hist
        WHERE hist.DrugCodeId = dc.DrugCodeId
        ORDER BY
            CASE WHEN hist.InactiveDate IS NULL THEN 0 ELSE 1 END,
            hist.ActiveDate DESC
    ) AS csh
    WHERE (@DrugName IS NULL
           OR h.DrugName LIKE '%' + @DrugName + '%'
           OR d.DrugName LIKE '%' + @DrugName + '%')
      AND (@Ndc IS NULL OR dn.Ndc = @Ndc)
      AND (@Gcn IS NULL OR dc.Gcn = @Gcn)
      AND (@Gpi IS NULL OR dc.Gpi = @Gpi)
      AND (@HcpcsOrCptCode IS NULL
           OR h.HcpcsOrCptCode = @HcpcsOrCptCode
           OR dc.HcpcsCode = @HcpcsOrCptCode
           OR dc.CptCode = @HcpcsOrCptCode)
    ORDER BY COALESCE(h.DrugName, d.DrugName), dn.Ndc;
END;
GO

-- 2. Open / fetch a single selected drug
CREATE OR ALTER PROCEDURE dbo.usp_BL15_GetDrugDetails
    @HcsId     NVARCHAR(100) = NULL,
    @DrugNdcId NVARCHAR(100) = NULL,
    @Ndc       VARCHAR(20)   = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @HcsId IS NULL AND @DrugNdcId IS NULL AND @Ndc IS NULL
    BEGIN
        RAISERROR('Provide at least one of @HcsId, @DrugNdcId, or @Ndc.', 16, 1);
        RETURN;
    END;

    SELECT
        h.HcsId,
        dn.DrugNdcId,
        d.DrugId,
        dc.DrugCodeId,
        COALESCE(h.DrugName, d.DrugName)           AS DrugName,
        d.GenericName,
        d.BrandName,
        d.Strength,
        dn.Ndc,
        dn.PackageSize,
        dn.PackageDescription,
        dn.CasePack,
        dc.Gcn,
        dc.GcnSeqNo,
        dc.Gpi,
        d.Gni,
        dn.NdcStatus,
        CASE
            WHEN UPPER(LTRIM(RTRIM(dn.NdcStatus))) = 'ACTIVE'   THEN 'green'
            WHEN UPPER(LTRIM(RTRIM(dn.NdcStatus))) = 'OBSOLETE' THEN 'red'
            ELSE 'default'
        END                                        AS NdcStatusColor,
        dn.ObsoleteDate,
        df.DosageFormName                          AS DosageForm,
        r.RouteName                                AS [Route],
        COALESCE(dn.MultiSourceCode, d.MultiSourceCode) AS MultiSourceCode,
        CASE
            WHEN dn.IsRepackaged = 1 THEN 'Yes'
            WHEN dn.IsRepackaged = 0 THEN 'No'
            ELSE NULL
        END                                        AS Repackaged,
        dn.IsRepackaged,
        dn.RxOtcIndicator,
        COALESCE(h.HcpcsOrCptCode, dc.HcpcsCode, dc.CptCode) AS HcpcsCptCode,
        dc.HcpcsCode,
        dc.CptCode,
        csh.CodeStatus                             AS HcpcsCptCodeStatus,
        csh.ActiveDate                             AS CodeActiveDate,
        csh.InactiveDate                           AS CodeInactiveDate,
        dcl.DrugClassName                          AS DrugClass,
        dcl.Description                            AS DrugClassDescription,
        h.Product
    FROM dbo.Hcs AS h
    INNER JOIN dbo.DrugNdc AS dn
        ON h.DrugNdcId = dn.DrugNdcId
    INNER JOIN dbo.Drug AS d
        ON dn.DrugId = d.DrugId
    LEFT JOIN dbo.DrugCode AS dc
        ON dn.DrugCodeId = dc.DrugCodeId
    LEFT JOIN dbo.DosageForm AS df
        ON d.DosageFormId = df.DosageFormId
    LEFT JOIN dbo.Route AS r
        ON d.RouteId = r.RouteId
    LEFT JOIN dbo.DrugClass AS dcl
        ON d.DrugClassId = dcl.DrugClassId
    OUTER APPLY (
        SELECT TOP 1
            hist.CodeStatus,
            hist.ActiveDate,
            hist.InactiveDate
        FROM dbo.DrugCodeStatusHistory AS hist
        WHERE hist.DrugCodeId = dc.DrugCodeId
        ORDER BY
            CASE WHEN hist.InactiveDate IS NULL THEN 0 ELSE 1 END,
            hist.ActiveDate DESC
    ) AS csh
    WHERE (@HcsId IS NULL OR h.HcsId = @HcsId)
      AND (@DrugNdcId IS NULL OR dn.DrugNdcId = @DrugNdcId)
      AND (@Ndc IS NULL OR dn.Ndc = @Ndc);
END;
GO
