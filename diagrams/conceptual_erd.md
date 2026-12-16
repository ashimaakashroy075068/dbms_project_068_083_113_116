# Preliminary conceptual ERD

This is the proposed conceptual design pending physical table creation in MySQL. The final Workbench EER diagram will show actual attributes, primary keys, foreign keys and constraints. Each service job has one vehicle, workshop and allocated technician. An additional composite foreign key ensures its technician belongs to the same workshop.

```mermaid
erDiagram
    CUSTOMERS ||--o{ VEHICLES : owns
    VEHICLES ||--o{ SERVICE_JOBS : receives
    WORKSHOPS ||--o{ TECHNICIANS : employs
    WORKSHOPS ||--o{ SERVICE_JOBS : handles
    TECHNICIANS ||--o{ SERVICE_JOBS : assigned_to
    SERVICE_JOBS ||--o{ SERVICE_JOB_ITEMS : contains
    SERVICE_TYPES ||--o{ SERVICE_JOB_ITEMS : categorizes
```

A completed service job has 1-3 distinct performed service items; a cancelled job has none. This conditional constraint is not represented by static cardinality alone and will be explicitly checked.
