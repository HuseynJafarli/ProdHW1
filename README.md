First and foremost we download postgresql from the official website. I chose the latest version. 
https://www.enterprisedb.com/downloads/postgres-postgresql-downloads
 

After downloading we start the setup exe and click next until the very end.
 
Choose where to install (default is recommended).
Ensure PostgreSQL Server, pgAdmin 4 (GUI), and Command Line Tools are selected.
Password: Create a strong password for the database superuser (postgres).
Port: The default port is 5432. Ensure no other applications are using this port.

After downloading 
Open pgAdmin
Connect to your PostgreSQL server
Right click → Databases
Click Create → Database
Name it migration_hw and save.
 
Then we click to Databases -> migration_hw and press query tool icon or (Alt +shift + Q in windows) to write our scripts
 
Inside query tool we create the initial tables before migration with this code which manually inserts everything. For this you can just run initial.sql file I provided. Just click the folder button or Ctrl+ O to open that file.
 
Now we can see our tables with their elements by using SELECT * FROM table_name 
 
After this point we just need to apply migration and rollback. There will be migration.sql and rollback.sql files. You can run these files the same way you did with initial.sql by again using either Ctrl+O to open the file or clicking the folder button. Here is what will happen after we run migration.sql and after that rollback.sql:
 
 "student_id"	"firstname"	"lastname"
       1	     "James"	  "Reyes"
       2	     "Tiffany"	  "Wolf"
       3	     "David"	  "Palmer"

"student_id"	"activities"	                 "levels"
       1	"{Tennis,Literature,Chemistry}"	"{Advanced,Beginner,Beginner}"
       2	"{Football,Tennis}"	            "{Beginner,Beginner}"
       3	"{Music,Chess}"	                "{Advanced,Beginner}"

Student table after migration:

    In the STUDENT table:

    Column ID is renamed to STUDENT_ID.

    Column sizes for FIRSTNAME and LASTNAME are increased to allow longer values.

    This satisfies the schema modification requirements.

Activities Table Redesign

    The original ACTIVITIES table stored one row per activity. The new design stores one row per student, with:

    ACTIVITIES → array of activity names

    LEVELS → array of corresponding levels

    Each index in ACTIVITIES corresponds to the same index in LEVELS.


I will now explain how it ensures failsafes and fallbacks by going over code. Lets start with migration.sql. The migration is executed inside a single transaction to ensure atomicity. The BEGIN statement starts the transaction, and COMMIT finalizes all changes only if every step completes successfully. If any error occurs before the commit, the database automatically rolls back to its original state.
To prevent concurrent modifications during the migration, both the STUDENT and ACTIVITIES tables are locked using ACCESS EXCLUSIVE MODE. This ensures that no other transactions can read from or write to these tables while the migration is running.

Then we take backup:
CREATE TABLE STUDENT_BACKUP AS TABLE STUDENT;
CREATE TABLE ACTIVITIES_BACKUP AS TABLE ACTIVITIES;
Data from the original ACTIVITIES table is then transformed and inserted into ACTIVITIES_NEW. A LEFT JOIN is used between STUDENT and a cleaned subset of ACTIVITIES so that every student appears in the final table, even if they have no recorded activities.
The ARRAY_AGG function collects activity names and levels into arrays ordered by this identifier. The COALESCE function ensures that students without activities receive empty arrays instead of NULL values.
Finally, the original ACTIVITIES table is dropped, and the ACTIVITIES_NEW table is renamed to ACTIVITIES. 

Rollback Logic:
The rollback.sql script restores the database to its exact original state.
It drops the migrated tables and renames the backup tables back to:
    STUDENT
    ACTIVITIES