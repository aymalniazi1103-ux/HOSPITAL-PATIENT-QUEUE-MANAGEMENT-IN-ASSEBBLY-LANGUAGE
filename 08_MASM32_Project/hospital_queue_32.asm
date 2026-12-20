; =============================================================================
; Project Title : Hospital Queue Management System (Simplified 32-bit MASM)
; Course        : Computer Organization and Assembly Language (CS-226L)
; University    : Air University, Islamabad
; Environment   : Microsoft Visual Studio / MASM 32-bit / Irvine32 Library
; =============================================================================

INCLUDE Irvine32.inc

; =============================================================================
; CONSTANTS
; =============================================================================
MAX_SIZE        EQU 10                  ; Capacity per priority queue
MAX_TOKEN       EQU 99                  ; Token wraparound limit (1..99)
MAX_PATIENTS    EQU 100                 ; Maximum patient records
NUM_DOCTORS     EQU 4                   ; Fixed number of hardcoded doctors
NAME_LEN        EQU 32                  ; Max patient name length
BUF_LEN         EQU 64                  ; Input buffer length

STATUS_WAITING  EQU 0
STATUS_SERVED   EQU 1
STATUS_CANCEL   EQU 2

SAVE_MAGIC_VAL  EQU 32335148h           ; 'HQ32' file signature

; =============================================================================
; PATIENT RECORD STRUCTURE
; =============================================================================
PATIENT STRUCT
    id          DWORD 0                 ; Numeric ID (1 -> P001)
    token       DWORD 0                 ; Queue token (1..99)
    age         DWORD 0                 ; Patient age (0..150)
    doctor_idx  SDWORD -1               ; Assigned doctor index (0..3 or -1)
    priority    BYTE 'N'                ; 'E'=Emergency, 'U'=Urgent, 'N'=Normal
    status      BYTE STATUS_WAITING     ; 0=Waiting, 1=Served, 2=Cancelled
    gender      BYTE 'O'                ; 'M', 'F', or 'O'
    pad         BYTE 0                  ; Alignment byte
    p_name      BYTE NAME_LEN DUP(0)    ; Patient name
PATIENT ENDS

