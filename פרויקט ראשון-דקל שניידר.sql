-------------------------------פרויקט ראשון- דקל שניידר-----------------------
/*
הפרויקט מתאר מחסן של חברה המייצרת חומרי אריזה מיוחדים 
החברה עושה שימוש בחומרי גלם המגיעים במכולות ומאוחסנים במחסן
פרויקט זה שם דגש על הנושאים הקשורים למחסן עצמו
*/

USE master
GO

IF EXISTS (SELECT * FROM SYSDATABASES WHERE NAME= 'DEKEL_PROJECT')
			DROP DATABASE DEKEL_PROJECT;

GO

CREATE DATABASE DEKEL_PROJECT;

GO

USE DEKEL_PROJECT;
GO

/*
טבלת עובדים 
יצירת טבלת עובדים
הכנסת נתונים יבשים על העובדים בחברה, מחולקים לשלוש מחלקות
*/

CREATE TABLE TAD_employee
(
	employee_id INT IDENTITY (1,1),
	employee_FirstName NVARCHAR (20) NOT NULL,
	employee_LastName NVARCHAR (20) NOT NULL,
	hire_date DATETIME DEFAULT GETDATE(), 
	birthday DATE, 
	residence NVARCHAR (100), 
	task NVARCHAR (50), 
	department NVARCHAR (30), 
	salary MONEY ,  
	CONSTRAINT TAD_employee_empID_PK  PRIMARY KEY (employee_id),
	CONSTRAINT TAD_employee_BDay_CK CHECK (birthday<GETDATE()),
	CONSTRAINT TAD_employee_HDate_CK CHECK (hire_date<=GETDATE()),
	CONSTRAINT TAD_employee_salary_CK CHECK (salary>=7500)
);

GO

--הכנסת ערכים 

INSERT INTO TAD_employee (
							employee_FirstName, 
							employee_LastName, 
							hire_date, 
							birthday, 
							residence, 
							task, 
							department, 
							salary
							)    

VALUES  ('adam', 'brown', '2005-10-12', '1990-08-04', 'sderot', 'forklift driver', 'warehouse', 9800),
		('oliver', 'jones', '2000-09-06', '1985-11-17', 'kiryat gat', 'receptionist', 'warehouse', 10200), 
		('owen', 'garcia', '2013-03-22', '1996-12-12', 'ashkelon', 'general', 'production', 9500),
		('eli', 'miler', '2013-10-26', '1984-08-09', 'beer sheva', 'manager', 'management', 22000),
		('amir', 'davis', '2000-01-04', '1987-11-03', 'tel aviv', 'forklift driver', 'production', 9800),
		('asher', 'rodriguze', '2000-01-04', '1986-07-13', 'beer sheva', 'general', 'production', 9500),
		('brooks', 'martinez', '2000-01-04', '1978-05-18', 'beer sheva', 'forklift driver', 'warehouse', 9800),
		('braxton', 'hernandez', '2000-01-04', '1984-02-12', 'sderot', 'general' , 'planning', 14000),
		('giovani', 'lopez', '2016-07-08', '2000-02-15', 'sderot', 'forklift driver', 'warehouse', 9800),
		('jhon', 'gonzalez', '2016-01-14', '1983-08-17', 'tel aviv', 'manager', 'management', 18000),
		('james', 'wilson', '2016-01-14', '1986-06-25', 'beer sheva', 'forklift driver', 'warehouse', 9800),
		('gael', 'anderson', '2016-01-14', '1983-05-05', 'ashkelon', 'forklift driver', 'warehouse', 9800),
		('daniel', 'thomas', '2016-01-14', '1988-10-18', 'ashkelon', 'general', 'warehouse', 9000),
		('leo', 'moore', '2022-09-06', '1996-12-02', 'tel aviv', 'general', 'warehouse', 9500),
		('sofia', 'taylor', '2019-04-23', '1995-03-19', 'ashkelon', 'general', 'planning', 12000),
		('luna', 'lee', '2023-12-10', '1980-07-16', 'beer sheva', 'clerk', 'planning', 10350),
		('eleanor', 'perez', '2023-12-10', '1983-05-05', 'sderot', 'clerk', 'warehouse', 10350),
		('nora', 'white', '2023-12-10', '1981-02-16', 'sderot', 'general', 'production', 7890),
		('mila', 'harris', '2016-04-08', '1981-07-05', 'tel aviv', 'clerk', 'production',8400),
		('emilia', 'clark', '2023-09-09', '1989-11-14', 'tel aviv', 'manager', 'management', 22000);


