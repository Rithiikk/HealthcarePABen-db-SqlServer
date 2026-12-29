# HealthcarePABen Database

SQL Server database schema for PAHub EOC (Episode of Coverage) creation.

## Requirements

- SQL Server
- SQL Server Management Studio (SSMS)
- Permission to create a database

## Setup

1. Open `HealthcarePABen_schema.sql` in SSMS.
2. Press **F5** once.
3. The script creates the `HealthcarePABen` database with 16 empty tables. It stops if the database already exists.

## Tables

### Users

| Table | What it stores | Key and links |
|---|---|---|
| `Admin` | Login ID, username, email, password hash, role, lockout, OTP and token details | `AdminId`; unique `LoginId`, `MemberId`, `Email` |

### Patient

| Table | What it stores | Key and links |
|---|---|---|
| `Patient` | Name, date of birth, gender, address, contact details | `PatientId`; unique `MemberId` |
| `Aor` | Appointed representative | `AorId`; `MemberId` → `Patient` |
| `Insurance` | Client, plan, group, eligibility, MBI/HICN | `InsuranceId`; `MemberId` → `Patient` |

### Drug

| Table | What it stores | Key and links |
|---|---|---|
| `DosageForm` | Tablet, vial, pen and so on | `DosageFormId` |
| `Route` | Oral, intravenous and so on | `RouteId` |
| `DrugClass` | Drug category | `DrugClassId` |
| `Drug` | Name, generic, brand, strength | `DrugId`; → `DosageForm`, `Route`, `DrugClass` |
| `DrugCode` | GCN, GCN SeqNo, GPI, HCPCS, CPT | `DrugCodeId`; → `Drug` |
| `DrugCodeStatusHistory` | Code status with active and inactive dates | `DrugCodeStatusHistoryId`; → `DrugCode` |
| `DrugNdc` | NDC, package, status, obsolete date | `DrugNdcId`; → `Drug`, `DrugCode` |
| `Hcs` | Healthcare service chosen for an EOC | `HcsId`; → `DrugNdc` |

### Pharmacy and doctors

| Table | What it stores | Key and links |
|---|---|---|
| `Pharmacy` | Name, NPI, phone, fax, address | `PharmacyId` |
| `Prescriber` | Prescribing doctor: name, NPI, DEA, address | `PrescriberId` |
| `Provider` | Provider on the request, with similar details | `ProviderId` |

### EOC

| Table | What it stores | Key and links |
|---|---|---|
| `Eoc` | Number, urgency, quantity, days of supply, service dates, source, benefit type | `EocId`; → `Admin`, `Patient`, `Hcs`, `Pharmacy`, `Prescriber`, `Provider` |

## Key relationships

- `Aor`, `Insurance` and `Eoc` link to `Patient` by `MemberId`.
- `Eoc.CreatedById` links to `Admin.LoginId`.
- `Admin.MemberId` is **not** linked to `Patient.MemberId`.
- `Eoc` links to `Hcs`, `Pharmacy`, `Prescriber` and `Provider`.
- `Hcs` → `DrugNdc` → `Drug`.

## Connection string

Set this in your local `appsettings.json`:

```json
"ConnectionStrings": {
  "DefaultConnection": "Server=YOUR_SERVER;Database=HealthcarePABen;User Id=YOUR_USER;Password=YOUR_PASSWORD;TrustServerCertificate=True;"
}
```

## Security

- Do not commit `appsettings.json`, passwords, keys or scripts containing user data.
- Never use real patient data for development or testing.

## Not yet in the schema

- Outcome, outcome path, abort reason and event type
- External Auth ID
- Prescriber state license ID
- The insurance used on each EOC (`Eoc.InsuranceId`)