; =============================================================================
; DATA SEGMENT
; =============================================================================
.DATA

    ; --- Persistent Data Block (Saved/Loaded as one block) ---
    save_start      LABEL BYTE
    save_magic      DWORD SAVE_MAGIC_VAL
    next_patient_id DWORD 1             ; Next unique ID (1 -> P001)
    next_token      DWORD 1             ; Next queue token (1..99)
    total_served    DWORD 0             ; Served patient counter
    total_cancelled DWORD 0             ; Cancelled patient counter
    patient_count   DWORD 0             ; Total registered patients

    ; Three circular FIFO queues storing patient record indices (0..99)
    emerg_head      DWORD 0
    emerg_count     DWORD 0
    emerg_queue     DWORD MAX_SIZE DUP(0)

    urgent_head     DWORD 0
    urgent_count    DWORD 0
    urgent_queue    DWORD MAX_SIZE DUP(0)

    normal_head     DWORD 0
    normal_count    DWORD 0
    normal_queue    DWORD MAX_SIZE DUP(0)

    ; Hardcoded Doctors Availability & Assigned Patient Index
    doc_avail       BYTE 1, 1, 1, 1     ; 1 = Available, 0 = Busy
    doc_patient     SDWORD -1, -1, -1, -1

    patients        PATIENT MAX_PATIENTS DUP(<>)
    save_end        LABEL BYTE

    ; --- Hardcoded Doctor Names (Read-Only) ---
    doc0_str        BYTE "Dr. Ahmed - General Physician", 0
    doc1_str        BYTE "Dr. Sara  - Cardiologist", 0
    doc2_str        BYTE "Dr. Ali   - Neurologist", 0
    doc3_str        BYTE "Dr. Hina  - Orthopedic", 0
    doc_names       DWORD OFFSET doc0_str, OFFSET doc1_str
                    DWORD OFFSET doc2_str, OFFSET doc3_str

    ; --- File I/O ---
    data_filename   BYTE "hospital_data.dat", 0
    file_handle     HANDLE ?

    ; --- Input & Temporary Buffers ---
    input_buf       BYTE BUF_LEN DUP(0)
    tmp_name        BYTE NAME_LEN DUP(0)
    tmp_age         DWORD 0
    tmp_gender      BYTE 'O'
    tmp_prio        BYTE 'N'

    ; --- Banner & 10-Option Main Menu ---
    banner_msg      BYTE 0Dh, 0Ah
                    BYTE "====================================================", 0Dh, 0Ah
                    BYTE "        HOSPITAL QUEUE MANAGEMENT SYSTEM", 0Dh, 0Ah
                    BYTE "        Air University - COAL Lab (CS-226L)", 0Dh, 0Ah
                    BYTE "====================================================", 0Dh, 0Ah, 0

    menu_msg        BYTE 0Dh, 0Ah
                    BYTE "-------------------- MAIN MENU ---------------------", 0Dh, 0Ah
                    BYTE "   1. Register New Patient", 0Dh, 0Ah
                    BYTE "   2. Call Next Patient", 0Dh, 0Ah
                    BYTE "   3. View Waiting Queues", 0Dh, 0Ah
                    BYTE "   4. Search Patient", 0Dh, 0Ah
                    BYTE "   5. Cancel Patient Registration", 0Dh, 0Ah
                    BYTE "   6. Assign Doctor", 0Dh, 0Ah
                    BYTE "   7. View Doctor's Patients", 0Dh, 0Ah
                    BYTE "   8. Hospital Statistics Dashboard", 0Dh, 0Ah
                    BYTE "   9. Save Records", 0Dh, 0Ah
                    BYTE "  10. Exit System", 0Dh, 0Ah
                    BYTE "----------------------------------------------------", 0Dh, 0Ah
                    BYTE "Enter choice (1-10): ", 0

    ; --- Prompts & Validation Messages ---
    name_prompt     BYTE "Enter patient name: ", 0
    age_prompt      BYTE "Enter age (0-150): ", 0
    gender_prompt   BYTE "Enter gender (M/F/O): ", 0
    prio_prompt     BYTE "Enter priority (E = Emergency, U = Urgent, N = Normal): ", 0
    search_mode_p   BYTE "Search by: (1) Patient ID  (2) Queue Token : ", 0
    search_prompt   BYTE "Enter Patient ID (e.g., P001 or 1) or Token # (1-99): ", 0

    inv_choice_m    BYTE "Invalid choice! Please enter 1 to 10.", 0Dh, 0Ah, 0
    inv_num_m       BYTE "Invalid number! Please try again.", 0Dh, 0Ah, 0
    empty_str_m     BYTE "Input cannot be empty. Please try again.", 0Dh, 0Ah, 0
    inv_age_m       BYTE "Invalid age! Enter 0 to 150.", 0Dh, 0Ah, 0
    inv_gender_m    BYTE "Invalid gender! Enter M, F, or O.", 0Dh, 0Ah, 0
    inv_prio_m      BYTE "Invalid priority! Enter E, U, or N.", 0Dh, 0Ah, 0
    db_full_m       BYTE "Patient database full (max 100)!", 0Dh, 0Ah, 0
    queue_full_m    BYTE "Selected priority queue is full (max 10)!", 0Dh, 0Ah, 0

    ; --- Output & Status Strings ---
    reg_ok_1        BYTE "Registered! ID: ", 0
    reg_ok_2        BYTE " | Token #", 0
    reg_ok_3        BYTE " -> Added to queue (Count: ", 0
    close_paren     BYTE ")", 0Dh, 0Ah, 0

    call_emerg_m    BYTE ">> NOW SERVING [EMERGENCY] - ", 0
    call_urgent_m   BYTE ">> NOW SERVING [URGENT]    - ", 0
    call_normal_m   BYTE ">> NOW SERVING [NORMAL]    - ", 0
    no_wait_msg     BYTE "No patients waiting in any queue.", 0Dh, 0Ah, 0

    queue_hdr       BYTE "================== WAITING QUEUES ==================", 0Dh, 0Ah, 0
    queue_ftr       BYTE "====================================================", 0Dh, 0Ah, 0
    emerg_lbl       BYTE "[EMERGENCY] Queue (Count: ", 0
    urgent_lbl      BYTE "[URGENT]    Queue (Count: ", 0
    normal_lbl      BYTE "[NORMAL]    Queue (Count: ", 0
    colon_nl        BYTE "):", 0Dh, 0Ah, 0
    empty_lbl       BYTE "  (Empty)", 0Dh, 0Ah, 0

    lbl_token       BYTE " | Token #", 0
    lbl_sep         BYTE " | ", 0
    lbl_age         BYTE " | Age: ", 0
    lbl_gender      BYTE " | Gender: ", 0
    lbl_prio        BYTE " | Priority: ", 0
    lbl_doc         BYTE " | Doctor: ", 0
    lbl_status      BYTE " | Status: ", 0
    lbl_unassigned  BYTE "Unassigned", 0

    prio_str_e      BYTE "Emergency", 0
    prio_str_u      BYTE "Urgent", 0
    prio_str_n      BYTE "Normal", 0
    stat_str_w      BYTE "Waiting", 0
    stat_str_s      BYTE "Served", 0
    stat_str_c      BYTE "Cancelled", 0

    not_found_m     BYTE "No matching patient record found.", 0Dh, 0Ah, 0
    not_waiting_m   BYTE "Action denied: Patient is not currently waiting.", 0Dh, 0Ah, 0
    cancel_ok_m     BYTE "Registration cancelled for ", 0

    doc_hdr         BYTE "================ DOCTOR ASSIGNMENTS ================", 0Dh, 0Ah, 0
    doc_avail_m     BYTE " -> Available", 0Dh, 0Ah, 0
    doc_busy_m      BYTE " -> Assigned: ", 0
    doc_assigned_m  BYTE "Assigned ", 0
    doc_to_pat_m    BYTE " to ", 0
    doc_already_m   BYTE "Patient already has an assigned doctor.", 0Dh, 0Ah, 0
    doc_none_avail  BYTE "No doctors available right now!", 0Dh, 0Ah, 0

    stat_hdr        BYTE "=========== HOSPITAL STATISTICS DASHBOARD ==========", 0Dh, 0Ah, 0
    stat_reg_m      BYTE "  Total Patients Registered : ", 0
    stat_srv_m      BYTE "  Total Patients Served     : ", 0
    stat_wait_m     BYTE "  Total Patients Waiting    : ", 0
    stat_emg_m      BYTE "    - Emergency Waiting     : ", 0
    stat_urg_m      BYTE "    - Urgent Waiting        : ", 0
    stat_nrm_m      BYTE "    - Normal Waiting        : ", 0
    stat_can_m      BYTE "  Total Cancelled Patients  : ", 0
    stat_dav_m      BYTE "  Available Doctors         : ", 0
    stat_dbs_m      BYTE "  Busy Doctors              : ", 0

    load_ok_m       BYTE "[Data] Loaded saved records from hospital_data.dat.", 0Dh, 0Ah, 0
    load_none_m     BYTE "[Data] No saved file found. Starting fresh.", 0Dh, 0Ah, 0
    save_ok_m       BYTE "[Data] Records saved to hospital_data.dat.", 0Dh, 0Ah, 0
    save_err_m      BYTE "[Data] Error saving records!", 0Dh, 0Ah, 0

    exit_msg        BYTE 0Dh, 0Ah, "Shutting down. Total patients served: ", 0
    exit_bye        BYTE 0Dh, 0Ah, "Thank you for using Hospital Queue System!", 0Dh, 0Ah, 0

; =============================================================================
; CODE SEGMENT
; =============================================================================
.CODE