GO

/*
טבלת מוצרים 
יצירת טבלת מוצרים
פירוט של המוצרים שבהם החברה עושה שימוש
הטבלה מראה את המקט, תיאור הפריט ,מספר הספק, מחיר ל- 100 קילו של מוצר, כמה קילו יש במלאי מאותו המוצר
*/

CREATE TABLE TAD_Products
(
		product_ID INT IDENTITY (1,1),
		material_SKU NVARCHAR (100) NOT NULL,
		material_description NVARCHAR (150) NOT NULL,
		supplier_number INT NOT NULL,
		UnitPrice MONEY DEFAULT (0),
		QtyInStock INT  DEFAULT (0),
		unit_of_measure nvarchar (10),
		CONSTRAINT TAD_Products_ProID_PK PRIMARY KEY (product_ID),
		CONSTRAINT TAD_Products_MetSKU_UK UNIQUE (material_SKU),
		CONSTRAINT TAD_Products_Uprice_ck CHECK (UnitPrice>=0),
		CONSTRAINT TAD_Products_QtyInStock_ck CHECK (QtyInStock>=0)
);


GO

---הכנסת ערכים לטבלה

INSERT INTO TAD_Products (
							material_SKU,
							material_description,
							supplier_number,
							UnitPrice,
							QtyInStock,
							unit_of_measure
							)
	
VALUES	 ('03-11787', 'NC189-8 BLUE G75LF 12-116371-1', 31930, 50.23, 9700, 'KG'), 
		('04-11134', 'NK2K 20-30 MATTLAQ 10-602289-0', 31930, 51.04, 12400, 'KG'),
		('05-3373', 'ADCOTE 811A EA 1000 KG-R&H', 31310, 55.65, 8500, 'KG'), 
		('05-3703', 'MOR FREE C-83 CAT SL', 31341, 55.98, 6800, 'KG'),
		('06-7011', 'LDPE LD151BW EXXON', 18802, 52.98, 10450, 'KG'),
		('08-54110','LOTADER 4210  ATO', 31554, 65.32, 4125, 'KG'),
		('08-23004', 'ESCOR TM 5020  EAA  EXXON', 31554, 65.48, 5500, 'KG'),
		('09-10907', 'SAB 06573 LD RELEASE&ANTI KAFR', 31841, 50.66, 350, 'KG'),
		('2017-1200070', 'CPP WHT RS493/14-0 S23 VENTURI', 30173, 150.65, 43192.29, 'KG'),
		('2038-1200070A', 'BPP CLEAR 70µ AFEXR2', 30173, 147.02, 35450.97, 'KG'),
		('2098-0940070A', 'BPP70  WHITE AFEXR4 WO+', 30947, 128.56, 759, 'KG'),
		('2098-1180060A', 'BPP60  WHITE AFEXR4 WO+', 30947, 128.56, 14538, 'KG'),
		('2098-1180060B', 'BPP60  WHITE W12IP BAREX', 30947, 128.56, 19254, 'KG'),
		('2098-1180070B', 'BPP70 WHITE W12IP BAREX', 30947, 128.56, 19437, 'KG'),
		('2202-0930020', 'BOPP PLAIN 20', 31646, 184.3, 20768.27, 'KG'),
		('2301-0930030', 'BOPP COEX', 31646, 178.65, 11846.21, 'KG'),
		('2301-1050030', 'BOPP COEX', 31646, 178.65, 45988.65, 'KG'),
		('2301-1060015', 'BOPP  COEX 15', 31646, 178.65, 43271.03, 'KG'),
		('4100-0680012', 'PET TR', 30531, 205.21, 18726.93, 'KG'),
		('4100-1050012', 'PET TR', 30531, 205.69, 44589.41, 'KG'),
		('4100-1250012', 'PET TR', 30531, 205.84, 4132.22, 'KG'),
		('4154-1110012', 'PET CHIMI TR OUT', 31111, 166.54, 4654.61, 'KG'),
		('4213-1050012S', 'SARAFIL BT100 BARRIER POLYP', 31291, 98.65, 664.5, 'KG'),
		('7500-0580097', 'BANDEROLES PAPER', 31995, 365.24, 7517.55, 'KG'), 
		('7500-0640090', 'BANDEROLES PAPER 90', 31995, 330.97, 742, 'KG'),
		('9042-0600045', 'RCL APET P+G LST 045 V2  GENT', 34488, 125.88, 3922.07, 'KG'),
		('9042-0630045', 'RCL APET P+G LST 045 V2  GENT', 34488,  125.88, 2389.13, 'KG');

