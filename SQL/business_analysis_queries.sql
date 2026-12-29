-- check the loaded tables

SELECT 'patients' AS table_name, COUNT(*) AS total_rows FROM patients
UNION ALL
SELECT 'encounters', COUNT(*) FROM encounters
UNION ALL
SELECT 'departments', COUNT(*) FROM departments
UNION ALL
SELECT 'doctors', COUNT(*) FROM doctors
UNION ALL
SELECT 'diagnoses', COUNT(*) FROM diagnoses
UNION ALL
SELECT 'admissions', COUNT(*) FROM admissions
UNION ALL
SELECT 'lab_orders', COUNT(*) FROM lab_orders
UNION ALL
SELECT 'lab_results', COUNT(*) FROM lab_results
UNION ALL
SELECT 'medications', COUNT(*) FROM medications
UNION ALL
SELECT 'bed_allocation', COUNT(*) FROM bed_allocation
UNION ALL
SELECT 'staffing', COUNT(*) FROM staffing
UNION ALL
SELECT 'billing', COUNT(*) FROM billing;


-- Primary key Constraints
ALTER TABLE patients
ADD CONSTRAINT pk_patients PRIMARY KEY ("Patient_ID");

ALTER TABLE encounters
ADD CONSTRAINT pk_encounters PRIMARY KEY ("Encounter_ID");

ALTER TABLE departments
ADD CONSTRAINT pk_departments PRIMARY KEY ("Department_ID");

ALTER TABLE doctors
ADD CONSTRAINT pk_doctors PRIMARY KEY ("Doctor_ID");

ALTER TABLE diagnoses
ADD CONSTRAINT pk_diagnoses PRIMARY KEY ("Diagnosis_ID");

ALTER TABLE admissions
ADD CONSTRAINT pk_admissions PRIMARY KEY ("Admission_ID");

ALTER TABLE lab_orders
ADD CONSTRAINT pk_lab_orders PRIMARY KEY ("Lab_Order_ID");

ALTER TABLE lab_results
ADD CONSTRAINT pk_lab_results PRIMARY KEY ("Result_ID");

ALTER TABLE medications
ADD CONSTRAINT pk_medications PRIMARY KEY ("Medication_Record_ID");

ALTER TABLE bed_allocation
ADD CONSTRAINT pk_bed_allocation PRIMARY KEY ("Bed_Allocation_ID");

ALTER TABLE staffing
ADD CONSTRAINT pk_staffing PRIMARY KEY ("Staffing_Snapshot_ID");

ALTER TABLE billing
ADD CONSTRAINT pk_billing PRIMARY KEY ("Bill_ID");

-- Foreign key Constraints
ALTER TABLE encounters
ADD CONSTRAINT fk_encounters_patients
FOREIGN KEY ("Patient_ID") REFERENCES patients("Patient_ID");

ALTER TABLE encounters
ADD CONSTRAINT fk_encounters_departments
FOREIGN KEY ("Department_ID") REFERENCES departments("Department_ID");

ALTER TABLE encounters
ADD CONSTRAINT fk_encounters_doctors
FOREIGN KEY ("Doctor_ID") REFERENCES doctors("Doctor_ID");

ALTER TABLE doctors
ADD CONSTRAINT fk_doctors_departments
FOREIGN KEY ("Department_ID") REFERENCES departments("Department_ID");

ALTER TABLE diagnoses
ADD CONSTRAINT fk_diagnoses_encounters
FOREIGN KEY ("Encounter_ID") REFERENCES encounters("Encounter_ID");

ALTER TABLE admissions
ADD CONSTRAINT fk_admissions_encounters
FOREIGN KEY ("Encounter_ID") REFERENCES encounters("Encounter_ID");

ALTER TABLE lab_orders
ADD CONSTRAINT fk_lab_orders_encounters
FOREIGN KEY ("Encounter_ID") REFERENCES encounters("Encounter_ID");

ALTER TABLE lab_results
ADD CONSTRAINT fk_lab_results_orders
FOREIGN KEY ("Lab_Order_ID") REFERENCES lab_orders("Lab_Order_ID");

ALTER TABLE medications
ADD CONSTRAINT fk_medications_encounters
FOREIGN KEY ("Encounter_ID") REFERENCES encounters("Encounter_ID");

