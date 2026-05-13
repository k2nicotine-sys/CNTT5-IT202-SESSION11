CREATE DATABASE bt5;
USE bt5;
DELIMITER //

CREATE PROCEDURE sp_FindAvailableBed(
    IN p_dept_id INT,
    OUT p_bed_id INT
)
BEGIN
    SELECT bed_id INTO p_bed_id
    FROM Beds
    WHERE dept_id = p_dept_id
      AND status = 'Available'
    LIMIT 1
    FOR UPDATE;
END //

DELIMITER ;


DELIMITER //

CREATE PROCEDURE sp_TransferBed(
    IN p_patient_id INT,
    IN p_dept_id INT,
    OUT p_new_bed_id INT,
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_status VARCHAR(20);
    DECLARE v_old_bed INT;
    DECLARE v_dept_name VARCHAR(100);

    SELECT status, bed_id INTO v_status, v_old_bed
    FROM Patients
    WHERE patient_id = p_patient_id;

    IF v_status IS NULL THEN
        SET p_message = 'Patient not found';
        SET p_new_bed_id = NULL;

    ELSEIF v_status = 'Completed' THEN
        SET p_message = 'Reject: Patient already discharged';
        SET p_new_bed_id = NULL;

    ELSE
        SELECT dept_name INTO v_dept_name
        FROM Departments
        WHERE dept_id = p_dept_id;

        IF v_dept_name IS NULL THEN
            SET p_message = 'Department not found';
            SET p_new_bed_id = NULL;

        ELSE
            START TRANSACTION;

            CALL sp_FindAvailableBed(p_dept_id, p_new_bed_id);

            IF p_new_bed_id IS NULL THEN
                ROLLBACK;
                SET p_message = CONCAT('Reject: Department ', v_dept_name, ' is full');

            ELSE
                UPDATE Beds
                SET status = 'Occupied'
                WHERE bed_id = p_new_bed_id;

                UPDATE Beds
                SET status = 'Available'
                WHERE bed_id = v_old_bed;

                UPDATE Patients
                SET bed_id = p_new_bed_id
                WHERE patient_id = p_patient_id;

                COMMIT;

                SET p_message = 'Transfer successful';
            END IF;
        END IF;
    END IF;
END //

DELIMITER ;


CALL sp_TransferBed(1, 2, @bed, @msg);
SELECT @bed, @msg;

CALL sp_TransferBed(1, 999, @bed, @msg);
SELECT @bed, @msg;

CALL sp_TransferBed(2, 2, @bed, @msg);
SELECT @bed, @msg;

CALL sp_TransferBed(999, 2, @bed, @msg);
SELECT @bed, @msg;