; -----------------------------------------------------------------------------
; main : Entry point, loads saved data, runs 10-option menu loop.
; -----------------------------------------------------------------------------
main PROC
    MOV     EDX, OFFSET banner_msg
    CALL    WriteString
    CALL    LoadRecords

MENU_LOOP:
    MOV     EDX, OFFSET menu_msg
    CALL    WriteString
    CALL    ReadUnsignedInt
    JC      BAD_CHOICE

    CMP     EAX, 1
    JE      OPT_1
    CMP     EAX, 2
    JE      OPT_2
    CMP     EAX, 3
    JE      OPT_3
    CMP     EAX, 4
    JE      OPT_4
    CMP     EAX, 5
    JE      OPT_5
    CMP     EAX, 6
    JE      OPT_6
    CMP     EAX, 7
    JE      OPT_7
    CMP     EAX, 8
    JE      OPT_8
    CMP     EAX, 9
    JE      OPT_9
    CMP     EAX, 10
    JE      OPT_10

BAD_CHOICE:
    MOV     EDX, OFFSET inv_choice_m
    CALL    WriteString
    JMP     MENU_LOOP

OPT_1:
    CALL    AddPatient
    JMP     MENU_LOOP
OPT_2:
    CALL    CallNext
    JMP     MENU_LOOP
OPT_3:
    CALL    ShowQueues
    JMP     MENU_LOOP
OPT_4:
    CALL    SearchPatient
    JMP     MENU_LOOP
OPT_5:
    CALL    CancelPatient
    JMP     MENU_LOOP
OPT_6:
    CALL    AssignDoctor
    JMP     MENU_LOOP
OPT_7:
    CALL    ViewDoctorPatients
    JMP     MENU_LOOP
OPT_8:
    CALL    ShowDashboard
    JMP     MENU_LOOP
OPT_9:
    CALL    SaveRecords
    JMP     MENU_LOOP

OPT_10:
    MOV     EDX, OFFSET exit_msg
    CALL    WriteString
    MOV     EAX, total_served
    CALL    WriteDec
    MOV     EDX, OFFSET exit_bye
    CALL    WriteString
    exit
main ENDP


; =============================================================================
; INPUT & UTILITY HELPERS
; =============================================================================

; ReadUnsignedInt : Reads line from console into EAX. CF=1 if invalid/empty.
ReadUnsignedInt PROC
    PUSH    ECX
    PUSH    EDX

    MOV     EDX, OFFSET input_buf
    MOV     ECX, BUF_LEN
    CALL    ReadString
    CMP     EAX, 0
    JE      RUI_FAIL

    MOV     ECX, EAX
    MOV     EDX, OFFSET input_buf
RUI_CHK:
    MOV     AL, [EDX]
    CMP     AL, '0'
    JB      RUI_FAIL
    CMP     AL, '9'
    JA      RUI_FAIL
    INC     EDX
    LOOP    RUI_CHK

    INVOKE  Str_length, OFFSET input_buf
    MOV     ECX, EAX
    MOV     EDX, OFFSET input_buf
    CALL    ParseDecimal32
    JMP     RUI_DONE

RUI_FAIL:
    STC
RUI_DONE:
    POP     EDX
    POP     ECX
    RET
ReadUnsignedInt ENDP


; ReadNonEmptyString : Prompts with EDX, reads non-empty string into EDI (max ECX).
ReadNonEmptyString PROC
    PUSH    EAX
    PUSH    EBX
    PUSH    ECX
    PUSH    EDX
    PUSH    ESI

    MOV     EBX, EDX
    MOV     ESI, ECX
RNES_LOOP:
    MOV     EDX, EBX
    CALL    WriteString
    MOV     EDX, EDI
    MOV     ECX, ESI
    CALL    ReadString
    CMP     EAX, 0
    JNE     RNES_OK
    MOV     EDX, OFFSET empty_str_m
    CALL    WriteString
    JMP     RNES_LOOP
RNES_OK:
    POP     ESI
    POP     EDX
    POP     ECX
    POP     EBX
    POP     EAX
    RET
ReadNonEmptyString ENDP


; ReadUpperChar : Reads line and returns uppercased first char in AL (0 if empty).
ReadUpperChar PROC
    PUSH    ECX
    PUSH    EDX
    MOV     EDX, OFFSET input_buf
    MOV     ECX, BUF_LEN
    CALL    ReadString
    CMP     EAX, 0
    JE      RUC_EMPTY
    MOV     AL, input_buf[0]
    CMP     AL, 'a'
    JB      RUC_DONE
    CMP     AL, 'z'
    JA      RUC_DONE
    SUB     AL, 20h
    JMP     RUC_DONE
RUC_EMPTY:
    XOR     AL, AL
RUC_DONE:
    POP     EDX
    POP     ECX
    RET
ReadUpperChar ENDP


; PrintPatientID : Prints EAX formatted as P001, P002, etc.
PrintPatientID PROC
    PUSH    EAX
    PUSH    ECX
    MOV     ECX, EAX
    MOV     AL, 'P'
    CALL    WriteChar
    CMP     ECX, 100
    JAE     PPID_NUM
    MOV     AL, '0'
    CALL    WriteChar
    CMP     ECX, 10
    JAE     PPID_NUM
    MOV     AL, '0'
    CALL    WriteChar
PPID_NUM:
    MOV     EAX, ECX
    CALL    WriteDec
    POP     ECX
    POP     EAX
    RET
PrintPatientID ENDP


; ParsePatientID : Reads "P001" or "1" into EAX. CF=1 on invalid input.
ParsePatientID PROC
    PUSH    ECX
    PUSH    EDX
    PUSH    ESI

    MOV     EDX, OFFSET input_buf
    MOV     ECX, BUF_LEN
    CALL    ReadString
    CMP     EAX, 0
    JE      PID_FAIL

    MOV     ESI, OFFSET input_buf
    MOV     AL, [ESI]
    CMP     AL, 'P'
    JE      PID_SKIP
    CMP     AL, 'p'
    JNE     PID_CHK