ALTER TABLE bed_allocation
ADD CONSTRAINT fk_bed_allocation_admissions
FOREIGN KEY ("Admission_ID") REFERENCES admissions("Admission_ID");

ALTER TABLE staffing
ADD CONSTRAINT fk_staffing_departments
FOREIGN KEY ("Department_ID") REFERENCES departments("Department_ID");

ALTER TABLE billing
ADD CONSTRAINT fk_billing_encounters
FOREIGN KEY ("Encounter_ID") REFERENCES encounters("Encounter_ID");


-- =====================================
-- 3: SQL BUSINESS ANALYSIS
-- =====================================
------------------------------------------------
--Phase1 - Patient Volume & Department Workload
------------------------------------------------
-- 1.1: Total Unique Patients

SELECT
    COUNT(DISTINCT "Patient_ID") AS total_unique_patients
FROM patients;

--1.2: Total Patient Encounters

SELECT
    COUNT("Encounter_ID") AS total_encounters
FROM encounters;

-- 1.3: Encounter Distribution by Visit Type

SELECT
    "Visit_Type",
    COUNT(*) AS total_encounters,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage
FROM encounters
GROUP BY "Visit_Type"
ORDER BY total_encounters DESC;

-- 1.4: Encounter Status Distribution

SELECT
    "Encounter_Status",
    COUNT(*) AS total_encounters,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage
FROM encounters
GROUP BY "Encounter_Status"
ORDER BY total_encounters DESC;

-- 1.5: Monthly Patient Encounter Trend

SELECT
    DATE_TRUNC('month', "Visit_Date") AS encounter_month,
    COUNT(*) AS total_encounters
FROM encounters
GROUP BY DATE_TRUNC('month', "Visit_Date")
ORDER BY encounter_month;

-- 1.6: Department-wise Encounter Analysis

SELECT
    d."Department_Name",
    COUNT(e."Encounter_ID") AS total_encounters,
    ROUND(
        COUNT(e."Encounter_ID") * 100.0 /
        SUM(COUNT(e."Encounter_ID")) OVER (),
        2
    ) AS percentage
FROM encounters e
JOIN departments d
    ON e."Department_ID" = d."Department_ID"
GROUP BY d."Department_Name"
ORDER BY total_encounters DESC;
-- ==========================================
--Phase 2: Waiting Time & Patient Flow
--===========================================
--2.1: Overall Avg waiting time

SELECT
    COUNT(*) AS total_encounters,
    ROUND(AVG("Waiting_Time_Minutes"), 2) AS average_waiting_time,
    MIN("Waiting_Time_Minutes") AS minimum_waiting_time,
    MAX("Waiting_Time_Minutes") AS maximum_waiting_time
FROM encounters;

-- 2.2: Department-wise Average Waiting Time Analysis

SELECT
    d."Department_Name",
    COUNT(e."Encounter_ID") AS total_encounters,
    ROUND(AVG(e."Waiting_Time_Minutes"), 2)
        AS average_waiting_time,
    MAX(e."Waiting_Time_Minutes")
        AS maximum_waiting_time
FROM encounters e
JOIN departments d
    ON e."Department_ID" = d."Department_ID"
GROUP BY d."Department_Name"
ORDER BY average_waiting_time DESC;

-- 2.3: Long Waiting Cases Analysis

SELECT
    "Long_Wait_Flag",
    COUNT(*) AS total_encounters,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage
FROM encounters
GROUP BY "Long_Wait_Flag"
ORDER BY total_encounters DESC;
--2.4: Department-wise Long Waiting Cases Analysis

SELECT
    d."Department_Name",
    COUNT(*) AS total_encounters,
    COUNT(*) FILTER (
        WHERE e."Long_Wait_Flag" = 'Yes'
    ) AS long_wait_cases,
    ROUND(
        COUNT(*) FILTER (
            WHERE e."Long_Wait_Flag" = 'Yes'
        ) * 100.0 / COUNT(*),
        2
    ) AS long_wait_percentage
FROM encounters e
JOIN departments d
    ON e."Department_ID" = d."Department_ID"
GROUP BY d."Department_Name"
ORDER BY long_wait_cases DESC;

-- 2.5: Department-wise In-Progress Encounter Analysis