GO

/*
טבלת מכולות 
יצירת טבלת מכולות
טבלת מכולות מתארת באיזה מכולה הגיע הציוד, את המספר מכולה, לאיזה נמל, לאן המשלוח צריך להגיע 
מה מגיע בכל מכולה והכמות שצריכה להגיע
ואת התאריכים שהמכולות מגיעות לנמל ומתי מזמינים את המכולות מהנמל
*/

CREATE TABLE Containers
(
	containers_num NVARCHAR (11),
	containers_type NCHAR (5) NOT NULL,
	order_number NCHAR (6) NOT NULL,
	port_name NVARCHAR (20), 
	shipment_destination NVARCHAR (20), 
	delivery_date DATETIME,
	pallet_number INT NOT NULL, 
	equipment_classification NVARCHAR (20) NOT NULL,
	material_SKU NVARCHAR (100) NOT NULL,
	arrival_to_port_date DATE,
	CONSTRAINT Containers_conNum_PK PRIMARY KEY (containers_num),
	CONSTRAINT Containers_PalNum_CK CHECK (pallet_number IS NOT NULL),
	CONSTRAINT Containers_EqpSKU_FK FOREIGN KEY (material_SKU) REFERENCES TAD_Products (material_SKU)
);

GO

--הכנסת ערכים 

INSERT INTO Containers (
						containers_num, 
						containers_type, 
						order_number, 
						port_name, 
						shipment_destination, 
						delivery_date, 
						pallet_number, 
						equipment_classification, 
						material_SKU, 
						arrival_to_port_date
						)