PID_SKIP:
    INC     ESI
PID_CHK:
    MOV     EDX, ESI
    CMP     BYTE PTR [EDX], 0
    JE      PID_FAIL
    XOR     ECX, ECX
PID_LOOP:
    MOV     AL, [EDX]
    CMP     AL, 0
    JE      PID_PARSE
    CMP     AL, '0'
    JB      PID_FAIL
    CMP     AL, '9'
    JA      PID_FAIL
    INC     EDX
    INC     ECX
    JMP     PID_LOOP
PID_PARSE:
    MOV     EDX, ESI
    CALL    ParseDecimal32
    JMP     PID_DONE
PID_FAIL:
    STC
PID_DONE:
    POP     ESI
    POP     EDX
    POP     ECX
    RET
ParsePatientID ENDP


; GetPatientPtr : Input EAX = index (0..99) -> Output ESI = OFFSET patients[EAX]
GetPatientPtr PROC
    PUSH    EAX
    PUSH    EDX
    MOV     EDX, SIZEOF PATIENT
    MUL     EDX
    MOV     ESI, OFFSET patients
    ADD     ESI, EAX
    POP     EDX
    POP     EAX
    RET
GetPatientPtr ENDP


; GetQueueInfo : Input AL = 'E'/'U'/'N' -> ESI=queue, EDI=head, EBX=count, CF=1 if bad
GetQueueInfo PROC
    CMP     AL, 'E'
    JE      GQI_E
    CMP     AL, 'U'
    JE      GQI_U
    CMP     AL, 'N'
    JE      GQI_N
    STC
    RET
GQI_E:
    MOV     ESI, OFFSET emerg_queue
    MOV     EDI, OFFSET emerg_head
    MOV     EBX, OFFSET emerg_count
    CLC
    RET
GQI_U:
    MOV     ESI, OFFSET urgent_queue
    MOV     EDI, OFFSET urgent_head
    MOV     EBX, OFFSET urgent_count
    CLC
    RET
GQI_N:
    MOV     ESI, OFFSET normal_queue
    MOV     EDI, OFFSET normal_head
    MOV     EBX, OFFSET normal_count
    CLC
    RET
GetQueueInfo ENDP


; =============================================================================
; CIRCULAR QUEUE OPERATIONS
; =============================================================================

; EnqueueIndex : Inserts patient index EAX into circular queue (ESI, EDI, EBX).
; Output: EAX = 1 on success, 0 if queue is full.
EnqueueIndex PROC
    PUSH    ECX
    PUSH    EDX
    MOV     ECX, [EBX]
    CMP     ECX, MAX_SIZE
    JAE     EQI_FULL

    PUSH    EAX
    MOV     EAX, [EDI]
    ADD     EAX, ECX
    XOR     EDX, EDX
    MOV     ECX, MAX_SIZE
    DIV     ECX                         ; EDX = (head + count) mod 10
    POP     EAX

    MOV     [ESI + EDX * TYPE DWORD], EAX
    INC     DWORD PTR [EBX]
    MOV     EAX, 1
    JMP     EQI_DONE
EQI_FULL:
    XOR     EAX, EAX
EQI_DONE:
    POP     EDX
    POP     ECX
    RET
EnqueueIndex ENDP


; DequeueIndex : Removes front patient index from queue (ESI, EDI, EBX) -> EAX.
DequeueIndex PROC
    PUSH    ECX
    MOV     ECX, [EDI]
    MOV     EAX, [ESI + ECX * TYPE DWORD]
    INC     ECX
    CMP     ECX, MAX_SIZE
    JB      DQI_OK
    XOR     ECX, ECX
DQI_OK:
    MOV     [EDI], ECX
    DEC     DWORD PTR [EBX]
    POP     ECX
    RET
DequeueIndex ENDP


; RemoveFromQueue : Removes patient index EAX from circular queue preserving FIFO.
RemoveFromQueue PROC
    PUSH    EAX
    PUSH    ECX
    PUSH    EDX
    PUSH    EBP

    MOV     ECX, [EBX]
    CMP     ECX, 0
    JE      RFQ_FAIL

    MOV     EDX, [EDI]                  ; cur = head
    XOR     EBP, EBP                    ; pos = 0
RFQ_FIND:
    CMP     [ESI + EDX * TYPE DWORD], EAX
    JE      RFQ_FOUND
    INC     EDX
    CMP     EDX, MAX_SIZE
    JB      RFQ_NEXT
    XOR     EDX, EDX
RFQ_NEXT:
    INC     EBP
    CMP     EBP, ECX
    JB      RFQ_FIND
RFQ_FAIL:
    STC
    JMP     RFQ_DONE

RFQ_FOUND:
    DEC     ECX                         ; last = count - 1
RFQ_SHIFT:
    CMP     EBP, ECX
    JAE     RFQ_SHIFT_DONE
    MOV     EAX, EDX
    INC     EAX
    CMP     EAX, MAX_SIZE
    JB      RFQ_SRC_OK
    XOR     EAX, EAX
RFQ_SRC_OK:
    PUSH    DWORD PTR [ESI + EAX * TYPE DWORD]
    POP     DWORD PTR [ESI + EDX * TYPE DWORD]
    MOV     EDX, EAX
    INC     EBP
    JMP     RFQ_SHIFT

RFQ_SHIFT_DONE:
    DEC     DWORD PTR [EBX]
    CLC
RFQ_DONE:
    POP     EBP
    POP     EDX
    POP     ECX
    POP     EAX
    RET
RemoveFromQueue ENDP


; ReleaseDoctor : Frees doctor assigned to patient ESI (if any).
ReleaseDoctor PROC
    PUSH    EAX
    MOV     EAX, (PATIENT PTR [ESI]).doctor_idx
    CMP     EAX, -1
    JE      RD_DONE
    MOV     doc_avail[EAX], 1
    MOV     doc_patient[EAX * TYPE SDWORD], -1
