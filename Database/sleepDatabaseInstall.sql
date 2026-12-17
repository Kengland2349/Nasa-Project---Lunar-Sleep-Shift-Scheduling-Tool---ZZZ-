/*
* Sleep Database Declaration
* This file declares the tables used in the sleep database.
*
* Tables: users, schedule_events, daily_sleep_logs, pre_sleep_behaviors, biometric_profiles
* Audits: pre_sleep_behaviors, daily_sleep_logs, schedule_events
*
* Procedures:
*   user: login, register, 
*   schedule_events: new_event, update_event, delete_event
*   missed_events: new_missed_event, update_missed_event, get_missed_event
*   daily_sleep_logs: new_daily_sleep_log, update_daily_sleep_log, get_daily_sleep_log, get_daily_sleep_log_id
*   pre_sleep_behaviors: new_pre_sleep_behavior, update_pre_sleep_behavior, get_pre_sleep_behavior
*   biometric_profiles: new_biometric_profiles, update_biometric_profiles, get_biometric_profiles
*
* login -- userName
* register -- user_name, hash_password
* new_event -- userID, eventName, startTime, endTime, eventDate, instanceType
* update_event -- userID, eventName, startTime, endTime, eventDate, instanceType
* delete_event -- userID, eventName, eventDate
* new_missed_event -- userID, eventName, eventDate
* update_missed_event -- userID, eventName, eventDate
* get_missed_event -- userID, eventName, eventDate
* new_daily_sleep_log -- user_id, log_date, bed_time, wake_time, latency_mins, awakenings_count, awakening_latency_mins, rating_1_10
* update_daily_sleep_log -- user_id, log_date, bed_time, wake_time, latency_mins, awakenings_count, awakening_latency_mins, rating_1_10
* get_daily_sleep_log -- user_id, log_date
* get_daily_sleep_log_id -- user_id, log_date
* new_pre_sleep_behavior -- log_id, fatigue_score, alertness_score, caffeine_cups, caffeine_time, melatonin_mg, last_meal_hrs, last_meal_size, exercise_mins, exercise_intensity
* update_pre_sleep_behavior -- log_id, fatigue_score, alertness_score, caffeine_cups, caffeine_time, melatonin_mg, last_meal_hrs, last_meal_size, exercise_mins, exercise_intensity
* get_pre_sleep_behavior -- log_id
* new_biometric_profiles -- user_id, age, gender, height_in, weight_lbs
* update_biometric_profiles -- user_id, age, gender, height_in, weight_lbs
* get_biometric_profiles -- user_id
*
*/


-- create the database
DROP DATABASE IF EXISTS sleepyNASA;
CREATE DATABASE sleepyNASA;

-- select the database
USE sleepyNASA;


CREATE TABLE users(
 user_id int AUTO_INCREMENT PRIMARY KEY,
 user_name varchar(255) UNIQUE NOT NULL,
 secured_password varchar(64) NOT NULL

)
ENGINE=InnoDB;
CREATE INDEX idx_user_name ON users(user_name);


CREATE TABLE daily_sleep_logs ( 

log_id INT AUTO_INCREMENT PRIMARY KEY, 
user_id INT NOT NULL, 

log_date DATE NOT NULL,
bed_time TIME NOT NULL, 
wake_time TIME NOT NULL,
latency_mins SMALLINT DEFAULT 0, 
awakenings_count TINYINT DEFAULT 0, 
awakening_latency_mins SMALLINT DEFAULT 0,
rating_1_10 TINYINT CHECK (rating_1_10 BETWEEN 1 AND 10), 
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

FOREIGN KEY fk_user_id(user_id) REFERENCES users(user_id) ON DELETE CASCADE, 
UNIQUE KEY uq_user_date (user_id, log_date) 
) 
ENGINE=InnoDB;


CREATE TABLE pre_sleep_behaviors ( 

log_id INT PRIMARY KEY,

fatigue_score TINYINT CHECK (fatigue_score BETWEEN 0 AND 10),
alertness_score TINYINT CHECK (alertness_score BETWEEN 0 AND 10),
caffeine_mg DECIMAL(6,2) DEFAULT 0,
caffeine_time TIME DEFAULT NULL,
melatonin_mg DECIMAL(6,2) DEFAULT 0.0,
last_meal_hrs DECIMAL(4,1) NOT NULL,
last_meal_size INT CHECK (last_meal_size BETWEEN 1 AND 5),
exercise_mins SMALLINT DEFAULT 0,
exercise_intensity TINYINT CHECK (exercise_intensity BETWEEN 0 AND 10),

FOREIGN KEY (log_id) REFERENCES daily_sleep_logs(log_id) ON DELETE CASCADE
) 
ENGINE=InnoDB;

