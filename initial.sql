DROP TABLE IF EXISTS ACTIVITIES;
DROP TABLE IF EXISTS STUDENT;

CREATE TABLE STUDENT (
    ID INT PRIMARY KEY,
    FIRSTNAME VARCHAR(20),
    LASTNAME VARCHAR(20)
);

CREATE TABLE ACTIVITIES (
    STUDENT_ID INT,
    ACTIVITY VARCHAR(25),
    LEVEL VARCHAR(10)
);

INSERT INTO STUDENT VALUES
(1,'James','Reyes'),
(2,'Tiffany','Wolf'),
(3,'David','Palmer');

INSERT INTO ACTIVITIES VALUES
(1,'Tennis','Advanced'),
(1,'Literature','Beginner'),
(1,'Tennis','Advanced'),
(2,'Football','Beginner'),
(3,'Music','Advanced'),
(3,'Chess','Beginner'),
(2,'Tennis','Beginner'),
(1,'Chemistry','Beginner'),
(3,'Music','Advanced');