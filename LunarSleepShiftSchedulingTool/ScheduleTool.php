<?php

$userID = $_SESSION['user_ID'];


/*
 |--------------------------------------------------------------------------
 | TIME HELPERS
 |--------------------------------------------------------------------------
 | HTML time inputs require 24-hour values such as "13:30".
 | These helpers let the schedule keep displaying times as "01:30 PM".
 */

function scheduleTimeToInput($time)
{
    if (empty($time)) {
        return "";
    }
    
    // Supports values already stored as HH:MM or HH:MM:SS.
    $date = DateTime::createFromFormat('!H:i', $time);
    
    if (!$date) {
        $date = DateTime::createFromFormat('!H:i:s', $time);
    }
    
    // Also supports the original schedule format, such as "01:30 PM".
    if (!$date) {
        $date = DateTime::createFromFormat('!g:i A', $time);
    }
    
    // Fallback for other valid time strings.
    if (!$date) {
        $timestamp = strtotime($time);
        
        if ($timestamp === false) {
            return "";
        }
        
        return date('H:i', $timestamp);
    }
    
    return $date->format('H:i');
}

function scheduleTimeForDisplay($time)
{
    if (empty($time)) {
        return "";
    }
    
    $inputTime = scheduleTimeToInput($time);
    
    if ($inputTime === "") {
        return htmlspecialchars($time);
    }
    
    $date = DateTime::createFromFormat('!H:i', $inputTime);
    
    return $date ? $date->format('h:i A') : htmlspecialchars($time);
}

/*
 * |----------------------------------
 * | creating events
 * |----------------------------------
 */

if (!isset($events) || !is_array($events)) {
    
    $stmt = $pdo->prepare(
        "SELECT *
     From schedule_events
     WHERE schedule_events.user_id = $userID;"
        );
    
    $stmt->execute();
    $events = $stmt->fetchAll();
    
    
}



/*
 * |----------------------------------
 * | POSTS
 * |----------------------------------
 */


if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $formType = $_POST['form_type'] ?? '';
    if ($formType == 'update_event') {
        $event_id = $_POST['event_id'] ?? '';
        $event_name = $_POST['event_name'] ?? '';
        $event_type = $_POST['instance_type'] ?? '';
        $start_time = $_POST['start_time'] ?? '';
        $end_time = $_POST['end_time'] ?? '';
        
        $stmt = $pdo->prepare(
            "UPDATE schedule_events
                    SET event_name = ?,
                    start_time = ?,
                    end_time = ?,
                    instance_type = ?
                    WHERE event_id = ?
                    AND user_id = ?;"
            );
        
        $stmt->execute([$event_name, $start_time, $end_time, $event_type, $event_id, $userID]);
        refresh();
    }
    else if ($formType == 'delete_event') {
        $event_id = $_POST['event_id'] ?? '';
        
        $stmt = $pdo->prepare(
            "DELETE FROM schedule_events
             WHERE event_id = ?;"
            );
        
        $stmt->execute([$event_id]);
        refresh();
    }
    else if ($formType === 'create_event') {
        $event_name = $_POST['event_name'] ?? '';
        $event_type = $_POST['instance_type'] ?? '';
        $start_time = $_POST['start_time'] ?? '';
        $end_time = $_POST['end_time'] ?? '';
        $event_date = $_POST['event_date'] ?? '';
        
        $stmt = $pdo->prepare(
            "CALL new_event(?, ?, ?, ?, ?, ?, ?)"
            );
        
        $stmt->execute([$userID, $event_name, $start_time, $end_time, $event_date, $event_type, "Daily"]);
        refresh();
        
        
    }
    else if ($formType === 'back_button') {
        unset($_SESSION['page']);
        refresh();
    }
}

?>

<style>

/* GENERAL */

.scheduler {
    max-width: 1100px;
    margin: 35px auto;
    padding: 0 20px;
    font-family: Arial, Helvetica, sans-serif;
    color: #24364b;
}


/* HEADER */