VALUES  ('MEDU4526125', '40 FT', 'W17545', 'Darom', 'Sderot', '2025-06-24', 26, 'Risen', '08-54110', '2025-06-18'),
		('MSMU5023983', '40 FT', 'W17545', 'Darom', 'Sderot', '2025-06-17', 24, 'material', '9042-0600045', '2025-06-09'),
		('TXGU8534171', '40 FT', 'W17670', 'Darom', 'Sderot', '2025-06-09', 29, 'material', '9042-0630045', '2025-06-07'),
		('SGCU9102763', '40 FT', 'W17624', 'Ashdod', 'dipoohem', '2025-06-09', 35, 'hazardous', '05-3373', '2025-06-07'),
		('MRKU0645256', '40 FT', 'V01322', 'Ashdod', 'Sderot', '2025-06-23', 41, 'Risen', '08-23004', '2025-06-14'),
		('CSNU8354905', '40 FT', 'W17609', 'Ashdod', 'Sderot', '2025-06-10', 41, 'material', '2017-1200070', '2025-06-08'),
		('CSNU2468541', '40 FT', 'W17609', 'Ashdod', 'Sderot', '2025-06-22', 21, 'material', '2038-1200070A', '2025-06-19'),
		('CBHU9425374', '40 FT', 'W17675', 'Ashdod', 'Sderot', '2025-06-17', 47, 'material', '2098-0940070A', '2025-06-16'),
		('MCLU3088086', '20 FT', 'W17675', 'Ashdod', 'dipoohem', '2025-06-10', 64, 'hazardous', '05-3373', '2025-06-08'),
		('MSNU2914258', '20 FT', 'W17681', 'Ashdod', 'Sderot', '2025-06-10', 36, 'material', '2098-1180060A', '2025-06-05'),
		('MCLU3620270', '20 FT', 'W17484', 'Ashdod', 'dipoohem', '2025-06-10', 7, 'hazardous', '05-3373', '2025-06-04'),
		('CSLU5176084', '40 FT', 'W17609', 'Ashdod', 'negba', '2025-06-25', 41, 'material', '2017-1200070', '2025-06-05'),
		('BEAU4242062', '40 FT', 'W17609', 'Ashdod', 'Sderot', '2025-06-11', 41, 'material', '2017-1200070', '2025-06-05'),
		('TCNU3009394', '40 FT', 'W17688', 'Ashdod', 'Sderot', '2025-06-09', 30, 'material', '4100-1250012', '2025-06-05') ,
		('TLLU7535952', '40 FT', 'W17641', 'Darom', 'Sderot', '2025-06-11', 24, 'material', '2098-1180060B', '2025-06-08'),
		('CAIU9900514', '40 FT', 'W17689', 'Darom', 'negba', '2025-06-21', 33, 'material', '4154-1110012', '2025-06-20'),
		('CSNU7953093', '40 FT', 'W17609', 'Haifa', 'Sderot', '2025-06-04', 41, 'material', '2017-1200070', '2025-06-03'),
		('OOCU8314251', '40 FT', 'W17609', 'Haifa', 'Sderot', '2025-06-04', 41, 'material', '2017-1200070', '2025-06-03'),
		('GCXU6207019', '40 FT', 'W17609', 'Haifa', 'Sderot', '2025-06-04', 41, 'material', '2017-1200070', '2025-06-03'),
		('TEMU1873674', '20 FT', 'W17695', 'Ashdod', 'dipoohem', '2025-06-11', 18, 'hazardous', '05-3373', '2025-06-08'),
		('ZCSU7896291', '40 FT', 'W17626', 'Ashdod', 'dipoohem', '2025-06-15', 26, 'hazardous', '05-3373', '2025-06-08'),
		('MRSU5257472', '40 FT', 'W17650', 'Haifa', 'negba', '2025-06-22', 30, 'material', '2301-1050030', '2025-06-21'),
		('MSMU4678749', '40 FT', 'W17649', 'Haifa', 'Sderot', '2025-06-12', 30, 'material', '2301-1050030', '2025-06-05'),
		('MCLU3604536', '20 FT', 'W17631', 'Ashdod', 'Sderot', '2025-06-10', 19, 'Risen', '09-10907', '2025-06-05');

GO

/*
טבלת סילו
יצירת טבלת סילו 
הטבלה הזאת מתארת פעילות מסומימת הקורת בחברה- פעילות של מילוי סילויים 
הפירוט הוא של מספר המשטחים שממלאים, מספר הסילו שממלאים, באיזה חומר ממלאים ובאיזה תאריך
*/

CREATE TABLE Silo
(	
	employee_id INT, 
	filling_date DATE,
	Silo_number INT NOT NULL,
	material_SKU NVARCHAR (100) NOT NULL,
	filling_pallet_number INT NULL, 
	initial_amount INT NOT NULL,
	final_amount INT  NOT NULL,
	CONSTRAINT Silo_PK PRIMARY KEY (filling_date, Silo_number),
	CONSTRAINT Silo_FillNum_CK CHECK (filling_pallet_number>=0),
	CONSTRAINT Silo_empID_FK FOREIGN KEY (employee_id) REFERENCES TAD_employee (employee_id),
	CONSTRAINT Silo_Material_FK FOREIGN KEY (material_SKU) REFERENCES TAD_Products (material_SKU)
);

GO

---הכנסת ערכים לטבלה

INSERT INTO Silo (
				employee_id, 
				filling_date, 
				Silo_number, 
				material_SKU, 
				filling_pallet_number, 
				initial_amount, 
				final_amount
				)

