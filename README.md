# Niramaya

Every record. Every language. One safe decision.

Niramaya is a clinic assistant built as a capstone project at Thapar Institute of Engineering and Technology, Patiala (CPG 2026-28). A patient keeps their records in one place, in their own language, and shows a QR code at the clinic. A desk device scans it, the doctor's screen loads the history, and the consultation is transcribed live. Prescriptions are checked for drug interactions, duplicates, dose limits and allergies before they are signed, and the doctor can ask the record questions and get answers with citations, or a refusal when the record has no evidence.

## Repository layout

| Folder | What it is | Stack |
|---|---|---|
| [`api`](api) | Backend and system of record: auth, consent, consults, prescriptions, drug safety, cited RAG, patient graph, device protocol | Python, FastAPI, PostgreSQL with pgvector, Neo4j |
| [`web`](web) | Doctor dashboard | Next.js, TypeScript |
| [`admin`](admin) | Admin and management console: staff, approvals, audit, devices | Next.js, TypeScript |
| [`ios`](ios) | Patient app | SwiftUI, HealthKit |
| [`bot`](bot) | Telegram patient bot | TypeScript, grammY |
| [`firmware`](firmware) | Desk device (QR scan, document photo) and a simulator | ESP32-S3, PlatformIO, C++ |
| [`infra`](infra) | AWS deployment | Terraform, docker compose |

Each folder has its own README with setup and run instructions. The clients hold no clinical logic: the API decides, and every patient data read is consent checked and audited.

## Team

| Name | Roll number |
|---|---|
| Om Rajpal | 102316071 |
| Jasvin Taneja | 102316031 |
| Dhruv Gupta | 102316116 |
| Mudrika Kumawat | 102316046 |
| Jasleen Kaur | 102316052 |

Mentor: Dr. Payal Mittal.

Decision support only. All patient records are synthetic.