.scheduler-header {
    background: linear-gradient(135deg, #10243b, #1b4263);
    color: white;
    padding: 28px 32px;
    border-radius: 14px 14px 0 0;
}

.header-top {
    display: flex;
    justify-content: space-between;
    align-items: center;
    flex-wrap: wrap;
    gap: 15px;
}

.system-name {
    font-size: 13px;
    letter-spacing: 2px;
    color: #91c9ec;
    font-weight: bold;
}

.header-actions {
    display: flex;
    align-items: center;
    gap: 15px;
}

.header-actions form {
    margin: 0;
}

.system-status {
    background: #174c43;
    color: #9af0c9;
    padding: 8px 13px;
    border-radius: 20px;
    font-size: 11px;
    font-weight: bold;
    white-space: nowrap;
}

.scheduler-header h1 {
    margin: 25px 0 5px;
    font-size: 30px;
}

.scheduler-header p {
    color: #bdcede;
    margin: 0;
    font-size: 14px;
}


/* MAIN CONTENT */

.schedule-content {
    background: #f5f7fa;
    padding: 25px;
    border-radius: 0 0 14px 14px;
    box-shadow: 0 5px 20px rgba(20, 40, 60, 0.08);
}

.schedule-heading {
    display: flex;
    justify-content: space-between;
    align-items: center;
    flex-wrap: wrap;
    gap: 12px;
    margin-bottom: 22px;
}

.schedule-heading h2 {
    margin: 0;
    color: #193b5a;
    font-size: 21px;
}

.schedule-heading span {
    color: #718096;
    font-size: 12px;
    font-weight: bold;
    letter-spacing: 1px;
}


/* EVENT CARDS */

.event-list {
    display: flex;
    flex-direction: column;
    gap: 12px;
}

.event-card {
    display: grid;
    grid-template-columns: 115px 5px minmax(0, 1fr);
    align-items: stretch;
    background: white;
    border: 1px solid #e1e7ee;
    border-radius: 9px;
    overflow: hidden;
    transition: box-shadow 0.15s;
}

.event-card:hover {
    box-shadow: 0 4px 12px rgba(20, 40, 60, 0.09);
}

.event-time {
    padding: 18px 12px;
    display: flex;
    flex-direction: column;
    justify-content: center;
    color: #294c6c;
    font-weight: bold;
    font-size: 13px;
    text-align: center;
    background: #f8fafc;
}

.event-time small {
    color: #8290a0;
    font-size: 11px;
    margin: 5px 0;
    font-weight: normal;
}

.event-color {
    background: #2786bd;
}

.event-details {
    min-width: 0;
    padding: 15px 18px;
    display: flex;
    justify-content: space-between;
    align-items: center;
    gap: 15px;
    flex-wrap: wrap;
}

.event-information h3 {
    margin: 0 0 8px;
    color: #193b5a;
    font-size: 16px;
}


/* EVENT CATEGORIES */

.event-category {
    display: inline-block;
    padding: 5px 9px;
    border-radius: 5px;
    background: #e7f1f8;
    color: #28658c;
    font-size: 11px;
    font-weight: bold;
}

.category-Routine {
    background: #eee9fa;
    color: #7054ae;
}

.category-Single {
    background: #e2f4eb;
    color: #258158;
}

.category-Maintenance {
    background: #fff1df;
    color: #a66a20;
}

.category-Free-Time {
    background: #e9edf2;
    color: #586b80;
}

.category-Mission-Activity {
    background: #e1f1fb;
    color: #2473a4;
}


/* PSEUDO BUTTONS */

.pseudo-button {
    display: inline-flex;
    align-items: center;
    justify-content: center;
    padding: 9px 16px;
    border-radius: 7px;
    font-size: 12px;
    font-weight: bold;
    text-decoration: none;
    cursor: pointer;
    transition: all 0.2s ease;
    white-space: nowrap;
}

.event-buttons {
    display: flex;
    align-items: center;
    gap: 9px;
}

.event-buttons form {
    margin: 0;
}


/* BACK BUTTON */

.back-button {
    background: rgba(255, 255, 255, 0.10);
    color: white;
    border: 1px solid #8ba9c2;
    padding: 10px 17px;
    font-size: 13px;
}

.back-button:hover {
    background: white;
    color: #193b5a;
}

/* Allow positioning elements inside the header */
.scheduler-header {
    position: relative;
}

/* CREATE BUTTON */

/* Position the Create Event button */
/*
.create-event-form {
    position: absolute;
    right: 7%;
    bottom: 40px;
    margin: 0;
}
*/

/* Style the Create Event button */
.create-button {
    display: flex;
    align-items: center;
    justify-content: center;
    padding: 15px 0px;
    text-decoration: none;
    
    background: rgba(46, 204, 113);
    color: white;
    border: 1px solid #8ba9c2;
    font-size: 13px;
}

.create-button:hover {
    background: rgba(46, 180, 80);
}

.create-dropdown {
    display: flex;
    align-items: center;
    justify-content: center;
    min-width: 250px;
    padding: 15px 25px;
    text-decoration: none;
    
    background: rgba(46, 204, 113);
    color: white;
    border: 1px solid #8ba9c2;
    font-size: 13px;
}

.create-dropdown:hover {
    background: rgba(46, 180, 80);
}

/* CREATOR DROPDOWN */

.event-creator {
    display: none;
    grid-column: 1 / -1;
    min-width: 0;
    background: #f4f7fb;
    border-top: 1px solid #dce5ee;
    padding: 22px;
}

.event-creator.open {
    display: block;
}


/* EDIT BUTTON */

.edit-button {
    background: white;
    color: #2878a8;
    border: 1px solid #2878a8;
}

.edit-button:hover {
    background: #2878a8;
    color: white;
}


/* DELETE BUTTON */

.delete-button {
    background: white;
    color: #d9534f;
    border: 1px solid #d9534f;
}

.delete-button:hover {
    background: #d9534f;
    color: white;
}


/* EDITOR DROPDOWN */

.event-editor {
    display: none;
    grid-column: 1 / -1;
    min-width: 0;
    background: #f4f7fb;
    border-top: 1px solid #dce5ee;
    padding: 22px;
}

.event-editor.open {
    display: block;
}

.editor-heading {
    display: flex;
    justify-content: space-between;
    align-items: center;
    flex-wrap: wrap;
    gap: 10px;
    margin-bottom: 18px;
}

.editor-heading h3 {
    margin: 0;
    color: #193b5a;
    font-size: 17px;
}

.editor-heading span {
    color: #718096;
    font-size: 11px;
    font-weight: bold;
    letter-spacing: 1px;
}


/* EDITOR INPUTS */

.editor-table {
    display: grid;
    grid-template-columns: repeat(2, minmax(0, 1fr));
    gap: 15px;
}

.editor-field {
    display: flex;
    flex-direction: column;
    gap: 7px;
}

.editor-field label {
    color: #52677d;
    font-size: 12px;
    font-weight: bold;
}

.editor-field input,
.editor-field select {
    width: 100%;
    box-sizing: border-box;
    padding: 11px 12px;
    border: 1px solid #cbd6e2;
    border-radius: 6px;
    background: white;
    color: #24364b;
    font-size: 13px;
    outline: none;
}

.editor-field input:focus,
.editor-field select:focus {
    border-color: #2878a8;
    box-shadow: 0 0 0 3px rgba(40, 120, 168, 0.12);
}


/* EDITOR ACTIONS */

.editor-actions {
    display: flex;
    justify-content: flex-end;
    gap: 10px;
    margin-top: 20px;
}

.save-button {
    background: #2878a8;
    color: white;
    border: 1px solid #2878a8;
}

.save-button:hover {
    background: #1c5c85;
}

.cancel-button {
    background: white;
    color: #52677d;
    border: 1px solid #bdc9d5;
}

.cancel-button:hover {
    background: #e8edf3;
}


/* EMPTY SCHEDULE */

.empty-schedule {
    padding: 35px;
    text-align: center;
    color: #718096;
    background: white;
    border: 1px dashed #cbd5e1;
    border-radius: 9px;
}


/* MOBILE */

@media (max-width: 600px) {

    .scheduler {
        margin: 15px auto;
        padding: 0 10px;
    }

    .scheduler-header {
        padding: 22px;
    }

    .schedule-content {
        padding: 15px;
    }

    .event-card {
        grid-template-columns: 85px 4px minmax(0, 1fr);
    }

    .event-time {
        padding: 12px 5px;
        font-size: 11px;
    }

    .event-details {
        padding: 12px;
    }

    .event-buttons {
        width: 100%;
    }

    .event-buttons form {
        flex: 1;
    }

    .event-buttons .pseudo-button {
        width: 100%;
    }

    .header-actions {
        flex-wrap: wrap;
    }

    .editor-table {
        grid-template-columns: 1fr;
    }

    .editor-actions {
        flex-direction: column;
    }

    .editor-actions .pseudo-button {
        width: 100%;
    }

}

</style>


<div class="scheduler">


    <!-- HEADER -->

    <div class="scheduler-header">

        <div class="header-top">

            <div class="system-name">
                NASA // CREW OPERATIONS
            </div>

            <div class="header-actions">

                <form action="" method="POST">
                	<input type="hidden" name="form_type" value="back_button">

                    <a href="#"
                       class="pseudo-button back-button"
                       role="button"
                       onclick="this.closest('form').submit(); return false;">

                        &#8592; Back to Main Menu

                    </a>

                </form>

                <div class="system-status">
                    &#9679; SCHEDULE ACTIVE
                </div>

            </div>

        </div>
	
        <h1>Daily Mission Schedule</h1>

        <p>Lunar Sleep Shift Scheduling Tool</p>

    </div>
    
    <!-- Create new events -->
    
    <div class="creator-container">
        <a href="#"
           class="pseudo-button create-dropdown"
           role="button"
       	   aria-expanded="false"
       	   onclick="
           const editor = this.closest('.creator-container').querySelector('.event-creator');
           editor.classList.toggle('open');
           this.setAttribute('aria-expanded', editor.classList.contains('open'));
           return false;">

            + Create new event

        </a>
    	
    
        <!-- Create DROPDOWN -->

        <div class="event-creator">

            <div class="creator-heading">

                <h3>Create Event</h3>

            </div>


            <!-- UPDATE FORM -->

            <form action="" method="POST">

                <input type="hidden"
                       name="form_type"
                       value="create_event">


                <div class="editor-table">


                    <!-- EVENT NAME -->

                    <div class="editor-field">

                        <label>Event Name</label>

                        <input type="text"
                               name="event_name"
                               maxlength="100"
                               required>

                    </div>


                    <!-- EVENT CATEGORY -->

                    <div class="editor-field">

                        <label>Event Category</label>

                        <select name="instance_type" required>

                            <?php
                            $categories = [
                                "Routine",
                                "Single"
                            ];
                            ?>

                            <?php foreach ($categories as $category): ?>

                                <option
                                    value="<?= htmlspecialchars($category) ?>">

                                    <?= htmlspecialchars($category) ?>

                                </option>

                            <?php endforeach; ?>

                        </select>

                    </div>


                    <!-- START TIME -->

                    <div class="editor-field">

                        <label>Start Time</label>

                        <input type="time"
                               name="start_time"
                               value="<?= htmlspecialchars($startTimeInput) ?>"
                               required>

                    </div>


                    <!-- END TIME -->

                    <div class="editor-field">

                        <label>End Time</label>

                        <input type="time"
                               name="end_time"
                               value="<?= htmlspecialchars($endTimeInput) ?>"
                               required>

                    </div>
                    
                    <!-- Date -->

                    <div class="editor-field">

                        <label>Event Date</label>

                        <input type="date"
                               name="event_date"
                               required>

                    </div>


                </div>


                <!-- EDITOR BUTTONS -->

                <div class="editor-actions">
                
                	<!-- CANCEL -->

                    <a href="#"
                       class="pseudo-button cancel-button"
                       role="button"
                       onclick="
                    	   const container = this.closest('.creator-container');
                           const editor = container.querySelector('.event-creator');
                           const createButton = container.querySelector('.create-dropdown');
    
                           editor.classList.remove('open');
                           createButton.setAttribute('aria-expanded', 'false');
                           
                           return false;
                       ">

                        Cancel

                    </a>


                    <!-- Create button -->
                    	
        			<a href="#"
                       class="pseudo-button create-button"
                       role="button"
                       onclick="this.closest('form').submit(); return false;">

                        Create

                    </a>

                </div>

            </form>

        </div>
	</div>
	
	

    <!-- SCHEDULE CONTENT -->

    <div class="schedule-content">

        <div class="schedule-heading">

            <h2>Mission Timeline</h2>

            <span>DAILY VIEW</span>

        </div>


        <!-- EVENT LIST -->

        <div class="event-list">

            <?php if (empty($events)): ?>

                <div class="empty-schedule">
                    No events have been scheduled.
                </div>

            <?php else: ?>

                <?php foreach ($events as $event): ?>

                    <?php
                        $categoryClass = str_replace(
                            ' ',
                            '-',
                            $event['instance_type']
                        );

                        $startTimeInput = scheduleTimeToInput($event['start_time']);
                        $endTimeInput = scheduleTimeToInput($event['end_time']);
                        $event_date = $event['event_date'];
                    ?>

                    <div class="event-card">


                        <!-- TIME -->

                        <div class="event-time">

                            <?= htmlspecialchars(scheduleTimeForDisplay($event['start_time'])) ?>

                            <small>TO</small>

                            <?= htmlspecialchars(scheduleTimeForDisplay($event['end_time'])) ?>

                        </div>


                        <!-- COLOR BAR -->

                        <div class="event-color"></div>


                        <!-- EVENT INFORMATION -->

                        <div class="event-details">

                            <div class="event-information">

                                <h3>
                                    <?= htmlspecialchars($event['event_name']) ?>
                                </h3>

                                <span class="event-category category-<?= htmlspecialchars($categoryClass) ?>">
                                    <?= htmlspecialchars($event['instance_type']) ?>
                                </span>

                            </div>


                            <!-- EVENT BUTTONS -->

                            <div class="event-buttons">


                                <!-- EDIT BUTTON -->

                                <a href="#"
                                   class="pseudo-button edit-button"
                                   role="button"
                                   aria-expanded="false"
                                   onclick="
                                       const editor = this.closest('.event-card').querySelector('.event-editor');
                                       editor.classList.toggle('open');
                                       this.setAttribute('aria-expanded', editor.classList.contains('open'));
                                       return false;
                                   ">

                                    Edit

                                </a>


                                <!-- DELETE BUTTON -->

                                <form action="index.php" method="POST">

                                    <input type="hidden"
                                           name="form_type"
                                           value="delete_event">

                                    <input type="hidden"
                                           name="event_id"
                                           value="<?= htmlspecialchars((string)$event['event_id']) ?>">

                                    <a href="#"
                                       class="pseudo-button delete-button"
                                       role="button"
                                       onclick="
                                           if (confirm('Are you sure you want to delete this event?')) {
                                               this.closest('form').submit();
                                           }
                                           return false;
                                       ">

                                        Delete

                                    </a>

                                </form>

                            </div>

                        </div>


                        <!-- EDITOR DROPDOWN -->

                        <div class="event-editor">

                            <div class="editor-heading">

                                <h3>Edit Event Details</h3>

                                <span>
                                    EVENT ID: <?= (int)$event['event_id'] ?>
                                </span>

                            </div>


                            <!-- UPDATE FORM -->

                            <form action="" method="POST">

                                <input type="hidden"
                                       name="form_type"
                                       value="update_event">

                                <input type="hidden"
                                       name="event_id"
                                       value="<?= htmlspecialchars((string)$event['event_id']) ?>">


                                <div class="editor-table">


                                    <!-- EVENT NAME -->

                                    <div class="editor-field">

                                        <label>Event Name</label>

                                        <input type="text"
                                               name="event_name"
                                               value="<?= htmlspecialchars($event['event_name']) ?>"
                                               maxlength="100"
                                               required>

                                    </div>


                                    <!-- EVENT CATEGORY -->

                                    <div class="editor-field">

                                        <label>Event Category</label>

                                        <select name="instance_type" required>

                                            <?php
                                            $categories = [
                                                "Routine",
                                                "Single"
                                            ];
                                            ?>

                                            <?php foreach ($categories as $category): ?>

                                                <option
                                                    value="<?= htmlspecialchars($category) ?>"
                                                    <?= $event['instance_type'] === $category ? 'selected' : '' ?>>

                                                    <?= htmlspecialchars($category) ?>

                                                </option>

                                            <?php endforeach; ?>

                                        </select>

                                    </div>


                                    <!-- START TIME -->

                                    <div class="editor-field">

                                        <label>Start Time</label>

                                        <input type="time"
                                               name="start_time"
                                               value="<?= htmlspecialchars($startTimeInput) ?>"
                                               required>

                                    </div>


                                    <!-- END TIME -->

                                    <div class="editor-field">

                                        <label>End Time</label>

                                        <input type="time"
                                               name="end_time"
                                               value="<?= htmlspecialchars($endTimeInput) ?>"
                                               required>

                                    </div>
                                    
                                    <!-- Date -->

                                    <div class="editor-field">
                
                                        <label>Event Date</label>
                
                                        <input type="date"
                                               name="event_date"
                                               value="<?= htmlspecialchars($event_date) ?>"
                                               required>
                
                                    </div>


                                </div>


                                <!-- EDITOR BUTTONS -->

                                <div class="editor-actions">


                                    <!-- CANCEL -->

                                    <a href="#"
                                       class="pseudo-button cancel-button"
                                       role="button"
                                       onclick="
                                           const editor = this.closest('.event-editor');
                                           editor.classList.remove('open');
                                           const editButton = editor.closest('.event-card').querySelector('.edit-button');
                                           editButton.setAttribute('aria-expanded', 'false');
                                           return false;
                                       ">

                                        Cancel

                                    </a>


                                    <!-- SAVE CHANGES -->

                                    <a href="#"
                                       class="pseudo-button save-button"
                                       role="button"
                                       onclick="this.closest('form').submit(); return false;">

                                        Save Changes

                                    </a>


                                </div>

                            </form>

                        </div>


                    </div>

                <?php endforeach; ?>

            <?php endif; ?>

        </div>

    </div>

</div>
