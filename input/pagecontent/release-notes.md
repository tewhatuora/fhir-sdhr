This page summarises API and behavioural changes for each Shared Digital Health Record (SDHR) service release that affect integrating systems.

### 3.1.0 (30 November 2026)
{: .underlined}

#### Behavioural changes

- **Unknown participation preferences on reads and searches:** Primary-care reads and searches (`Condition`, `Observation`, `AllergyIntolerance`) for a patient with no recorded participation preferences — globally or for a specific facility — now default to opt-in and return HTTP `200` with any permitted records, or an empty `Bundle` if none exist. Reading or searching does not create or update a `Consent` resource. Write requests (`POST`, `PUT`) are unchanged and continue to return HTTP `403` with `sdhr-participation-status-unknown` until `$participate` has been called for that patient and facility. See [unknown participation preferences](./consent-based-access.html#unknown-participation-preferences).
- **Versioned reads removed:** Direct version reads (`/_history/{vid}`) are no longer supported across SDHR resources.
- **Deceased global opt-out outcome code:** Read and search requests rejected by a global opt-out with reason `patient-deceased` now return HTTP `403` with code `sdhr-participation-status-denied-deceased`. See [global participation denial API behaviour](./api.html#global-participation-denial-api-behaviour).
- **Non-production NHI validation:** Non-production environments now reject requests that use production NHIs.
- **Invalid clinical statuses excluded from search:** Primary-care searches exclude `Condition` and `AllergyIntolerance` records with `verificationStatus` of `entered-in-error`, and `Observation` records with `status` of `entered-in-error` or `cancelled`.
- **Search `Bundle.total` preserved on redaction:** Primary-care and immunisation search responses preserve `Bundle.total` when entries are removed by redaction or filtering, rather than recalculating it to the visible entry count.

#### National datasets

- **Medications (`MedicationRequest` and `MedicationDispense`):**
  - Read and search support for Medicines Data Repository (MDR) records narrowed to the SDHR clinical subset, retaining the NZePS `item-status` extension separately from FHIR `status`.
  - Searches require `_revinclude=MedicationDispense:prescription` on `MedicationRequest` and `_include=MedicationDispense:prescription` on `MedicationDispense`.
  - Supports `patient`, `identifier`, `code`, `location`, `status`, `authoredon` (requests), `whenprepared`/`whenhandedover` (dispenses), `_count` (including `_count=0`), `_sort`, and continuation token paging (`ct`).
  - Applies global opt-outs, `SDHRMedications` domain opt-outs, facility opt-outs, and `R`/`V` confidentiality filtering across linked prescriptions and dispenses. See [Medications](./medications.html).
- **Immunisations (`Immunization`):**
  - Read and search support for Aotearoa Immunisation Register (AIR) records narrowed to `SDHRImmunization`, excluding `entered-in-error` records.
  - Supports `patient`, `date`, `location`, `vaccine-code` (including `:text`), `product` (including `:text`), `target-disease`, `status`, `status-reason`, and `_sort` (`date`/`-date`).
  - Applies global opt-outs, `SDHRImmunisations` domain opt-outs, and facility opt-outs across the linked NHI group alongside AIR Restricted Access. See [Immunisations](./immunisations.html).

#### Participation and consent

- **Domain participation (`$hnz-domain-participate`):** Added per-domain opt-out/opt-in support for `SDHRMedications` and `SDHRImmunisations`, enforced on searches and direct reads across linked NHIs. See [domain participation](./consent-based-access.html#domain-participation).
- **Global opt-out reason:** `$hnz-participate` accepts `hnzOptOutReasonCode` (`patient-choice`, `patient-deceased`, `imported-external-consent`) and `$hnz-participation-status` returns it.
- **Linked patient participation snapshots:** `$hnz-participation-status` now returns `linkedPatientParticipation` across the patient's linked NHI group.
- **Enrolled vs. casual facility participation:** `$participate` accepts `enrolledPatient` to distinguish enrolled and casual facility participation.
- **Global participation status check (`$participation-status`):** Added a lightweight operation returning `hnzParticipationIndicator` (`true` when no global opt-out is recorded). See [participation status operation](./api.html#participation-status-operation).

#### Access verification

- **AuditEvent verification operations (draft):** Added `GET /AuditEvent/$verification-samples` and `POST /AuditEvent/$verification-submissions` for periodic access-verification reviews. See [access verification operations](./api.html#access-verification-operations).

#### Search and sorting

- **Default sort orders:** When `_sort` is omitted, primary-care searches return results ordered by `clinical-status,highlighted` for `Condition`, `clinical-status,criticality` for `AllergyIntolerance`, and `-effective` for `Observation`.
- **Additional sort fields:** Added sorting support for non-date fields on `Condition` and `AllergyIntolerance`, and `effective` and `issued` on `Observation`.