CREATE TABLE biometric_profiles ( 

user_id INT PRIMARY KEY, 

age TINYINT NOT NULL CHECK (age BETWEEN 10 AND 120), 
gender ENUM('Male', 'Female') NOT NULL, 
height_in DECIMAL(5,2) NOT NULL CHECK (height_in > 36 AND height_in < 144), 
weight_lbs DECIMAL(5,2) NOT NULL CHECK (weight_lbs > 50 AND weight_lbs < 1000), 

FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
)
ENGINE=InnoDB; 


CREATE TABLE schedule_events(

event_id INT AUTO_INCREMENT PRIMARY KEY,
user_id INT NOT NULL,

event_name VARCHAR(255) NOT NULL,
start_time TIME NOT NULL,
end_time TIME NOT NULL,
event_date DATE NOT NULL,
instance_type ENUM('Single', 'Routine') NOT NULL,
routine_frequency ENUM('Daily', 'Weekly', 'Monthly') DEFAULT NULL,

FOREIGN KEY(user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

CREATE TABLE missed_events(

event_id INT PRIMARY KEY,
arrival_time DATETIME,

created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,


FOREIGN KEY(event_id) REFERENCES schedule_events(event_id) ON DELETE CASCADE
);

-- Audit tables

CREATE TABLE pre_sleep_behaviors_audit ( 

pre_sleep_audit_id INT AUTO_INCREMENT PRIMARY KEY,
pre_sleep_audit_type ENUM("Insert", "Update", "Delete") NOT NULL,
log_id INT NOT NULL,

user_id INT NOT NULL,
log_date DATE NOT NULL,

old_fatigue_score TINYINT DEFAULT NULL,
new_fatigue_score TINYINT DEFAULT NULL,
old_alertness_score TINYINT DEFAULT NULL,
new_alertness_score TINYINT DEFAULT NULL,
old_caffeine_mg DECIMAL(6,2) DEFAULT NULL,
new_caffeine_mg DECIMAL(6,2) DEFAULT NULL,
old_caffeine_time TIME DEFAULT NULL,
new_caffeine_time TIME DEFAULT NULL,
old_melatonin_mg DECIMAL(6,2) DEFAULT NULL,
new_melatonin_mg DECIMAL(6,2) DEFAULT NULL,
old_last_meal_hrs DECIMAL(4,1) DEFAULT NULL,
new_last_meal_hrs DECIMAL(4,1) DEFAULT NULL,
old_last_meal_size INT DEFAULT NULL,
new_last_meal_size INT DEFAULT NULL,
old_exercise_mins SMALLINT DEFAULT NULL,
new_exercise_mins SMALLINT DEFAULT NULL,
old_exercise_intensity TINYINT DEFAULT NULL,
new_exercise_intensity TINYINT DEFAULT NULL,

created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) 
ENGINE=InnoDB;


CREATE TABLE daily_sleep_logs_audit ( 

log_audit_id INT AUTO_INCREMENT PRIMARY KEY,
log_audit_type ENUM("Insert", "Update", "Delete") NOT NULL,
log_id INT, 

user_id INT NOT NULL,
log_date DATE NOT NULL,

old_bed_time TIME DEFAULT NULL, 
new_bed_time TIME DEFAULT NULL,
old_wake_time TIME DEFAULT NULL,
new_wake_time TIME DEFAULT NULL,
old_latency_mins SMALLINT DEFAULT NULL, 
new_latency_mins SMALLINT DEFAULT NULL, 
old_awakenings_count TINYINT DEFAULT NULL, 
new_awakenings_count TINYINT DEFAULT NULL, 
old_awakening_latency_mins SMALLINT DEFAULT NULL, 
new_awakening_latency_mins SMALLINT DEFAULT NULL,
old_rating_1_10 TINYINT DEFAULT NULL,
new_rating_1_10 TINYINT DEFAULT NULL, 

created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) 
ENGINE=InnoDB;

CREATE TABLE schedule_events_audit(

audit_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
audit_type varchar(8) NOT NULL,
event_id INT NOT NULL,

user_id INT NOT NULL,

new_event_name varchar(255) DEFAULT NULL,
old_event_name varchar(255) DEFAULT NULL,
new_start_time time DEFAULT NULL,
old_start_time time DEFAULT NULL,
new_end_time time DEFAULT NULL,
old_end_time time DEFAULT NULL,
new_event_date DATE DEFAULT NULL,
old_event_date DATE DEFAULT NULL,
new_instance_type ENUM('Single', 'Routine') DEFAULT NULL,
old_instance_type ENUM('Single', 'Routine') DEFAULT NULL,
new_routine_frequency ENUM('Daily', 'Weekly', 'Monthly') DEFAULT NULL,
old_routine_frequency ENUM('Daily', 'Weekly', 'Monthly') DEFAULT NULL,

created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);



DELIMITER //

-- Procedures

-- USER

CREATE PROCEDURE login(user_name varchar(255))
BEGIN
	IF(user_name IS NULL OR user_name NOT IN (SELECT user_name FROM users)) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'User name does not exist';
	END IF;
	SELECT user_id, secured_password
    FROM users
    WHERE users.user_name = user_name;
END//

CREATE PROCEDURE register(user_name varchar(255), hashed_password varchar(255))
BEGIN
	IF(user_name IS NULL OR user_name IN (SELECT user_name FROM users)) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'User name already exists';
	END IF;
	INSERT INTO users(user_name, secured_password)
    VALUES(user_name, hashed_password);
END//

-- Schedule-Events

CREATE PROCEDURE new_event(user_id int, event_name varchar(255), start_time time, end_time time, event_date DATE, instance_type enum('Single','Routine'), routine_frequency enum('Daily','Weekly','Monthly'))
BEGIN
	IF(user_id IS NULL OR user_id NOT IN (SELECT user_id FROM users)) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'User ID does not exist';
	END IF;
	INSERT INTO schedule_events(user_id, event_name, start_time, end_time, event_date, instance_type, routine_frequency)
    VALUES(user_id, event_name, start_time, end_time, event_date, instance_type, routine_frequency);
END//

CREATE PROCEDURE update_event(event_id int, event_name varchar(255), start_time time, end_time time, event_date DATE, instance_type enum('Single','Routine'), routine_frequency enum('Daily','Weekly','Monthly'))
BEGIN
	IF(NOT IN (SELECT event_id FROM scheduled_events WHERE schedule_events.event_id = event_id)) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Event ID does not exist';
	END IF;
	UPDATE schedule_events
    SET schedule_events.event_name = event_name, schedule_events.start_time = start_time, schedule_events.end_time = end_time, schedule_events.event_date = event_date, schedule_events.instance_type = instance_type, schedule_events.routine_frequency = routine_frequency
    WHERE schedule_events.event_id = event_id;
END//

CREATE PROCEDURE delete_event(event_id int)
BEGIN
	IF(NOT IN (SELECT event_id FROM scheduled_events WHERE schedule_events.event_id = event_id)) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Event ID does not exist';
	END IF;
	DELETE FROM schedule_events
    WHERE schedule_events.event_id = event_id;
END//

CREATE PROCEDURE get_event(user_id int, event_date DATE, event_name varchar(255))
BEGIN
	IF(user_id IS NULL OR user_id NOT IN (SELECT user_id FROM users)) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'User ID does not exist';
	END IF;
	IF(eventdate IS NULL OR eventdate NOT IN (SELECT event_date FROM schedule_events WHERE user_id = user_id)) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Event date does not exist for the given user';
	END IF;
	IF(event_name IS NULL OR event_name NOT IN (SELECT event_name FROM schedule_events WHERE schedule_events.user_id = user_id AND schedule_events.event_date = event_date)) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Event name does not exist for the given user and date';
	END IF;
	SELECT event_id, start_time, end_time, instance_type, routine_frequency, (IN (SELECT event_id FROM missed_events WHERE missed_events.event_id = schedule_events.event_id)) AS isMissed
    FROM schedule_events
    WHERE schedule_events.user_id = user_id AND schedule_events.event_date = event_date AND schedule_events.event_name = event_name;
END//

CREATE PROCEDURE get_events_by_date(user_id int, event_date DATE)
BEGIN
	IF(user_id IS NULL OR user_id NOT IN (SELECT user_id FROM users)) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'User ID does not exist';
	END IF;
	IF(eventdate IS NULL OR eventdate NOT IN (SELECT event_date FROM schedule_events WHERE user_id = user_id)) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Event date does not exist for the given user';
	END IF;
	SELECT event_id, event_name, start_time, end_time, instance_type, routine_frequency, (IN (SELECT event_id FROM missed_events WHERE missed_events.event_id = schedule_events.event_id)) AS isMissed
	FROM schedule_events
	WHERE schedule_events.user_id = user_id AND schedule_events.event_date = event_date;
END//

CREATE PROCEDURE get_events_by_week(user_id int, event_date DATE)
BEGIN
	IF(user_id IS NULL OR user_id NOT IN (SELECT user_id FROM users)) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'User ID does not exist';
	END IF;
	IF(eventdate IS NULL OR eventdate NOT IN (SELECT event_date FROM schedule_events WHERE user_id = user_id)) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Event date does not exist for the given user';
	END IF;
	SELECT event_id, event_name, start_time, end_time, instance_type, routine_frequency, (IN (SELECT event_id FROM missed_events WHERE missed_events.event_id = schedule_events.event_id)) AS isMissed
	FROM schedule_events
	WHERE schedule_events.user_id = user_id AND schedule_events.event_date >= event_date - INTERVAL (DAYOFWEEK(event_date) - 1) DAY
	AND schedule_events.event_date < event_date + INTERVAL (7 - DAYOFWEEK(event_date)) DAY;
END//

CREATE PROCEDURE get_events_by_month(user_id int, eventdate DATE)
BEGIN
	IF(user_id IS NULL OR user_id NOT IN (SELECT user_id FROM users)) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'User ID does not exist';
	END IF;
	IF(eventdate IS NULL OR eventdate NOT IN (SELECT event_date FROM schedule_events WHERE user_id = user_id)) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Event date does not exist for the given user';
	END IF;
	SELECT event_id, event_name, start_time, end_time, instance_type, routine_frequency, (IN (SELECT event_id FROM missed_events WHERE missed_events.event_id = schedule_events.event_id)) AS isMissed
	FROM schedule_events
	WHERE schedule_events.user_id = user_id AND YEAR(schedule_events.event_date) = YEAR(eventdate) AND MONTH(schedule_events.event_date) = MONTH(eventdate);
END//

-- Missed Events

CREATE PROCEDURE new_missed_event(event_id INT, arrival_time DATETIME)
BEGIN
	IF(NOT IN (SELECT event_id FROM scheduled_events WHERE schedule_events.event_id = event_id)) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Event ID does not exist';
	END IF;
	INSERT INTO missed_events(event_id, arrival_time)
    VALUES(event_id, arrival_time);
END//

CREATE PROCEDURE update_missed_event(event_id INT, arrival_time DATETIME)
BEGIN
	IF(NOT IN (SELECT event_id FROM scheduled_events WHERE schedule_events.event_id = event_id)) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Event ID does not exist';
	END IF;
	UPDATE missed_events
    SET missed_events.arrival_time = arrival_time
    WHERE missed_events.event_id = event_id;
END//

CREATE PROCEDURE get_missed_event(event_id INT)
BEGIN
	IF(NOT IN (SELECT event_id FROM scheduled_events WHERE schedule_events.event_id = event_id)) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Event ID does not exist';
	END IF;
	SELECT arrival_time
    FROM missed_events
    WHERE missed_events.event_id = event_id;
END//

-- Daily Sleep Logs

CREATE PROCEDURE new_daily_sleep_log(user_id INT, log_date DATE, bed_time TIME, wake_time TIME, latency_mins SMALLINT, awakenings_count TINYINT, awakening_latency_mins SMALLINT, rating_1_10 TINYINT)
BEGIN
	IF(user_id IS NULL OR user_id NOT IN (SELECT user_id FROM users)) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'User ID does not exist';
	END IF;
	IF(log_date IS NULL OR log_date IN (SELECT log_date FROM daily_sleep_logs WHERE daily_sleep_logs.user_id = user_id)) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Log date already exists for the given user, or log_date is NULL';
	END IF;
	INSERT INTO daily_sleep_logs(user_id, log_date, bed_time, wake_time, latency_mins, awakenings_count, awakening_latency_mins, rating_1_10)
    VALUES(user_id, log_date, bed_time, wake_time, latency_mins, awakenings_count, awakening_latency_mins, rating_1_10);
END//

CREATE PROCEDURE update_daily_sleep_log(user_id INT, log_date DATE, bed_time TIME, wake_time TIME, latency_mins SMALLINT, awakenings_count TINYINT, awakening_latency_mins SMALLINT, rating_1_10 TINYINT)
BEGIN
	IF(user_id IS NULL OR user_id NOT IN (SELECT user_id FROM users)) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'User ID does not exist';
	END IF;
	IF(log_date IS NULL OR log_date NOT IN (SELECT log_date FROM daily_sleep_logs WHERE daily_sleep_logs.user_id = user_id)) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Log date does not exist for the given user, or log_date is NULL';
	END IF;
	UPDATE daily_sleep_logs
    SET daily_sleep_logs.bed_time = bed_time, daily_sleep_logs.wake_time = wake_time, daily_sleep_logs.latency_mins = latency_mins, daily_sleep_logs.awakenings_count = awakenings_count, daily_sleep_logs.awakening_latency_mins = awakening_latency_mins, daily_sleep_logs.rating_1_10 = rating_1_10
    WHERE daily_sleep_logs.user_id = user_id AND daily_sleep_logs.log_date = log_date;
END//

-- create more display types
CREATE PROCEDURE get_daily_sleep_log(log_id INT, user_id INT, log_date DATE)
BEGIN
	IF(log_id IS NULL) THEN
		IF(user_id IS NULL OR user_id NOT IN (SELECT user_id FROM users)) THEN
			SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'User ID does not exist';
		END IF;
		IF(log_date IS NULL OR log_date NOT IN (SELECT log_date FROM daily_sleep_logs WHERE daily_sleep_logs.user_id = user_id)) THEN
			SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Log date does not exist for the given user, or log_date is NULL';
		END IF;
		SELECT log_id, bed_time, wake_time, latency_mins, awakenings_count, awakening_latency_mins, rating_1_10
		FROM daily_sleep_logs
		WHERE daily_sleep_logs.user_id = user_id AND daily_sleep_logs.log_date = log_date;
	ELSE
		IF(log_id NOT IN (SELECT log_id FROM daily_sleep_logs)) THEN
			SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Log ID does not exist';
		END IF;
		SELECT log_id, bed_time, wake_time, latency_mins, awakenings_count, awakening_latency_mins, rating_1_10
		FROM daily_sleep_logs
		WHERE daily_sleep_logs.log_id = log_id;
	END IF;
END//

-- Pre-Sleep Behaviors

CREATE PROCEDURE new_pre_sleep_behavior(log_id INT, fatigue_score TINYINT, alertness_score TINYINT, caffeine_mg DECIMAL(6,2), caffeine_time TIME, melatonin_mg DECIMAL(6,2), last_meal_hrs DECIMAL(4,1), last_meal_size INT, exercise_mins SMALLINT, exercise_intensity TINYINT)
BEGIN
	IF(log_id IS NULL OR log_id NOT IN (SELECT log_id FROM daily_sleep_logs)) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Log ID does not exist';
	END IF;
	IF(log_id IN (SELECT log_id FROM pre_sleep_behaviors)) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pre-sleep behavior already exists for the given log ID';
	END IF;
	INSERT INTO pre_sleep_behaviors(log_id, fatigue_score, alertness_score, caffeine_mg, caffeine_time, melatonin_mg, last_meal_hrs, last_meal_size, exercise_mins, exercise_intensity)
    VALUES(log_id, fatigue_score, alertness_score, caffeine_mg, caffeine_time, melatonin_mg, last_meal_hrs, last_meal_size, exercise_mins, exercise_intensity);
END//

CREATE PROCEDURE update_pre_sleep_behavior(log_id INT, fatigue_score TINYINT, alertness_score TINYINT, caffeine_time TIME, caffeine_mg DECIMAL(6,2), melatonin_mg DECIMAL(6,2), last_meal_hrs DECIMAL(4,1), last_meal_size INT, exercise_mins SMALLINT, exercise_intensity TINYINT)
BEGIN
	IF(log_id IS NULL OR log_id NOT IN (SELECT log_id FROM daily_sleep_logs)) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Log ID does not exist';
	END IF;
	UPDATE pre_sleep_behaviors
    SET pre_sleep_behaviors.fatigue_score = fatigue_score, pre_sleep_behaviors.alertness_score = alertness_score, pre_sleep_behaviors.caffeine_time = caffeine_time, pre_sleep_behaviors.caffeine_mg = caffeine_mg, pre_sleep_behaviors.melatonin_mg = melatonin_mg, pre_sleep_behaviors.last_meal_hrs = last_meal_hrs, pre_sleep_behaviors.last_meal_size = last_meal_size, pre_sleep_behaviors.exercise_mins = exercise_mins, pre_sleep_behaviors.exercise_intensity = exercise_intensity
    WHERE pre_sleep_behaviors.log_id = log_id;
END//

CREATE PROCEDURE get_pre_sleep_behavior(log_id INT)
BEGIN
	IF(log_id IS NULL OR log_id NOT IN (SELECT log_id FROM daily_sleep_logs)) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Log ID does not exist';
	END IF;
	SELECT fatigue_score, alertness_score, caffeine_time, caffeine_mg, melatonin_mg, last_meal_hrs, last_meal_size, exercise_mins, exercise_intensity
    FROM pre_sleep_behaviors
    WHERE pre_sleep_behaviors.log_id = log_id;
END//

-- Biometric Profiles

CREATE PROCEDURE new_biometric_profiles(user_id INT, age TINYINT, gender ENUM('Male', 'Female'), height_in DECIMAL(5,2), weight_lbs DECIMAL(5,2))
BEGIN
	IF(user_id IS NULL OR user_id NOT IN (SELECT user_id FROM users)) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'User ID does not exist';
	END IF;
	IF(user_id IN (SELECT user_id FROM biometric_profiles)) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Biometric profile already exists for the given user ID';
	END IF;
	INSERT INTO biometric_profiles(user_id, age, gender, height_in, weight_lbs)
    VALUES(user_id, age, gender, height_in, weight_lbs);
END//

CREATE PROCEDURE update_biometric_profiles(user_id INT, age TINYINT, gender ENUM('Male', 'Female'), height_in DECIMAL(5,2), weight_lbs DECIMAL(5,2))
BEGIN
	IF(user_id IS NULL OR user_id NOT IN (SELECT user_id FROM users)) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'User ID does not exist';
	END IF;
	IF(user_id NOT IN (SELECT user_id FROM biometric_profiles)) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Biometric profile does not exist for the given user ID';
	END IF;
	UPDATE biometric_profiles
    SET biometric_profiles.age = age, biometric_profiles.gender = gender, biometric_profiles.height_in = height_in, biometric_profiles.weight_lbs = weight_lbs
    WHERE biometric_profiles.user_id = user_id;
END//

CREATE PROCEDURE get_biometric_profiles(user_id INT)
BEGIN
	IF(user_id IS NULL OR user_id NOT IN (SELECT user_id FROM users)) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'User ID does not exist';
	END IF;
	SELECT age, gender, height_in, weight_lbs
    FROM biometric_profiles
    WHERE biometric_profiles.user_id = user_id;
END//

-- Triggers

-- Daily Sleep Log

CREATE TRIGGER insert_daily_sleep_log_audit
AFTER INSERT ON daily_sleep_logs
FOR EACH ROW
BEGIN
	INSERT INTO daily_sleep_logs_audit(log_audit_type, log_id, log_date, new_bed_time, new_wake_time, new_latency_mins, new_awakenings_count, new_rating_1_10)
	VALUES("Insert", new.log_id, new.log_date, new.bed_time, new.wake_time, new.latency_mins, new.awakenings_count, new.rating_1_10);
END//

CREATE TRIGGER update_daily_sleep_log_audit
AFTER UPDATE ON daily_sleep_logs
FOR EACH ROW
BEGIN
	INSERT INTO daily_sleep_logs_audit(log_audit_type, log_id, log_date, new_bed_time, old_bed_time, new_wake_time, old_wake_time, new_latency_mins, old_latency_mins, new_awakenings_count, old_awakenings_count, new_rating_1_10, old_rating_1_10)
	VALUES("Update", old.log_id, old.log_date, new.bed_time, old.bed_time, new.wake_time, old.wake_time, new.latency_mins, old.latency_mins, new.awakenings_count, old.awakenings_count, new.rating_1_10, old.rating_1_10);
END//

CREATE TRIGGER delete_daily_sleep_log_audit
AFTER DELETE ON daily_sleep_logs
FOR EACH ROW
BEGIN
	INSERT INTO daily_sleep_logs_audit(log_audit_type, log_id, log_date, old_bed_time, old_wake_time, old_latency_mins, old_awakenings_count, old_rating_1_10)
	VALUES("Delete", old.log_id, old.log_date, old.bed_time, old.wake_time, old.latency_mins, old.awakenings_count, old.rating_1_10);
END//

-- Pre-Sleep Behaviors

CREATE TRIGGER insert_pre_sleep_behavior_audit
AFTER INSERT ON pre_sleep_behaviors
FOR EACH ROW
BEGIN
	INSERT INTO pre_sleep_behaviors_audit(pre_sleep_audit_type, new_fatigue_score, new_alertness_score, new_caffeine_mg, new_caffeine_time, new_melatonin_mg, new_last_meal_hrs, new_last_meal_size, new_exercise_mins, new_exercise_intensity)
	VALUES("Insert", new.fatigue_score, new.alertness_score, new.caffeine_mg, new.caffeine_time, new.melatonin_mg, new.last_meal_hrs, new.last_meal_size, new.exercise_mins, new.exercise_intensity);
END//

CREATE TRIGGER update_pre_sleep_behavior_audit
AFTER UPDATE ON pre_sleep_behaviors
FOR EACH ROW
BEGIN
	INSERT INTO pre_sleep_behaviors_audit(pre_sleep_audit_type, new_fatigue_score, old_fatigue_score, new_alertness_score, old_alertness_score, new_caffeine_time, old_caffeine_time, new_caffeine_mg, old_caffeine_mg, new_melatonin_mg, old_melatonin_mg, new_last_meal_hrs, old_last_meal_hrs, new_last_meal_size, old_last_meal_size, new_exercise_mins, old_exercise_mins, new_exercise_intensity, old_exercise_intensity)
	VALUES("Update", new.fatigue_score, old.fatigue_score, new.alertness_score, old.alertness_score, new.caffeine_time, old.caffeine_time, new.caffeine_mg, old.caffeine_mg, new.melatonin_mg, old.melatonin_mg, new.last_meal_hrs, old.last_meal_hrs, new.last_meal_size, old.last_meal_size, new.exercise_mins, old.exercise_mins, new.exercise_intensity, old.exercise_intensity);
END//

CREATE TRIGGER delete_pre_sleep_behavior_audit
AFTER DELETE ON pre_sleep_behaviors
FOR EACH ROW
BEGIN
	INSERT INTO pre_sleep_behaviors_audit(pre_sleep_audit_type, old_fatigue_score, old_alertness_score, old_caffiene_time, old_caffeine_mg, old_melatonin_mg, old_last_meal_hrs, old_last_meal_size, old_exercise_mins, old_exercise_intensity)
	VALUES("Delete", old.fatigue_score, old.alertness_score, old.caffeine_time, old.caffeine_mg, old.melatonin_mg, old.last_meal_hrs, old.last_meal_size, old.exercise_mins, old.exercise_intensity);
END//

-- Schedule Events

CREATE TRIGGER insert_schedule_event_audit
AFTER INSERT ON schedule_events
FOR EACH ROW
BEGIN
	INSERT INTO schedule_events_audit(audit_type, event_id, new_event_name, new_start_time, new_end_time, new_event_date, new_instance_type, new_routine_frequency)
	VALUES("Insert", new.event_id, new.event_name, new.start_time, new.end_time, new.event_date, new.instance_type, new.routine_frequency);
END//

CREATE TRIGGER update_schedule_event_audit
AFTER UPDATE ON schedule_events
FOR EACH ROW
BEGIN
	INSERT INTO schedule_events_audit(audit_type, event_id, new_event_name, old_event_name, new_start_time, old_start_time, new_end_time, old_end_time, new_event_date, old_event_date, new_instance_type, old_instance_type, new_routine_frequency, old_routine_frequency)
	VALUES("Update", old.event_id, new.event_name, old.event_name, new.start_time, old.start_time, new.end_time, old.end_time, new.event_date, old.event_date, new.instance_type, old.instance_type, new.routine_frequency, old.routine_frequency);
END//

CREATE TRIGGER delete_schedule_event_audit
AFTER DELETE ON schedule_events
FOR EACH ROW
BEGIN
	INSERT INTO schedule_events_audit(audit_type, event_id, old_event_name, old_start_time, old_end_time, old_event_date, old_instance_type, old_routine_frequency)
	VALUES("Delete", old.event_id, old.event_name, old.start_time, old.end_time, old.event_date, old.instance_type, old.routine_frequency);
END//

DELIMITER ;