SELECT
    d."Department_Name",
    COUNT(e."Encounter_ID") AS total_encounters,
    COUNT(*) FILTER (
        WHERE e."Encounter_Status" = 'In Progress'
    ) AS in_progress_encounters,
    ROUND(
        COUNT(*) FILTER (
            WHERE e."Encounter_Status" = 'In Progress'
        ) * 100.0 / COUNT(*),
        2
    ) AS in_progress_percentage
FROM encounters e
JOIN departments d
    ON e."Department_ID" = d."Department_ID"
GROUP BY d."Department_Name"
ORDER BY in_progress_encounters DESC;

-- 2.6: Patient Flow Bottleneck Identification

SELECT
    d."Department_Name",
    COUNT(e."Encounter_ID") AS total_encounters,
    ROUND(AVG(e."Waiting_Time_Minutes"), 2)
        AS average_waiting_time,
    COUNT(*) FILTER (
        WHERE e."Long_Wait_Flag" = 'Yes'
    ) AS long_wait_cases,
    ROUND(
        COUNT(*) FILTER (
            WHERE e."Long_Wait_Flag" = 'Yes'
        ) * 100.0 / COUNT(*),
        2
    ) AS long_wait_percentage,
    COUNT(*) FILTER (
        WHERE e."Encounter_Status" = 'In Progress'
    ) AS in_progress_encounters
FROM encounters e
JOIN departments d
    ON e."Department_ID" = d."Department_ID"
GROUP BY d."Department_Name"
ORDER BY
    long_wait_cases DESC,
    average_waiting_time DESC;

-- ======================================================================
--    Phase 3 – Admission & Discharge Analysis
-- ======================================================================

-- 3.1: Total Admission Analysis

SELECT
    COUNT("Admission_ID") AS total_admissions
FROM admissions;
-- 3.2: Patient Discharge Analysis

SELECT
    COUNT(*) AS total_admissions,
    COUNT(*) FILTER (
        WHERE "Discharge_Date" IS NOT NULL
    ) AS discharged_patients,
    COUNT(*) FILTER (
        WHERE "Discharge_Date" IS NULL
    ) AS not_yet_discharged
FROM admissions;
-- 3.3: Average Length of Stay Analysis

SELECT
    COUNT("Admission_ID") AS total_admissions,
    ROUND(AVG("Length_of_Stay_Days"), 2)
        AS average_length_of_stay,
    MIN("Length_of_Stay_Days") AS minimum_stay_days,
    MAX("Length_of_Stay_Days") AS maximum_stay_days
FROM admissions;
-- 3.4: Long-Stay Patient Analysis

SELECT
    "Long_Stay_Flag",
    COUNT(*) AS total_patients,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage
FROM admissions
GROUP BY "Long_Stay_Flag"
ORDER BY total_patients DESC;
-- 3.5: Discharge Status Analysis

SELECT
    "Discharge_Status",
    COUNT("Admission_ID") AS total_patients,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage
FROM admissions
GROUP BY "Discharge_Status"
ORDER BY total_patients DESC;

-- =====================================
-- Phase 4 – Bed Utilization Analysis
-- =====================================

-- 4.1:Ward Wise bed allocation
 
-- 4.1.1: Total Bed Allocation Analysis
SELECT
    COUNT("Bed_Allocation_ID") AS total_bed_allocations,
    COUNT(DISTINCT "Bed_ID") AS unique_beds,
    COUNT(DISTINCT "Admission_ID") AS admissions_with_bed_allocation
FROM bed_allocation;

-- 4.1.2: Ward-wise Bed Allocation Analysis
SELECT
    "Ward_Name",
    COUNT("Bed_Allocation_ID") AS total_allocations,
    COUNT(DISTINCT "Admission_ID") AS total_admissions
FROM bed_allocation
GROUP BY "Ward_Name"
ORDER BY total_allocations DESC;
-- 4.1.3: Ward-wise Unique Bed Analysis
SELECT
    "Ward_Name",
    COUNT(DISTINCT "Bed_ID") AS unique_beds
FROM bed_allocation
GROUP BY "Ward_Name"
ORDER BY unique_beds DESC;
-- 4.1.4: Overall Unique Bed Analysis
SELECT
    COUNT(DISTINCT ("Ward_Name", "Bed_ID")) AS total_unique_ward_beds
FROM bed_allocation;

-- 4.2 – Bed Occupancy and Availability.

