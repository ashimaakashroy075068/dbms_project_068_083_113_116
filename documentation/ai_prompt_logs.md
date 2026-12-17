# AI prompt log (Appendix 2)

This is an initial log of actual project-related user prompts, retained to document assistance received. It is not a claim that planned database execution, validation or business analysis has already happened. Append new relevant prompts and how they were used as work progresses.

| Date | User prompt (verbatim or excerpt, identified) | Use of AI assistance |
|---|---|---|
| 2026-12-17 | "Now we move to our next team project, and it must be done in MySQL." (excerpt) | Defined the MySQL project workflow; user supplied the faculty brief for requirements. |
| 2026-12-17 | "Just like the last two assignments, we must create a new GitHub repository and track/document every step." | Proposed version-controlled folder structure and commit milestones. |
| 2026-12-17 | "I have not determined our business domain. Help me select a business domain." (excerpt) | Compared candidate business domains; recommended automobile aftersales for manageable relationships and business analysis. |
| 2026-12-17 | "Let's proceed with Automobile Aftersales Service Management and Business Analytics." | Selected domain and drafted preliminary seven-entity model. |
| 2026-12-17 | "There's no issue with our team having 4 members. Here's the repo link where I will be doing the MySQL project" (excerpt) | Recorded confirmed group composition and repository location; prepared proposed business context, BLD, problems and conceptual ERD for implementation. |

## Review policy

The group will review suggested design decisions, execute SQL in MySQL, verify actual outputs, record individual contributions and revise the documentation if implementation differs. AI-generated suggestions are not a substitute for database execution or evidence.

## Phase 3 update

| Date | User prompt (verbatim) | Use of AI assistance |
|---|---|---|
| 2026-12-17 | "I don't see the five files from the Phase 2 ZIP package you shared in the previous response. I couldn't check the version. Elaborate on it." | Re-shared design files and explained checking the MySQL Server version in Workbench. |
| 2026-12-17 | "The 5 files have been uploaded to GitHub and my MySQL version is 8.0.46" | Verified the repository file inventory and prepared MySQL-compatible DDL, physical design and a data dictionary. Actual SQL execution to be completed by the group. |

## Phase 4 update

| Date | User prompt (verbatim) | Use of AI assistance |
|---|---|---|
| 2026-12-17 | "proceed to **Phase 4 — Simulated Data Generation and Insertion**" | Prepared deterministic MySQL-only data insertion and transactional DML demonstration scripts, with generation assumptions, a pre-insert emptiness check and expected/actual verification commands. The student will run and capture the actual results. |

## Expanded dataset decision

| Date | User prompt (verbatim) | Use of AI assistance |
|---|---|---|
| 2026-12-17 | "proceed to **Phase 4 — Simulated Data Generation and Insertion. Does it sound reasonable to insert 20000 records across 10 catalogue services** ?" | Interpreted 20,000 as performed-service line items across 10 catalogue services, expanded the synthetic dataset to 35,660 total rows, increased technicians to 36 and updated generation scripts and the BLD. The earlier smaller seed is superseded, not an additional dataset. |

## Phase 5 transition

On 2026-12-17, the student supplied actual Workbench result screenshots for simulated insertion and the DML demonstration. AI reviewed the visible results, checked the repository file inventory and prepared a read-only validation and reconciliation script based on the schema and simulation. Validation execution and exported results remain the student's responsibility.

## Phase 5 completion and Phase 6 preparation

| Date | User prompt (verbatim or excerpt, identified) | Use of AI assistance |
|---|---|---|
| 2026-12-17 | "I don't understand which file to execute to get the reconciliation_baseline.csv file." (excerpt) | Identified the already exported second grid of 06_data_validation.sql as the reconciliation baseline; explained how to export the first grid. |
| 2026-12-17 | "Here is the requested file. Recheck my GitHub repo. I have replaced all the screenshots with the actual CSV files containing the outputs of the scripts." | Reviewed the actual validation export (32 PASS), verified the repository CSV results and finalised the validation notes. |
| 2026-12-17 | "Proceed to Phase 6." | Prepared nine read-only business queries and a tenth grouped-total reconciliation query, with an execution guide. The student will execute them and supply actual results for subsequent interpretation. |

## Phase 6 verification and Phase 7 interpretation

| Date | User prompt (verbatim or excerpt, identified) | Use of AI assistance |
|---|---|---|
| 2026-12-17 | "Uploading the 10 CSV output files. Haven't committed yet. Can you check if all the outputs are as expected, before I commit." | Reviewed actual Workbench Q01–Q10 exports, independently checked grouped totals against the verified baseline, and identified a synthetic technician-ID parity pattern as a limitation. |
| 2026-12-17 | "Please review the repo before we proceed to phase 7." | Verified GitHub inventory, output row counts and 43 PASS reconciliation results. |
| 2026-12-17 | "Proceed to **Phase 7 — Business Findings, Managerial Recommendations and Limitations**" | Interpreted actual simulated results for four documented business problems, separated findings from proposed actions and limitations, and drafted the findings/action-plan documentation and project README update. |
