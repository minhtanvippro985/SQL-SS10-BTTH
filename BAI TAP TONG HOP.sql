CREATE DATABASE SSSS;
USE SSSS;


CREATE TABLE Patients (
    Patient_ID CHAR(5) PRIMARY KEY,
    Full_Name VARCHAR(100) NOT NULL,
    Admission_Time DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Vitals_Logs (
    Log_ID INT AUTO_INCREMENT PRIMARY KEY,
    Patient_ID CHAR(5),
    Heart_Rate INT CHECK (Heart_Rate > 0),
    Blood_Pressure VARCHAR(10),
    Record_Time DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (Patient_ID) REFERENCES Patients(Patient_ID)
);

INSERT INTO Patients (Patient_ID, Full_Name)
VALUES 
('BN001', 'Nguyen Van A'),
('BN002', 'Tran Thi B'),
('BN003', 'Le Van C');

INSERT INTO Vitals_Logs (Patient_ID, Heart_Rate, Blood_Pressure)
VALUES
('BN001', 72, '120/80'),
('BN001', 75, '118/79'),
('BN002', 80, '130/85'),
('BN003', 65, '110/70');



CREATE VIEW  patientView AS
(
 SELECT P.Patient_ID , V.Record_Time 
 FROM  Patients P
 JOIN Vitals_Logs V ON P.Patient_ID = V.Patient_ID
 );
 
 SELECT * FROM patientView;
 
 

-- Tạo View Dashboard hiển thị trạng thái cấp cứu và xử lý dữ liệu trống
CREATE OR REPLACE VIEW ER_Dashboard_View AS
SELECT 
    p.Patient_ID,
    p.Full_Name,
    COALESCE(CAST(v.Heart_Rate AS CHAR), 'Pending') AS Current_Heart_Rate,
    v.Blood_Pressure,
    v.Record_Time AS Last_Update,
    CASE 
        WHEN v.Heart_Rate > 120 OR v.Heart_Rate < 50 THEN 'CRITICAL'
        ELSE 'STABLE'
    END AS Urgency_Level
FROM Patients p
LEFT JOIN Vitals_Logs v ON p.Patient_ID = v.Patient_ID 
AND v.Record_Time = (SELECT MAX(Record_Time) FROM Vitals_Logs WHERE Patient_ID = p.Patient_ID);

SELECT * FROM ER_Dashboard_View;


UPDATE ER_Dashboard_View SET Current_Heart_Rate = '100' WHERE Patient_ID = 'BN001';