-- 4.2.1: Monthly Bed Occupancy Snapshot
WITH month_ends AS (
    SELECT
        (
            DATE_TRUNC('month', d)::DATE
            + INTERVAL '1 month'
            - INTERVAL '1 day'
        )::DATE AS snapshot_date
    FROM GENERATE_SERIES(
        DATE '2024-01-01',
        DATE '2025-12-01',
        INTERVAL '1 month'
    ) AS d
)
SELECT
    m.snapshot_date,
    COUNT(DISTINCT (b."Ward_Name", b."Bed_ID")) AS occupied_beds
FROM month_ends m
LEFT JOIN bed_allocation b
    ON b."Start_Date" <= m.snapshot_date
   AND b."End_Date" >= m.snapshot_date
GROUP BY m.snapshot_date
ORDER BY m.snapshot_date;
-- 4.2.2: Ward-wise Occupied Beds
SELECT
    "Ward_Name",
    COUNT(DISTINCT "Bed_ID") AS occupied_beds
FROM bed_allocation
WHERE "Start_Date" <= DATE '2025-12-31'
  AND "End_Date" >= DATE '2025-12-31'
GROUP BY "Ward_Name"
ORDER BY occupied_beds DESC;
-- 4.2.3: Ward-wise Bed Availability
WITH bed_inventory AS (
    SELECT
        "Ward_Name",
        COUNT(DISTINCT "Bed_ID") AS total_beds
    FROM bed_allocation
    GROUP BY "Ward_Name"
),
occupied_beds AS (
    SELECT
        "Ward_Name",
        COUNT(DISTINCT "Bed_ID") AS occupied_beds
    FROM bed_allocation
    WHERE "Start_Date" <= DATE '2025-12-31'
      AND "End_Date" >= DATE '2025-12-31'
    GROUP BY "Ward_Name"
)
SELECT
    i."Ward_Name",
    i.total_beds,
    COALESCE(o.occupied_beds, 0) AS occupied_beds,
    i.total_beds - COALESCE(o.occupied_beds, 0) AS estimated_available_beds
FROM bed_inventory i
LEFT JOIN occupied_beds o
    ON i."Ward_Name" = o."Ward_Name"
ORDER BY i."Ward_Name";

-- 4.3 – Bed Utilization Rate
-- 4.3.1: Overall Bed Utilization Rate
SELECT
    766 AS total_beds,
    COUNT(DISTINCT ("Ward_Name", "Bed_ID")) AS occupied_beds,
    ROUND(
        COUNT(DISTINCT ("Ward_Name", "Bed_ID")) * 100.0 / 766,
        2
    ) AS bed_utilization_percentage
FROM bed_allocation
WHERE "Start_Date" <= DATE '2025-12-31'
  AND "End_Date" >= DATE '2025-12-31';
  -- 4.3.2: Ward-wise Bed Utilization Rate
WITH bed_inventory AS (
    SELECT
        "Ward_Name",
        COUNT(DISTINCT "Bed_ID") AS total_beds
    FROM bed_allocation
    GROUP BY "Ward_Name"
),
occupied_beds AS (
    SELECT
        "Ward_Name",
        COUNT(DISTINCT "Bed_ID") AS occupied_beds
    FROM bed_allocation
    WHERE "Start_Date" <= DATE '2025-12-31'
      AND "End_Date" >= DATE '2025-12-31'
    GROUP BY "Ward_Name"
)
SELECT
    i."Ward_Name",
    i.total_beds,
    COALESCE(o.occupied_beds, 0) AS occupied_beds,
    ROUND(
        COALESCE(o.occupied_beds, 0) * 100.0 / i.total_beds,
        2
    ) AS utilization_percentage
FROM bed_inventory i
LEFT JOIN occupied_beds o
    ON i."Ward_Name" = o."Ward_Name"
ORDER BY utilization_percentage DESC;

-- ========================================
-- Phase 5 – Staffing & Workforce Analysis
-- ========================================

-- 5.1: Department-wise Staff Availability
SELECT
    d."Department_Name",
    s."Snapshot_Month",
    s."Doctors_On_Duty",
    s."Nurses_On_Duty",
    s."Support_Staff_On_Duty"
FROM staffing s
JOIN departments d
    ON s."Department_ID" = d."Department_ID"
ORDER BY
    d."Department_Name",
    s."Snapshot_Month";

	-- 5.2: Patient-to-Doctor Workload
