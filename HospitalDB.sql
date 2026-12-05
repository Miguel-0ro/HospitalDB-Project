-- Hospital management database (MySQL 8.0.16 or later)

CREATE DATABASE IF NOT EXISTS HospitalDB;
USE HospitalDB;

CREATE TABLE Department (
    DeptId           INT AUTO_INCREMENT PRIMARY KEY,
    DeptName         VARCHAR(100) NOT NULL UNIQUE,
    BuildingLocation VARCHAR(100)
);

CREATE TABLE Employee (
    StaffId   INT AUTO_INCREMENT PRIMARY KEY,
    FirstName VARCHAR(50) NOT NULL,
    LastName  VARCHAR(50) NOT NULL,
    Specialty VARCHAR(100),
    DeptId    INT NOT NULL,
    FOREIGN KEY (DeptId) REFERENCES Department(DeptId)
);

CREATE TABLE Patient (
    PatientId INT AUTO_INCREMENT PRIMARY KEY,
    FirstName VARCHAR(50) NOT NULL,
    LastName  VARCHAR(50) NOT NULL,
    DOB       DATE NOT NULL,
    Phone     VARCHAR(20),
    Address   VARCHAR(255)
);

CREATE TABLE RoomType (
    RoomTypeId INT AUTO_INCREMENT PRIMARY KEY,
    TypeName   VARCHAR(50) NOT NULL UNIQUE,
    DailyRate  DECIMAL(10,2) NOT NULL,
    CHECK (DailyRate >= 0)
);

CREATE TABLE Room (
    RoomId     INT AUTO_INCREMENT PRIMARY KEY,
    RoomNumber VARCHAR(10) NOT NULL UNIQUE,
    RoomTypeId INT NOT NULL,
    Status     VARCHAR(20) NOT NULL DEFAULT 'Available',
    FOREIGN KEY (RoomTypeId) REFERENCES RoomType(RoomTypeId)
);

CREATE TABLE Admission (
    AdmissionId   INT AUTO_INCREMENT PRIMARY KEY,
    PatientId     INT NOT NULL,
    RoomId        INT NOT NULL,
    AdmissionDate DATETIME NOT NULL,
    DischargeDate DATETIME NULL,          -- NULL while still admitted
    UNIQUE (AdmissionId, PatientId),      -- target for Billing's foreign key
    FOREIGN KEY (PatientId) REFERENCES Patient(PatientId),
    FOREIGN KEY (RoomId) REFERENCES Room(RoomId),
    CHECK (DischargeDate IS NULL OR DischargeDate >= AdmissionDate)
);

CREATE TABLE Billing (
    BillId        INT AUTO_INCREMENT PRIMARY KEY,
    PatientId     INT NOT NULL,
    AdmissionId   INT NOT NULL UNIQUE,    -- one bill per admission
    Total         DECIMAL(10,2) NOT NULL,
    PaymentStatus VARCHAR(20) NOT NULL DEFAULT 'Unpaid',
    FOREIGN KEY (PatientId) REFERENCES Patient(PatientId),
    -- the bill's patient must be the admission's patient
    FOREIGN KEY (AdmissionId, PatientId) REFERENCES Admission(AdmissionId, PatientId),
    CHECK (Total >= 0)
);

CREATE TABLE MedicalRecord (
    RecordId  INT AUTO_INCREMENT PRIMARY KEY,
    PatientId INT NOT NULL,
    StaffId   INT NOT NULL,
    Diagnosis TEXT,
    Treatment TEXT,
    FOREIGN KEY (PatientId) REFERENCES Patient(PatientId),
    FOREIGN KEY (StaffId) REFERENCES Employee(StaffId)
);

-- Resolves the many-to-many "Schedules" relationship
CREATE TABLE Appointment (
    AppointmentId       INT AUTO_INCREMENT PRIMARY KEY,
    PatientId           INT NOT NULL,
    StaffId             INT NOT NULL,
    AppointmentDateTime DATETIME NOT NULL,
    ReasonForVisit      VARCHAR(255),
    FOREIGN KEY (PatientId) REFERENCES Patient(PatientId),
    FOREIGN KEY (StaffId) REFERENCES Employee(StaffId)
);







