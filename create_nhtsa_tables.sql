CREATE TABLE manufacturers (
    manufacturer_id NUMBER(10) PRIMARY KEY,
    manufacturer_name VARCHAR2(100 CHAR) NOT NULL
);

CREATE TABLE vehicles (
    vehicle_id NUMBER(10) PRIMARY KEY,
    manufacturer_id NUMBER(10) NOT NULL,
    make VARCHAR2(50 CHAR) NOT NULL,
    model VARCHAR2(256 CHAR) NOT NULL,
    model_year NUMBER(4) NOT NULL,
    CONSTRAINT fk_vehicle_manufacturer FOREIGN KEY (manufacturer_id)
        REFERENCES manufacturers(manufacturer_id),
    CONSTRAINT chk_vehicle_year CHECK (model_year BETWEEN 2006 AND 2011)
);

CREATE TABLE components (
    component_id NUMBER(10) PRIMARY KEY,
    component_name VARCHAR2(128 CHAR) NOT NULL
);

CREATE TABLE complaints (
    complaint_id VARCHAR2(9 CHAR) PRIMARY KEY,
    odi_number VARCHAR2(9 CHAR) NOT NULL,
    vehicle_id NUMBER(10) NOT NULL,
    component_id NUMBER(10) NOT NULL,
    crash CHAR(1),
    failure_date DATE,
    fire CHAR(1),
    injuries NUMBER(2),
    deaths NUMBER(2),
    state VARCHAR2(2 CHAR),
    received_date DATE,
    mileage NUMBER(7),
    occurrences NUMBER(4),
    CONSTRAINT fk_complaint_vehicle FOREIGN KEY (vehicle_id)
        REFERENCES vehicles(vehicle_id),
    CONSTRAINT fk_complaint_component FOREIGN KEY (component_id)
        REFERENCES components(component_id)
);

-- Run after importing all four CSV files.
SELECT 'MANUFACTURERS' AS table_name, COUNT(*) AS record_count FROM manufacturers
UNION ALL
SELECT 'VEHICLES', COUNT(*) FROM vehicles
UNION ALL
SELECT 'COMPONENTS', COUNT(*) FROM components
UNION ALL
SELECT 'COMPLAINTS', COUNT(*) FROM complaints;