WITH monthly_patients AS (
    SELECT
        "Department_ID",
        DATE_TRUNC('month', "Visit_Date")::DATE AS visit_month,
        COUNT("Encounter_ID") AS total_patients
    FROM encounters
    GROUP BY
        "Department_ID",
        DATE_TRUNC('month', "Visit_Date")::DATE
)
SELECT
    d."Department_Name",
    p.visit_month,
    p.total_patients,
    s."Doctors_On_Duty",
    ROUND(
        p.total_patients::NUMERIC /
        NULLIF(s."Doctors_On_Duty", 0),
        2
    ) AS patients_per_doctor
FROM monthly_patients p
JOIN staffing s
    ON p."Department_ID" = s."Department_ID"
   AND p.visit_month = DATE_TRUNC('month', s."Snapshot_Month")::DATE
JOIN departments d
    ON p."Department_ID" = d."Department_ID"
ORDER BY
    p.visit_month,
    patients_per_doctor DESC;

	-- 5.3: Patient-to-Nurse Workload
WITH monthly_patients AS (
    SELECT
        "Department_ID",
        DATE_TRUNC('month', "Visit_Date")::DATE AS visit_month,
        COUNT("Encounter_ID") AS total_patients
    FROM encounters
    GROUP BY
        "Department_ID",
        DATE_TRUNC('month', "Visit_Date")::DATE
)
SELECT
    d."Department_Name",
    p.visit_month,
    p.total_patients,
    s."Nurses_On_Duty",
    ROUND(
        p.total_patients::NUMERIC /
        NULLIF(s."Nurses_On_Duty", 0),
        2
    ) AS patients_per_nurse
FROM monthly_patients p
JOIN staffing s
    ON p."Department_ID" = s."Department_ID"
   AND p.visit_month = DATE_TRUNC('month', s."Snapshot_Month")::DATE
JOIN departments d
    ON p."Department_ID" = d."Department_ID"
ORDER BY
    p.visit_month,
    patients_per_nurse DESC;

	-- 5.4: Staffing vs Patient Demand Analysis
WITH monthly_patients AS (
    SELECT
        "Department_ID",
        DATE_TRUNC('month', "Visit_Date")::DATE AS visit_month,
        COUNT("Encounter_ID") AS total_patients
    FROM encounters
    GROUP BY
        "Department_ID",
        DATE_TRUNC('month', "Visit_Date")::DATE
)
SELECT
    d."Department_Name",
    p.visit_month,
    p.total_patients,
    s."Doctors_On_Duty",
    s."Nurses_On_Duty",
    s."Support_Staff_On_Duty",
    ROUND(
        p.total_patients::NUMERIC /
        NULLIF(s."Doctors_On_Duty", 0),
        2
    ) AS patients_per_doctor,
    ROUND(
        p.total_patients::NUMERIC /
        NULLIF(s."Nurses_On_Duty", 0),
        2
    ) AS patients_per_nurse
FROM monthly_patients p
JOIN staffing s
    ON p."Department_ID" = s."Department_ID"
   AND p.visit_month = DATE_TRUNC('month', s."Snapshot_Month")::DATE
JOIN departments d
    ON p."Department_ID" = d."Department_ID"
ORDER BY
    p.visit_month,
    p.total_patients DESC;

-- =========================================
-- Phase 6 – Resource Optimization Analysis
-- =========================================

-- 6.1: High Workload Departments
WITH department_demand AS (
    SELECT
        "Department_ID",
        COUNT("Encounter_ID") AS total_encounters,
        ROUND(AVG("Waiting_Time_Minutes"), 2) AS avg_waiting_time,
        COUNT(*) FILTER (
            WHERE "Long_Wait_Flag" = 'Yes'
        ) AS long_wait_cases
    FROM encounters
    GROUP BY "Department_ID"
),
department_staff AS (
    SELECT
        "Department_ID",
        ROUND(AVG("Doctors_On_Duty"), 2) AS avg_doctors,
        ROUND(AVG("Nurses_On_Duty"), 2) AS avg_nurses,
        ROUND(AVG("Support_Staff_On_Duty"), 2) AS avg_support_staff
    FROM staffing
    GROUP BY "Department_ID"
)
SELECT
    d."Department_Name",
    dd.total_encounters,
    dd.avg_waiting_time,
    dd.long_wait_cases,
    ds.avg_doctors,
    ds.avg_nurses,
    ds.avg_support_staff,
    ROUND(
        dd.total_encounters::NUMERIC /
        NULLIF(ds.avg_doctors, 0), 2
    ) AS encounters_per_avg_doctor,
    ROUND(
        dd.total_encounters::NUMERIC /
        NULLIF(ds.avg_nurses, 0), 2
    ) AS encounters_per_avg_nurse