RD_DONE:
    POP     EAX
    RET
ReleaseDoctor ENDP


; =============================================================================
; DISPLAY & SEARCH HELPERS
; =============================================================================

; PrintPatientDetails : Prints all fields of patients[EAX].
PrintPatientDetails PROC
    PUSH    EAX
    PUSH    EDX
    PUSH    ESI

    CALL    GetPatientPtr
    MOV     EAX, (PATIENT PTR [ESI]).id
    CALL    PrintPatientID

    MOV     EDX, OFFSET lbl_token
    CALL    WriteString
    MOV     EAX, (PATIENT PTR [ESI]).token
    CALL    WriteDec

    MOV     EDX, OFFSET lbl_sep
    CALL    WriteString
    LEA     EDX, (PATIENT PTR [ESI]).p_name
    CALL    WriteString

    MOV     EDX, OFFSET lbl_age
    CALL    WriteString
    MOV     EAX, (PATIENT PTR [ESI]).age
    CALL    WriteDec

    MOV     EDX, OFFSET lbl_gender
    CALL    WriteString
    MOV     AL, (PATIENT PTR [ESI]).gender
    CALL    WriteChar

    MOV     EDX, OFFSET lbl_prio
    CALL    WriteString
    MOV     AL, (PATIENT PTR [ESI]).priority
    MOV     EDX, OFFSET prio_str_n
    CMP     AL, 'E'
    JNE     PPD_CHK_U
    MOV     EDX, OFFSET prio_str_e
    JMP     PPD_PRIO_OUT
PPD_CHK_U:
    CMP     AL, 'U'
    JNE     PPD_PRIO_OUT
    MOV     EDX, OFFSET prio_str_u
PPD_PRIO_OUT:
    CALL    WriteString

    MOV     EDX, OFFSET lbl_doc
    CALL    WriteString
    MOV     EAX, (PATIENT PTR [ESI]).doctor_idx
    CMP     EAX, -1
    JE      PPD_NO_DOC
    MOV     EDX, doc_names[EAX * TYPE DWORD]
    JMP     PPD_DOC_OUT
PPD_NO_DOC:
    MOV     EDX, OFFSET lbl_unassigned
PPD_DOC_OUT:
    CALL    WriteString

    MOV     EDX, OFFSET lbl_status
    CALL    WriteString
    MOV     AL, (PATIENT PTR [ESI]).status
    MOV     EDX, OFFSET stat_str_w
    CMP     AL, STATUS_SERVED
    JNE     PPD_CHK_C
    MOV     EDX, OFFSET stat_str_s
    JMP     PPD_STAT_OUT
PPD_CHK_C:
    CMP     AL, STATUS_CANCEL
    JNE     PPD_STAT_OUT
    MOV     EDX, OFFSET stat_str_c
PPD_STAT_OUT:
    CALL    WriteString
    CALL    Crlf

    POP     ESI
    POP     EDX
    POP     EAX
    RET
PrintPatientDetails ENDP


; FindPatientByQuery : Linear search by ID or Token (latest match first).
; Output: EAX = patient index, CF=0 if found; CF=1 if not found.
FindPatientByQuery PROC
    PUSH    EBX
    PUSH    ECX
    PUSH    EDX
    PUSH    ESI

FPQ_MODE:
    MOV     EDX, OFFSET search_mode_p
    CALL    WriteString
    CALL    ReadUnsignedInt
    JC      FPQ_BAD
    CMP     EAX, 1
    JE      FPQ_BY_ID
    CMP     EAX, 2
    JE      FPQ_BY_TOK
FPQ_BAD:
    MOV     EDX, OFFSET inv_num_m
    CALL    WriteString
    JMP     FPQ_MODE

FPQ_BY_ID:
    MOV     EDX, OFFSET search_prompt
    CALL    WriteString
    CALL    ParsePatientID
    JC      FPQ_MISS
    MOV     EBX, EAX
    MOV     ECX, patient_count
    CMP     ECX, 0
    JE      FPQ_MISS
FPQ_ID_L:
    DEC     ECX
    MOV     EAX, ECX
    CALL    GetPatientPtr
    CMP     (PATIENT PTR [ESI]).id, EBX
    JE      FPQ_HIT
    CMP     ECX, 0
    JA      FPQ_ID_L
    JMP     FPQ_MISS

FPQ_BY_TOK:
    MOV     EDX, OFFSET search_prompt
    CALL    WriteString
    CALL    ReadUnsignedInt
    JC      FPQ_MISS
    MOV     EBX, EAX
    MOV     ECX, patient_count
    CMP     ECX, 0
    JE      FPQ_MISS
FPQ_TOK_L:
    DEC     ECX
    MOV     EAX, ECX
    CALL    GetPatientPtr
    CMP     (PATIENT PTR [ESI]).token, EBX
    JE      FPQ_HIT
    CMP     ECX, 0
    JA      FPQ_TOK_L

FPQ_MISS:
    STC
    JMP     FPQ_DONE
FPQ_HIT:
    MOV     EAX, ECX
    CLC
FPQ_DONE:
    POP     ESI
    POP     EDX
    POP     ECX
    POP     EBX
    RET
FindPatientByQuery ENDP


; =============================================================================
; MENU FEATURES (1 - 9)
; =============================================================================

; 1. Register New Patient
AddPatient PROC
    PUSH    EAX
    PUSH    EBX
    PUSH    ECX
    PUSH    EDX
    PUSH    ESI
    PUSH    EDI

    CMP     patient_count, MAX_PATIENTS
    JB      AP_NAME
    MOV     EDX, OFFSET db_full_m
    CALL    WriteString
    JMP     AP_DONE

AP_NAME:
    MOV     EDX, OFFSET name_prompt
    MOV     EDI, OFFSET tmp_name
    MOV     ECX, NAME_LEN
    CALL    ReadNonEmptyString

