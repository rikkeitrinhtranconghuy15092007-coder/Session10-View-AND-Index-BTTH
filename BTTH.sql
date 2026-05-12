-- TẠO DATABASE
CREATE DATABASE IF NOT EXISTS Hospital_ER;
USE Hospital_ER;

-- TẠO BẢNG
CREATE TABLE Patients (
    Patient_ID CHAR(5) PRIMARY KEY,
    Full_Name VARCHAR(100) NOT NULL,
    Admission_Time DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Vitals_Logs (
    Log_ID INT AUTO_INCREMENT PRIMARY KEY,
    Patient_ID CHAR(5),
    Heart_Rate INT CHECK (Heart_Rate > 0),
    Blood_Pressure VARCHAR(20),
    Record_Time DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (Patient_ID) REFERENCES Patients(Patient_ID)
);

-- TẠO INDEX
CREATE INDEX idx_patient_recordtime 
ON Vitals_Logs (Patient_ID, Record_Time DESC);

-- DỮ LIỆU MẪU
INSERT INTO Patients (Patient_ID, Full_Name) VALUES 
('BN001', 'Nguyễn Văn An'),
('BN002', 'Trần Thị Bình'),
('BN003', 'Lê Văn Cường'),
('BN004', 'Phạm Thị Dung');

INSERT INTO Vitals_Logs (Patient_ID, Heart_Rate, Blood_Pressure, Record_Time) VALUES
('BN001', 85, '120/80', NOW() - INTERVAL 10 MINUTE),
('BN001', 135, '145/95', NOW() - INTERVAL 5 MINUTE),
('BN002', 65, '110/70', NOW() - INTERVAL 15 MINUTE),
('BN003', 45, '90/60', NOW() - INTERVAL 8 MINUTE);

-- TẠO VIEW DASHBOARD
CREATE VIEW ER_Dashboard_View AS
SELECT 
    p.Patient_ID,
    p.Full_Name,
    p.Admission_Time,
    COALESCE(v.Heart_Rate, 'Pending') AS Current_Heart_Rate,
    COALESCE(v.Blood_Pressure, 'Pending') AS Current_Blood_Pressure,
    COALESCE(v.Record_Time, p.Admission_Time) AS Last_Record_Time,
    CASE 
        WHEN v.Heart_Rate > 120 OR v.Heart_Rate < 50 THEN 'CRITICAL'
        WHEN v.Heart_Rate IS NULL THEN 'Pending'
        ELSE 'STABLE'
    END AS Urgency_Level
FROM Patients p
LEFT JOIN (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY Patient_ID ORDER BY Record_Time DESC) AS rn
    FROM Vitals_Logs
) v ON p.Patient_ID = v.Patient_ID AND v.rn = 1;

-- KIỂM TRA
SELECT * FROM ER_Dashboard_View 
ORDER BY Urgency_Level DESC, Last_Record_Time DESC;