VALUES	(1, '2025-06-03', 2, '09-10907', 9 , 960, 13225),
		(1, '2025-06-05', 1, '08-54110', 1, 1435, 5418),
		(1, '2025-06-07', 12, '08-23004', 9, 870, 10112),
		(11, '2025-06-08', 12, '08-23004', 10, 9554, 18547),
		(1, '2025-06-09', 8,  '08-23004', 6, 1145, 8954),
		(1, '2025-06-10', 5, '09-10907', 7, 25478, 34521),
		(1, '2025-06-10', 8, '08-23004', 3, 7895, 11459),
		(11, '2025-06-12', 3, '09-10907', 7, 26987, 34333),
		(1, '2025-06-15', 8, '08-23004', 6, 8957, 15203),
		(1, '2025-06-16', 8, '08-23004', 10, 18974, 31002),
		(1, '2025-06-17', 9, '06-7011', 5, 48711, 52461),
		(7, '2025-06-18', 10, '09-10907', 5, 502, 8726),
		(7, '2025-06-18', 5, '09-10907', 5, 21547, 29501),
		(7, '2025-06-19', 7, '08-23004', 6, 698, 14870),
		(1, '2025-06-22', 1, '08-54110', 12, 947, 22653),
		(1, '2025-06-23', 4, '09-10907', 7, 10784, 16003),
		(1, '2025-06-24', 12, '08-23004', 10, 102, 14621),
		(1, '2025-06-25', 12, '08-23004', 10, 10578, 22158),
		(1, '2025-06-26', 10, '09-10907', 5, 24502, 33965), 
		(1, '2025-06-29', 11, '08-54110', 8, 10254, 21057);

GO

/*
טבלת הזמנות 
יצירת טבלת הזמנות
הטבלה מתארת את ההזמנות שעושה החברה עצמה ולא הלקוחות
*/

CREATE TABLE TAD_orders
(
	order_number NCHAR (6) NOT NULL, 
	supplier_number INT NOT NULL,
	material_SKU NVARCHAR (100) NOT NULL,
	material_description NVARCHAR (150) NOT NULL, 
	unit_of_measure NVARCHAR (10), 
	supply_quantity INT, 
	CONSTRAINT TAD_orders_PK PRIMARY KEY (order_number, material_SKU),
	CONSTRAINT TAD_orders_SupQty_CK CHECK (supply_quantity>0) 
);

GO

---הכנסת ערכים לטבלה

INSERT INTO TAD_orders (
						order_number, 
						supplier_number, 
						material_SKU, 
						material_description, 
						unit_of_measure, 
						supply_quantity
						)

VALUES	('W17545', 30947, '2098-1180070B', 'BPP70 WHITE W12IP BAREX', 'KG', 20000),
		('W17670', 31620, '4213-1050012S', 'SARAFIL BT100 BARRIER POLYP', 'KG', 5764),
		('W17624', 31341, '05-3703', 'MOR FREE C-83 CAT SL', 'KG', 9000),
		('W17625', 31341, '05-3373', 'ADCOTE 811A EA 1000 KG-R&H', 'KG', 15000),
		('V01322', 18802, '06-7011', 'LDPE LD151BW EXXON', 'KG', 24750),
		('W17609', 30173, '2017-1200070', 'CPP WHT RS493/14-0 S23 VENTURI', 'KG', 40000),
		('W17610', 30173, '2017-1200070', 'CPP WHT RS493/14-0 S23 VENTURI', 'KG', 20000),
		('W17675', 31341, '05-3703', 'MOR FREE C-83 CAT SL', 'KG', 9000),
		('W17681', 31995, '7500-0580097', 'BANDEROLES PAPER', 'KG', 985),
		('W17682', 31995, '7500-0640090', 'BANDEROLES PAPER 90', 'KG', 1965),
		('W17683', 31995, '7500-0580097', 'BANDEROLES PAPER', 'KG', 4945),
		('W17684', 31995, '7500-0580097', 'BANDEROLES PAPER', 'KG', 2908),
		('W17484', 31341, '05-3373', 'ADCOTE 811A EA 1000 KG-R&H', 'KG', 15000),
		('W17688', 31994, '4100-1050012', 'PET TR', 'KG', 8988),
		('W17641', 30947, '2098-1180060B', 'BPP60  WHITE W12IP BAREX', 'KG', 20000),
		('W17689', 30531, '4100-0680012', 'PET TR', 'KG', 5433),
		('W17695', 31930, '03-11787', 'NC189-8 BLUE G75LF 12-116371-1', 'KG', 5780), 
		('W17696', 31930, '03-11787', 'NC189-8 BLUE G75LF 12-116371-1', 'KG', 1470),
		('W17697', 31930, '04-11134', 'NK2K 20-30 MATTLAQ 10-602289-0', 'KG', 2700),
		('W17650', 31646, '2202-0930020', 'BOPP PLAIN 20', 'KG', 5125),
		('W17626', 31310, '05-3373', 'ADCOTE 811A EA 1000 KG-R&H', 'KG', 15000), 
		('W17631', 31341, '05-3703', 'MOR FREE C-83 CAT SL', 'KG', 3700), 
		('W17649', 31646, '2301-0930030', 'BOPP COEX', 'KG', 2050),
		('W17632', 31341, '05-3703', 'MOR FREE C-83 CAT SL', 'KG', 9000);