AP_AGE:
    MOV     EDX, OFFSET age_prompt
    CALL    WriteString
    CALL    ReadUnsignedInt
    JC      AP_BAD_AGE
    CMP     EAX, 150
    JBE     AP_AGE_OK
AP_BAD_AGE:
    MOV     EDX, OFFSET inv_age_m
    CALL    WriteString
    JMP     AP_AGE
AP_AGE_OK:
    MOV     tmp_age, EAX

AP_GENDER:
    MOV     EDX, OFFSET gender_prompt
    CALL    WriteString
    CALL    ReadUpperChar
    CMP     AL, 'M'
    JE      AP_GOK
    CMP     AL, 'F'
    JE      AP_GOK
    CMP     AL, 'O'
    JE      AP_GOK
    MOV     EDX, OFFSET inv_gender_m
    CALL    WriteString
    JMP     AP_GENDER
AP_GOK:
    MOV     tmp_gender, AL

AP_PRIO:
    MOV     EDX, OFFSET prio_prompt
    CALL    WriteString
    CALL    ReadUpperChar
    CALL    GetQueueInfo
    JNC     AP_PRIO_OK
    MOV     EDX, OFFSET inv_prio_m
    CALL    WriteString
    JMP     AP_PRIO

AP_PRIO_OK:
    MOV     tmp_prio, AL
    MOV     ECX, [EBX]
    CMP     ECX, MAX_SIZE
    JB      AP_STORE
    MOV     EDX, OFFSET queue_full_m
    CALL    WriteString
    JMP     AP_DONE

AP_STORE:
    PUSH    ESI
    PUSH    EDI
    PUSH    EBX

    MOV     EAX, patient_count
    CALL    GetPatientPtr
    MOV     EAX, next_patient_id
    MOV     (PATIENT PTR [ESI]).id, EAX
    MOV     EAX, next_token
    MOV     (PATIENT PTR [ESI]).token, EAX
    MOV     EAX, tmp_age
    MOV     (PATIENT PTR [ESI]).age, EAX
    MOV     (PATIENT PTR [ESI]).doctor_idx, -1
    MOV     AL, tmp_prio
    MOV     (PATIENT PTR [ESI]).priority, AL
    MOV     (PATIENT PTR [ESI]).status, STATUS_WAITING
    MOV     AL, tmp_gender
    MOV     (PATIENT PTR [ESI]).gender, AL
    LEA     EDI, (PATIENT PTR [ESI]).p_name
    INVOKE  Str_copy, OFFSET tmp_name, EDI

    POP     EBX
    POP     EDI
    POP     ESI

    MOV     EAX, patient_count
    CALL    EnqueueIndex

    MOV     EDX, OFFSET reg_ok_1
    CALL    WriteString
    MOV     EAX, next_patient_id
    CALL    PrintPatientID
    MOV     EDX, OFFSET reg_ok_2
    CALL    WriteString
    MOV     EAX, next_token
    CALL    WriteDec
    MOV     EDX, OFFSET reg_ok_3
    CALL    WriteString
    MOV     EAX, [EBX]
    CALL    WriteDec
    MOV     EDX, OFFSET close_paren
    CALL    WriteString

    INC     patient_count
    INC     next_patient_id
    INC     next_token
    CMP     next_token, MAX_TOKEN
    JBE     AP_DONE
    MOV     next_token, 1

AP_DONE:
    POP     EDI
    POP     ESI
    POP     EDX
    POP     ECX
    POP     EBX
    POP     EAX
    RET
AddPatient ENDP


; 2. Call Next Patient (Emergency -> Urgent -> Normal; releases doctor)
CallNext PROC
    PUSH    EAX
    PUSH    EBX
    PUSH    EDX
    PUSH    ESI
    PUSH    EDI

    CMP     emerg_count, 0
    JE      CN_URGENT
    MOV     ESI, OFFSET emerg_queue
    MOV     EDI, OFFSET emerg_head
    MOV     EBX, OFFSET emerg_count
    MOV     EDX, OFFSET call_emerg_m
    JMP     CN_SERVE

CN_URGENT:
    CMP     urgent_count, 0
    JE      CN_NORMAL
    MOV     ESI, OFFSET urgent_queue
    MOV     EDI, OFFSET urgent_head
    MOV     EBX, OFFSET urgent_count
    MOV     EDX, OFFSET call_urgent_m
    JMP     CN_SERVE

CN_NORMAL:
    CMP     normal_count, 0
    JE      CN_EMPTY
    MOV     ESI, OFFSET normal_queue
    MOV     EDI, OFFSET normal_head
    MOV     EBX, OFFSET normal_count
    MOV     EDX, OFFSET call_normal_m

CN_SERVE:
    CALL    WriteString
    CALL    DequeueIndex                ; EAX = patient index
    CALL    GetPatientPtr
    MOV     (PATIENT PTR [ESI]).status, STATUS_SERVED
    CALL    ReleaseDoctor
    INC     total_served
    CALL    PrintPatientDetails
    JMP     CN_DONE

CN_EMPTY:
    MOV     EDX, OFFSET no_wait_msg
    CALL    WriteString
CN_DONE:
    POP     EDI
    POP     ESI
    POP     EDX
    POP     EBX
    POP     EAX
    RET
CallNext ENDP


; DisplaySingleQueue : Prints one circular queue (EDX=label, ESI=queue, EAX=head, ECX=count).
DisplaySingleQueue PROC
    PUSH    EAX
    PUSH    EBX
    PUSH    ECX
    PUSH    EDX

    MOV     EBX, EAX
    CALL    WriteString
    MOV     EAX, ECX
    CALL    WriteDec
    MOV     EDX, OFFSET colon_nl
    CALL    WriteString

    CMP     ECX, 0
    JNE     DSQ_LOOP
    MOV     EDX, OFFSET empty_lbl
    CALL    WriteString
    JMP     DSQ_DONE