FROM department_demand dd
JOIN department_staff ds
    ON dd."Department_ID" = ds."Department_ID"
JOIN departments d
    ON dd."Department_ID" = d."Department_ID"
ORDER BY dd.total_encounters DESC;

-- 6.2: Waiting Time and Resource Pressure
WITH department_metrics AS (
    SELECT
        "Department_ID",
        COUNT(*) AS total_encounters,
        ROUND(AVG("Waiting_Time_Minutes"), 2) AS avg_waiting_time,
        COUNT(*) FILTER (
            WHERE "Long_Wait_Flag" = 'Yes'
        ) AS long_wait_cases,
        ROUND(
            100.0 * COUNT(*) FILTER (
                WHERE "Long_Wait_Flag" = 'Yes'
            ) / NULLIF(COUNT(*), 0), 2
        ) AS long_wait_percentage
    FROM encounters
    GROUP BY "Department_ID"
),
staff_metrics AS (
    SELECT
        "Department_ID",
        ROUND(AVG("Doctors_On_Duty"), 2) AS avg_doctors,
        ROUND(AVG("Nurses_On_Duty"), 2) AS avg_nurses
    FROM staffing
    GROUP BY "Department_ID"
)
SELECT
    d."Department_Name",
    dm.total_encounters,
    dm.avg_waiting_time,
    dm.long_wait_cases,
    dm.long_wait_percentage,
    sm.avg_doctors,
    sm.avg_nurses,
    ROUND(
        dm.total_encounters::NUMERIC /
        NULLIF(sm.avg_doctors, 0), 2
    ) AS encounters_per_avg_doctor,
    ROUND(
        dm.total_encounters::NUMERIC /
        NULLIF(sm.avg_nurses, 0), 2
    ) AS encounters_per_avg_nurse
FROM department_metrics dm
JOIN staff_metrics sm
    ON dm."Department_ID" = sm."Department_ID"
JOIN departments d
    ON dm."Department_ID" = d."Department_ID"
ORDER BY
    dm.avg_waiting_time DESC,
    dm.long_wait_percentage DESC;
	-- 6.3: Bed and Staffing Imbalance

WITH ward_beds AS (
    SELECT
        "Ward_Name",
        COUNT(DISTINCT "Bed_ID") AS observed_beds,
        COUNT(DISTINCT ("Ward_Name", "Bed_ID")) FILTER (
            WHERE "Start_Date" <= DATE '2025-12-31'
              AND "End_Date" >= DATE '2025-12-31'
        ) AS occupied_beds
    FROM bed_allocation
    GROUP BY "Ward_Name"
),
department_staff AS (
    SELECT
        d."Department_Name",
        ROUND(AVG(s."Doctors_On_Duty"), 2) AS avg_doctors,
        ROUND(AVG(s."Nurses_On_Duty"), 2) AS avg_nurses,
        ROUND(AVG(s."Support_Staff_On_Duty"), 2) AS avg_support_staff
    FROM staffing s
    JOIN departments d
        ON s."Department_ID" = d."Department_ID"
    GROUP BY d."Department_Name"
)
SELECT
    'Ward' AS resource_type,
    wb."Ward_Name" AS resource_name,
    wb.observed_beds AS capacity_or_staff_count,
    wb.occupied_beds AS occupied_or_demand_count,
    wb.observed_beds - wb.occupied_beds AS available_count,
    ROUND(
        100.0 * wb.occupied_beds /
        NULLIF(wb.observed_beds, 0), 2
    ) AS utilization_percentage
FROM ward_beds wb
UNION ALL
SELECT
    'Department Staff' AS resource_type,
    ds."Department_Name" AS resource_name,
    ROUND(ds.avg_doctors + ds.avg_nurses + ds.avg_support_staff, 2),
    NULL::NUMERIC,
    NULL::NUMERIC,
    NULL::NUMERIC
FROM department_staff ds
ORDER BY resource_type, resource_name;