GO

/*
טבלת מחסן
יצירת טבלת מחסן
טבלה זו מתארת את המלאי הקיים במחסן של החברה
ואיפה נמצא ציוד מסויים בתוך המחסן
*/

CREATE TABLE warehouse
(
		warehouse_id INT IDENTITY (1,1),
		location_ID NCHAR (4) NOT NULL,
		material_SKU NVARCHAR (100) NOT NULL,
		warehouse  INT NOT NULL,
		qty_at_loc INT, 
		unit_of_measure nvarchar (10), 
		warehouse_classification nvarchar (20) NOT NULL,
		CONSTRAINT warehouse_PK PRIMARY KEY (warehouse_id),
		CONSTRAINT warehouse_LocQty_CK CHECK (qty_at_loc>=0),
		CONSTRAINT warehouse_MetSKU_FK FOREIGN KEY (material_SKU) REFERENCES TAD_Products (material_SKU)
);
		
GO

---הכנסת ערכים לטבלה

INSERT INTO warehouse (
						location_ID, 
						material_SKU, 
						warehouse, 
						qty_at_loc, 
						unit_of_measure, 
						warehouse_classification
						) 

VALUES  ('S011', '2017-1200070', 1000, 488, 'KG', 'sheet'),
		('S011', '2017-1200070', 1000, 805, 'KG', 'sheet'),
		('S011', '2017-1200070', 1000, 698, 'KG', 'sheet'),
		('S011', '2017-1200070', 1000, 408, 'KG', 'sheet'),
		('S011', '2017-1200070', 1000, 784, 'KG', 'sheet'),
		('A511', '7500-0580097', 1000, 335, 'KG', 'sheet'),
		('A511', '7500-0580097', 1000, 345, 'KG', 'sheet'),
		('A511', '7500-0580097', 1000, 332, 'KG', 'sheet'),
		('ZZZZ', '7500-0580097', 1000, 340, 'KG', 'sheet'),
		('G332', '4100-0680012', 1000, 546, 'KG', 'sheet'),
		('I463', '4100-0680012', 1000, 544, 'KG', 'sheet'),
		('R702', '4100-0680012', 1000, 298, 'KG', 'sheet'),
		('KKKK', '2301-0930030', 3000, 640, 'KG', 'sheet'),
		('KKKK', '2301-0930030', 3000, 639, 'KG', 'sheet'),
		('KKKK', '2301-0930030', 3000, 687, 'KG', 'sheet'),
		('S014', '05-3703', 1000, 3000, 'KG', 'cases'),
		('S016', '05-3703', 1000, 3800, 'KG', 'cases'),
		('T041', '03-11787', 1000, 4800, 'KG', 'cases'),
		('T042', '03-11787', 1000, 5000, 'KG', 'cases'),
		('T043', '03-11787', 1000, 3600, 'KG', 'cases'),
		('T044', '03-11787', 1000, 5000, 'KG', 'cases'),
		('ZZZZ', '2301-1060015', 1000, 750, 'KG', 'sheet'),
		('ZZZZ', '2301-1060015', 1000, 750, 'KG', 'sheet'),
		('ZZZZ', '2301-1060015', 1000, 750, 'KG', 'sheet'),
		('ZZZZ', '2301-1060015', 1000, 750, 'KG', 'sheet'),
		('ZZZZ', '2301-1060015', 1000, 750, 'KG', 'sheet');

GO