DSQ_LOOP:
    MOV     EAX, [ESI + EBX * TYPE DWORD]
    CALL    PrintPatientDetails
    INC     EBX
    CMP     EBX, MAX_SIZE
    JB      DSQ_NEXT
    XOR     EBX, EBX
DSQ_NEXT:
    LOOP    DSQ_LOOP
DSQ_DONE:
    POP     EDX
    POP     ECX
    POP     EBX
    POP     EAX
    RET
DisplaySingleQueue ENDP


; 3. View Waiting Queues
ShowQueues PROC
    PUSH    EAX
    PUSH    ECX
    PUSH    EDX
    PUSH    ESI

    MOV     EDX, OFFSET queue_hdr
    CALL    WriteString

    MOV     EDX, OFFSET emerg_lbl
    MOV     ESI, OFFSET emerg_queue
    MOV     EAX, emerg_head
    MOV     ECX, emerg_count
    CALL    DisplaySingleQueue

    MOV     EDX, OFFSET urgent_lbl
    MOV     ESI, OFFSET urgent_queue
    MOV     EAX, urgent_head
    MOV     ECX, urgent_count
    CALL    DisplaySingleQueue

    MOV     EDX, OFFSET normal_lbl
    MOV     ESI, OFFSET normal_queue
    MOV     EAX, normal_head
    MOV     ECX, normal_count
    CALL    DisplaySingleQueue

    MOV     EDX, OFFSET queue_ftr
    CALL    WriteString

    POP     ESI
    POP     EDX
    POP     ECX
    POP     EAX
    RET
ShowQueues ENDP


; 4. Search Patient
SearchPatient PROC
    PUSH    EAX
    PUSH    EDX
    CALL    FindPatientByQuery
    JC      SP_MISS
    CALL    PrintPatientDetails
    JMP     SP_DONE
SP_MISS:
    MOV     EDX, OFFSET not_found_m
    CALL    WriteString
SP_DONE:
    POP     EDX
    POP     EAX
    RET
SearchPatient ENDP


; 5. Cancel Patient Registration
CancelPatient PROC
    PUSH    EAX
    PUSH    EBX
    PUSH    EDX
    PUSH    ESI
    PUSH    EDI

    CALL    FindPatientByQuery
    JC      CP_MISS

    MOV     EBX, EAX                    ; patient index
    CALL    GetPatientPtr
    CMP     (PATIENT PTR [ESI]).status, STATUS_WAITING
    JNE     CP_NOT_WAIT

    MOV     AL, (PATIENT PTR [ESI]).priority
    PUSH    ESI
    PUSH    EBX
    CALL    GetQueueInfo
    POP     EAX
    CALL    RemoveFromQueue
    POP     ESI

    CALL    ReleaseDoctor
    MOV     (PATIENT PTR [ESI]).status, STATUS_CANCEL
    INC     total_cancelled

    MOV     EDX, OFFSET cancel_ok_m
    CALL    WriteString
    MOV     EAX, (PATIENT PTR [ESI]).id
    CALL    PrintPatientID
    CALL    Crlf
    JMP     CP_DONE

CP_NOT_WAIT:
    MOV     EDX, OFFSET not_waiting_m
    CALL    WriteString
    JMP     CP_DONE
CP_MISS:
    MOV     EDX, OFFSET not_found_m
    CALL    WriteString
CP_DONE:
    POP     EDI
    POP     ESI
    POP     EDX
    POP     EBX
    POP     EAX
    RET
CancelPatient ENDP


; 6. Assign Doctor (Automatic first-available doctor assignment)
AssignDoctor PROC
    PUSH    EAX
    PUSH    EBX
    PUSH    ECX
    PUSH    EDX
    PUSH    ESI

    CALL    FindPatientByQuery
    JC      AD_MISS

    MOV     EBX, EAX                    ; patient index
    CALL    GetPatientPtr
    CMP     (PATIENT PTR [ESI]).status, STATUS_WAITING
    JNE     AD_NOT_WAIT
    CMP     (PATIENT PTR [ESI]).doctor_idx, -1
    JNE     AD_ALREADY

    ; Find first available doctor in doc_avail[0..3]
    XOR     ECX, ECX
AD_FIND_DOC:
    CMP     doc_avail[ECX], 1
    JE      AD_FOUND_DOC
    INC     ECX
    CMP     ECX, NUM_DOCTORS
    JB      AD_FIND_DOC

    MOV     EDX, OFFSET doc_none_avail
    CALL    WriteString
    JMP     AD_DONE

AD_FOUND_DOC:
    MOV     doc_avail[ECX], 0
    MOV     doc_patient[ECX * TYPE SDWORD], EBX
    MOV     (PATIENT PTR [ESI]).doctor_idx, ECX

    MOV     EDX, OFFSET doc_assigned_m
    CALL    WriteString
    MOV     EDX, doc_names[ECX * TYPE DWORD]
    CALL    WriteString
    MOV     EDX, OFFSET doc_to_pat_m
    CALL    WriteString
    MOV     EAX, (PATIENT PTR [ESI]).id
    CALL    PrintPatientID
    CALL    Crlf
    JMP     AD_DONE

AD_ALREADY:
    MOV     EDX, OFFSET doc_already_m
    CALL    WriteString
    JMP     AD_DONE
AD_NOT_WAIT:
    MOV     EDX, OFFSET not_waiting_m
    CALL    WriteString
    JMP     AD_DONE
AD_MISS:
    MOV     EDX, OFFSET not_found_m
    CALL    WriteString
AD_DONE:
    POP     ESI
    POP     EDX
    POP     ECX
    POP     EBX
    POP     EAX
    RET
AssignDoctor ENDP


; 7. View Doctor's Patients
ViewDoctorPatients PROC
    PUSH    EAX
    PUSH    ECX
    PUSH    EDX
    PUSH    ESI

    MOV     EDX, OFFSET doc_hdr
    CALL    WriteString

    XOR     ECX, ECX
VDP_LOOP:
    MOV     EDX, doc_names[ECX * TYPE DWORD]
    CALL    WriteString

    CMP     doc_avail[ECX], 1
    JE      VDP_AVAIL

    MOV     EDX, OFFSET doc_busy_m
    CALL    WriteString
    MOV     EAX, doc_patient[ECX * TYPE SDWORD]
    CALL    GetPatientPtr
    MOV     EAX, (PATIENT PTR [ESI]).id
    CALL    PrintPatientID
    MOV     EDX, OFFSET lbl_sep
    CALL    WriteString
    LEA     EDX, (PATIENT PTR [ESI]).p_name
    CALL    WriteString
    CALL    Crlf
    JMP     VDP_NEXT

VDP_AVAIL:
    MOV     EDX, OFFSET doc_avail_m
    CALL    WriteString

VDP_NEXT:
    INC     ECX
    CMP     ECX, NUM_DOCTORS
    JB      VDP_LOOP

    MOV     EDX, OFFSET queue_ftr
    CALL    WriteString

    POP     ESI
    POP     EDX
    POP     ECX
    POP     EAX
    RET
ViewDoctorPatients ENDP


; 8. Hospital Statistics Dashboard
ShowDashboard PROC
    PUSH    EAX
    PUSH    EBX
    PUSH    ECX
    PUSH    EDX

    MOV     EDX, OFFSET stat_hdr
    CALL    WriteString

    MOV     EDX, OFFSET stat_reg_m
    CALL    WriteString
    MOV     EAX, patient_count
    CALL    WriteDec
    CALL    Crlf

    MOV     EDX, OFFSET stat_srv_m
    CALL    WriteString
    MOV     EAX, total_served
    CALL    WriteDec
    CALL    Crlf

    MOV     EDX, OFFSET stat_wait_m
    CALL    WriteString
    MOV     EAX, emerg_count
    ADD     EAX, urgent_count
    ADD     EAX, normal_count
    CALL    WriteDec
    CALL    Crlf

    MOV     EDX, OFFSET stat_emg_m
    CALL    WriteString
    MOV     EAX, emerg_count
    CALL    WriteDec
    CALL    Crlf

    MOV     EDX, OFFSET stat_urg_m
    CALL    WriteString
    MOV     EAX, urgent_count
    CALL    WriteDec
    CALL    Crlf

    MOV     EDX, OFFSET stat_nrm_m
    CALL    WriteString
    MOV     EAX, normal_count
    CALL    WriteDec
    CALL    Crlf

    MOV     EDX, OFFSET stat_can_m
    CALL    WriteString
    MOV     EAX, total_cancelled
    CALL    WriteDec
    CALL    Crlf

    ; Count available doctors
    XOR     EAX, EAX
    XOR     ECX, ECX
SD_LOOP:
    CMP     doc_avail[ECX], 1
    JNE     SD_NEXT
    INC     EAX
SD_NEXT:
    INC     ECX
    CMP     ECX, NUM_DOCTORS
    JB      SD_LOOP

    MOV     EBX, NUM_DOCTORS
    SUB     EBX, EAX                    ; Busy doctors = 4 - available

    MOV     EDX, OFFSET stat_dav_m
    CALL    WriteString
    CALL    WriteDec
    CALL    Crlf

    MOV     EDX, OFFSET stat_dbs_m
    CALL    WriteString
    MOV     EAX, EBX
    CALL    WriteDec
    CALL    Crlf

    MOV     EDX, OFFSET queue_ftr
    CALL    WriteString

    POP     EDX
    POP     ECX
    POP     EBX
    POP     EAX
    RET
ShowDashboard ENDP


; 9. Save Records
SaveRecords PROC
    PUSH    EAX
    PUSH    ECX
    PUSH    EDX

    MOV     save_magic, SAVE_MAGIC_VAL
    MOV     EDX, OFFSET data_filename
    CALL    CreateOutputFile
    CMP     EAX, INVALID_HANDLE_VALUE
    JE      SR_ERR
    MOV     file_handle, EAX

    MOV     EDX, OFFSET save_start
    MOV     ECX, OFFSET save_end
    SUB     ECX, EDX
    CALL    WriteToFile
    PUSH    EAX
    MOV     EAX, file_handle
    CALL    CloseFile
    POP     EAX

    MOV     ECX, OFFSET save_end
    SUB     ECX, OFFSET save_start
    CMP     EAX, ECX
    JNE     SR_ERR

    MOV     EDX, OFFSET save_ok_m
    CALL    WriteString
    JMP     SR_DONE
SR_ERR:
    MOV     EDX, OFFSET save_err_m
    CALL    WriteString
SR_DONE:
    POP     EDX
    POP     ECX
    POP     EAX
    RET
SaveRecords ENDP


; LoadRecords : Loads saved records on startup if hospital_data.dat is valid.
LoadRecords PROC
    PUSH    EAX
    PUSH    ECX
    PUSH    EDX

    MOV     EDX, OFFSET data_filename
    CALL    OpenInputFile
    CMP     EAX, INVALID_HANDLE_VALUE
    JE      LR_NONE
    MOV     file_handle, EAX

    MOV     EDX, OFFSET save_start
    MOV     ECX, OFFSET save_end
    SUB     ECX, EDX
    CALL    ReadFromFile
    PUSHFD
    PUSH    EAX
    MOV     EAX, file_handle
    CALL    CloseFile
    POP     EAX
    POPFD
    JC      LR_NONE

    MOV     ECX, OFFSET save_end
    SUB     ECX, OFFSET save_start
    CMP     EAX, ECX
    JNE     LR_NONE
    CMP     save_magic, SAVE_MAGIC_VAL
    JNE     LR_NONE

    MOV     EDX, OFFSET load_ok_m
    CALL    WriteString
    JMP     LR_DONE
LR_NONE:
    MOV     EDX, OFFSET load_none_m
    CALL    WriteString
LR_DONE:
    POP     EDX
    POP     ECX
    POP     EAX
    RET
LoadRecords ENDP

END main
