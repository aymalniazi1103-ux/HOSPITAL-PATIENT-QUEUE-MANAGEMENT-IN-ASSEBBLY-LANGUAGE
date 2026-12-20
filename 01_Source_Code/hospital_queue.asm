; =============================================================================
; Project Title : Hospital Queue Management System
; Course        : Computer Organization and Assembly Language (CS-226L)
; University    : Air University, Islamabad
; Class/Section : BS-CS 3C (BSCS-3-C)
; Instructor    : Wahab Ali
; Simulator     : emu8086 (8086 Assembly Language, DOS Interrupts INT 21h)
;
; Team Members & Modules:
;   1. Mubeen Amjad          (2501261) - ADD_PATIENT, READ_CHAR, Validation
;   2. Muhammad Arham Ghani  (2501270) - CALL_NEXT, Priority Queue Logic
;   3. Sharjeel Ahmed        (2501234) - MAIN Loop, Menu, PRINT_STR, PRINT_NUM
;   4. Aymal Khan Niazi      (2501231) - SHOW_QUEUES, Circular Indexing, Errors
;
; Description:
;   A menu-driven 8086 Assembly application for a hospital reception desk.
;   Maintains two circular FIFO queues (Emergency and Normal), each holding
;   up to 10 patient tokens (numbered 1 to 99). Emergency patients are always
;   called before Normal patients; within each priority, FIFO order is kept.
; =============================================================================

.MODEL SMALL
.STACK 100h

; =============================================================================
; DATA SEGMENT
; =============================================================================
.DATA

    ; --- Constants ---
    MAX_SIZE     EQU 10                 ; Maximum capacity per queue (10)

    ; --- Queue Data Structures (Circular Arrays) ---
    emerg_queue  DB 10 DUP(0)           ; Emergency waiting queue (10 bytes)
    normal_queue DB 10 DUP(0)           ; Normal waiting queue (10 bytes)

    emerg_head   DB 0                   ; Front index of Emergency queue (0-9)
    emerg_count  DB 0                   ; Current count in Emergency queue (0-10)

    normal_head  DB 0                   ; Front index of Normal queue (0-9)
    normal_count DB 0                   ; Current count in Normal queue (0-10)

    next_token   DB 1                   ; Next token to issue (1 to 99)
    total_served DB 0                   ; Total patients served in session

    ; --- Formatting & Banner Strings ---
    newline      DB 0Dh, 0Ah, '$'

    banner_msg   DB 0Dh, 0Ah
                 DB '============================================', 0Dh, 0Ah
                 DB '     HOSPITAL QUEUE MANAGEMENT SYSTEM', 0Dh, 0Ah
                 DB '     Air University - COAL Lab (CS-226L)', 0Dh, 0Ah
                 DB '============================================', 0Dh, 0Ah, '$'

    menu_msg     DB 0Dh, 0Ah
                 DB '---------------- MAIN MENU -----------------', 0Dh, 0Ah
                 DB '  1. Register patient', 0Dh, 0Ah
                 DB '  2. Call next patient', 0Dh, 0Ah
                 DB '  3. View waiting queues', 0Dh, 0Ah
                 DB '  4. Exit', 0Dh, 0Ah
                 DB '--------------------------------------------', 0Dh, 0Ah
                 DB 'Enter choice (1-4): $'

    ; --- Prompts ---
    prio_prompt  DB 'Enter priority (E = Emergency, N = Normal): $'

    ; --- Registration Output Messages ---
    reg_emerg_m1 DB 'Token issued: #$'
    reg_emerg_m2 DB ' -> Added to EMERGENCY queue. (Count: $'
    reg_norm_m2  DB ' -> Added to NORMAL queue. (Count: $'
    close_paren  DB ')', 0Dh, 0Ah, '$'

    ; --- Call Next Output Messages ---
    call_emerg_m DB '>> NOW SERVING [EMERGENCY] - Token #$'
    call_norm_m  DB '>> NOW SERVING [NORMAL]    - Token #$'
    no_wait_msg  DB 'No patients waiting.', 0Dh, 0Ah, '$'

    ; --- Queue Display Messages ---
    queue_hdr    DB '============= WAITING QUEUES ===============', 0Dh, 0Ah, '$'
    emerg_lbl    DB 'Emergency Queue (Count: $'
    normal_lbl   DB 'Normal Queue    (Count: $'
    colon_spc    DB '): $'
    empty_lbl    DB 'Empty$'
    served_lbl   DB 'Total Patients Served : $'
    queue_ftr    DB '============================================', 0Dh, 0Ah, '$'

    ; --- Error Messages ---
    inv_choice_m DB 'Invalid choice! Please select 1, 2, 3, or 4.', 0Dh, 0Ah, '$'
    inv_prio_m   DB 'Invalid priority! Please enter E or N.', 0Dh, 0Ah, '$'
    emerg_full_m DB 'Emergency queue full! Cannot register patient.', 0Dh, 0Ah, '$'
    norm_full_m  DB 'Normal queue full! Cannot register patient.', 0Dh, 0Ah, '$'

    ; --- Exit Messages ---
    exit_msg     DB 0Dh, 0Ah
                 DB '============================================', 0Dh, 0Ah
                 DB '  System shutting down. Total served: $'
    exit_bye     DB 0Dh, 0Ah
                 DB '  Thank you for using Hospital Queue System!', 0Dh, 0Ah
                 DB '============================================', 0Dh, 0Ah, '$'

; =============================================================================
; CODE SEGMENT
; =============================================================================
.CODE

; -----------------------------------------------------------------------------
; Procedure : MAIN
; Owner     : Sharjeel Ahmed (2501234)
; Purpose   : Initializes DS, prints banner, runs menu loop until Exit (4).
; -----------------------------------------------------------------------------
MAIN PROC
    MOV AX, @DATA               ; Load address of data segment
    MOV DS, AX                  ; Initialize DS register

    MOV DX, OFFSET banner_msg   ; Display program startup banner
    CALL PRINT_STR

MENU_LOOP:
    MOV DX, OFFSET menu_msg     ; Display main menu options
    CALL PRINT_STR

    CALL READ_CHAR              ; Read single keystroke into AL
    MOV BL, AL                  ; Save user menu choice in BL

    MOV DX, OFFSET newline      ; Move cursor to next line
    CALL PRINT_STR

    CMP BL, '1'                 ; Option 1: Register patient
    JE DO_REGISTER

    CMP BL, '2'                 ; Option 2: Call next patient
    JE DO_CALL_NEXT

    CMP BL, '3'                 ; Option 3: View waiting queues
    JE DO_SHOW_QUEUES

    CMP BL, '4'                 ; Option 4: Exit program
    JE DO_EXIT

    ; Any other key is invalid (Test Case T7)
    MOV DX, OFFSET inv_choice_m
    CALL PRINT_STR
    JMP MENU_LOOP

DO_REGISTER:
    CALL ADD_PATIENT
    JMP MENU_LOOP

DO_CALL_NEXT:
    CALL CALL_NEXT
    JMP MENU_LOOP

DO_SHOW_QUEUES:
    CALL SHOW_QUEUES
    JMP MENU_LOOP

DO_EXIT:
    MOV DX, OFFSET exit_msg     ; Display shutdown message with total served
    CALL PRINT_STR
    MOV AL, total_served
    CALL PRINT_NUM
    MOV DX, OFFSET exit_bye
    CALL PRINT_STR

    MOV AH, 4Ch                 ; DOS function 4Ch: Terminate program cleanly
    INT 21h
MAIN ENDP


; -----------------------------------------------------------------------------
; Procedure : PRINT_STR
; Owner     : Sharjeel Ahmed (2501234)
; Purpose   : Displays a '$'-terminated string using DOS INT 21h (AH=09h).
; Input     : DX = offset of string in DATA segment
; Preserves : AX
; -----------------------------------------------------------------------------
PRINT_STR PROC
    PUSH AX
    MOV AH, 09h                 ; DOS print string function
    INT 21h
    POP AX
    RET
PRINT_STR ENDP


; -----------------------------------------------------------------------------
; Procedure : READ_CHAR
; Owner     : Mubeen Amjad (2501261)
; Purpose   : Reads a single character from keyboard with echo (INT 21h, AH=01h).
; Output    : AL = ASCII code of key pressed
; -----------------------------------------------------------------------------
READ_CHAR PROC
    MOV AH, 01h                 ; DOS read character with echo
    INT 21h
    RET
READ_CHAR ENDP


; -----------------------------------------------------------------------------
; Procedure : PRINT_NUM
; Owner     : Sharjeel Ahmed (2501234)
; Purpose   : Converts an unsigned 8-bit number (0-99) in AL to decimal digits
;             using division by 10 (DIV) and prints it via INT 21h (AH=02h).
; Input     : AL = number to display (0 to 99)
; Preserves : AX, BX, DX
; -----------------------------------------------------------------------------
PRINT_NUM PROC
    PUSH AX
    PUSH BX
    PUSH DX

    MOV AH, 0                   ; Clear upper byte so AX = AL
    MOV BL, 10                  ; Divisor = 10
    DIV BL                      ; AL = quotient (tens), AH = remainder (ones)

    MOV BH, AH                  ; Save ones digit in BH (INT 21h modifies AH)

    CMP AL, 0                   ; Skip printing leading zero if number < 10
    JE PRINT_ONES_DIGIT

    MOV DL, AL                  ; Print tens digit
    ADD DL, '0'                 ; Convert numeric value (0-9) to ASCII ('0'-'9')
    MOV AH, 02h                 ; DOS display single character
    INT 21h

PRINT_ONES_DIGIT:
    MOV DL, BH                  ; Print ones digit
    ADD DL, '0'                 ; Convert numeric value to ASCII
    MOV AH, 02h
    INT 21h

    POP DX
    POP BX
    POP AX
    RET
PRINT_NUM ENDP


; -----------------------------------------------------------------------------
; Procedure : ADD_PATIENT
; Owner     : Mubeen Amjad (2501261)
; Purpose   : Prompts for priority (E/N), validates input (re-prompts on error),
;             checks queue capacity, issues next token (1-99), and inserts at
;             circular tail index: (head + count) mod 10.
; Preserves : AX, BX, DX, SI
; -----------------------------------------------------------------------------
ADD_PATIENT PROC
    PUSH AX
    PUSH BX
    PUSH DX
    PUSH SI

ASK_PRIORITY:
    MOV DX, OFFSET prio_prompt  ; Ask for E or N
    CALL PRINT_STR

    CALL READ_CHAR              ; Read priority character into AL
    MOV BL, AL                  ; Save input character in BL

    MOV DX, OFFSET newline
    CALL PRINT_STR

    ; Check for Emergency ('E' or 'e')
    CMP BL, 'E'
    JE ADD_EMERGENCY
    CMP BL, 'e'
    JE ADD_EMERGENCY

    ; Check for Normal ('N' or 'n')
    CMP BL, 'N'
    JE ADD_NORMAL
    CMP BL, 'n'
    JE ADD_NORMAL

    ; Invalid priority -> show error and ask again (Test Case T8)
    MOV DX, OFFSET inv_prio_m
    CALL PRINT_STR
    JMP ASK_PRIORITY

; --- Register into Emergency Circular Queue ---
ADD_EMERGENCY:
    CMP emerg_count, MAX_SIZE   ; Is Emergency queue full (count == 10)?
    JAE EMERG_IS_FULL

    ; Compute circular tail index = (emerg_head + emerg_count) mod 10
    MOV AL, emerg_head
    ADD AL, emerg_count
    MOV AH, 0
    MOV BL, MAX_SIZE
    DIV BL                      ; AH = remainder = (head + count) mod 10

    MOV BL, AH                  ; BX = tail index (0-9)
    MOV BH, 0
    MOV SI, OFFSET emerg_queue  ; SI = base address of emerg_queue
    MOV AL, next_token          ; AL = token number to issue
    MOV [BX + SI], AL           ; Store token at emerg_queue[tail]

    INC emerg_count             ; Increase Emergency waiting count

    ; Display confirmation with issued token and updated count
    MOV DX, OFFSET reg_emerg_m1
    CALL PRINT_STR
    MOV AL, next_token
    CALL PRINT_NUM
    MOV DX, OFFSET reg_emerg_m2
    CALL PRINT_STR
    MOV AL, emerg_count
    CALL PRINT_NUM
    MOV DX, OFFSET close_paren
    CALL PRINT_STR

    JMP ADVANCE_TOKEN

EMERG_IS_FULL:
    MOV DX, OFFSET emerg_full_m
    CALL PRINT_STR
    JMP ADD_DONE

; --- Register into Normal Circular Queue ---
ADD_NORMAL:
    CMP normal_count, MAX_SIZE  ; Is Normal queue full (count == 10)?
    JAE NORM_IS_FULL

    ; Compute circular tail index = (normal_head + normal_count) mod 10
    MOV AL, normal_head
    ADD AL, normal_count
    MOV AH, 0
    MOV BL, MAX_SIZE
    DIV BL                      ; AH = remainder = (head + count) mod 10

    MOV BL, AH                  ; BX = tail index (0-9)
    MOV BH, 0
    MOV SI, OFFSET normal_queue ; SI = base address of normal_queue
    MOV AL, next_token          ; AL = token number to issue
    MOV [BX + SI], AL           ; Store token at normal_queue[tail]

    INC normal_count            ; Increase Normal waiting count

    ; Display confirmation with issued token and updated count
    MOV DX, OFFSET reg_emerg_m1
    CALL PRINT_STR
    MOV AL, next_token
    CALL PRINT_NUM
    MOV DX, OFFSET reg_norm_m2
    CALL PRINT_STR
    MOV AL, normal_count
    CALL PRINT_NUM
    MOV DX, OFFSET close_paren
    CALL PRINT_STR

    JMP ADVANCE_TOKEN

NORM_IS_FULL:
    MOV DX, OFFSET norm_full_m  ; Test Case T6: Normal queue full
    CALL PRINT_STR
    JMP ADD_DONE

; --- Increment next_token (range 1 to 99, wraps back to 1 after 99) ---
ADVANCE_TOKEN:
    INC next_token
    CMP next_token, 100
    JB ADD_DONE
    MOV next_token, 1

ADD_DONE:
    POP SI
    POP DX
    POP BX
    POP AX
    RET
ADD_PATIENT ENDP


; -----------------------------------------------------------------------------
; Procedure : CALL_NEXT
; Owner     : Muhammad Arham Ghani (2501270)
; Purpose   : Serves the next patient using strict Emergency-first priority and
;             FIFO order within each queue. Advances circular head index:
;             head = (head + 1) mod 10, and decrements queue count.
;             Displays "No patients waiting." if both queues are empty.
; Preserves : AX, BX, DX, SI
; -----------------------------------------------------------------------------
CALL_NEXT PROC
    PUSH AX
    PUSH BX
    PUSH DX
    PUSH SI

    ; Step 1: Always check Emergency queue first (Test Case T3)
    CMP emerg_count, 0
    JE CHECK_NORMAL_QUEUE

    ; Fetch front token from Emergency queue
    MOV SI, OFFSET emerg_queue
    MOV BL, emerg_head
    MOV BH, 0
    MOV AL, [BX + SI]           ; AL = oldest Emergency token

    ; Advance circular head pointer: emerg_head = (emerg_head + 1) mod 10
    INC emerg_head
    CMP emerg_head, MAX_SIZE
    JB EMERG_HEAD_OK
    MOV emerg_head, 0

EMERG_HEAD_OK:
    DEC emerg_count             ; One fewer patient waiting in Emergency
    INC total_served            ; Increment session served counter

    ; Display called Emergency token
    MOV DX, OFFSET call_emerg_m
    CALL PRINT_STR
    CALL PRINT_NUM              ; AL still holds called token
    MOV DX, OFFSET newline
    CALL PRINT_STR
    JMP CALL_DONE

; Step 2: Emergency queue is empty -> check Normal queue (Test Case T4)
CHECK_NORMAL_QUEUE:
    CMP normal_count, 0
    JE NO_PATIENTS

    ; Fetch front token from Normal queue
    MOV SI, OFFSET normal_queue
    MOV BL, normal_head
    MOV BH, 0
    MOV AL, [BX + SI]           ; AL = oldest Normal token

    ; Advance circular head pointer: normal_head = (normal_head + 1) mod 10
    INC normal_head
    CMP normal_head, MAX_SIZE
    JB NORM_HEAD_OK
    MOV normal_head, 0

NORM_HEAD_OK:
    DEC normal_count            ; One fewer patient waiting in Normal
    INC total_served            ; Increment session served counter

    ; Display called Normal token
    MOV DX, OFFSET call_norm_m
    CALL PRINT_STR
    CALL PRINT_NUM              ; AL still holds called token
    MOV DX, OFFSET newline
    CALL PRINT_STR
    JMP CALL_DONE

; Step 3: Both queues are empty (Test Case T5)
NO_PATIENTS:
    MOV DX, OFFSET no_wait_msg
    CALL PRINT_STR

CALL_DONE:
    POP SI
    POP DX
    POP BX
    POP AX
    RET
CALL_NEXT ENDP


; -----------------------------------------------------------------------------
; Procedure : SHOW_QUEUES
; Owner     : Aymal Khan Niazi (2501231)
; Purpose   : Traverses both circular arrays from head for 'count' elements
;             using LOOP and displays all waiting tokens and queue counts.
; Preserves : AX, BX, CX, DX, SI
; -----------------------------------------------------------------------------
SHOW_QUEUES PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI

    MOV DX, OFFSET queue_hdr
    CALL PRINT_STR

    ; --- Display Emergency Queue ---
    MOV DX, OFFSET emerg_lbl
    CALL PRINT_STR
    MOV AL, emerg_count
    CALL PRINT_NUM
    MOV DX, OFFSET colon_spc
    CALL PRINT_STR

    CMP emerg_count, 0
    JNE PRINT_EMERG_ITEMS

    MOV DX, OFFSET empty_lbl
    CALL PRINT_STR
    JMP AFTER_EMERG_PRINT

PRINT_EMERG_ITEMS:
    MOV CL, emerg_count         ; CX = number of Emergency tokens to print
    MOV CH, 0
    MOV BL, emerg_head          ; BX = current circular index starting at head
    MOV BH, 0
    MOV SI, OFFSET emerg_queue  ; SI = base address of emerg_queue

EMERG_PRINT_LOOP:
    MOV AL, [BX + SI]           ; Load waiting token from circular array
    CALL PRINT_NUM

    MOV DL, ' '                 ; Print space separator between tokens
    MOV AH, 02h
    INT 21h

    INC BL                      ; Move to next circular index
    CMP BL, MAX_SIZE
    JB EMERG_IDX_OK
    MOV BL, 0                   ; Wrap index from 10 back to 0

EMERG_IDX_OK:
    LOOP EMERG_PRINT_LOOP       ; Decrement CX and repeat until CX == 0

AFTER_EMERG_PRINT:
    MOV DX, OFFSET newline
    CALL PRINT_STR

    ; --- Display Normal Queue ---
    MOV DX, OFFSET normal_lbl
    CALL PRINT_STR
    MOV AL, normal_count
    CALL PRINT_NUM
    MOV DX, OFFSET colon_spc
    CALL PRINT_STR

    CMP normal_count, 0
    JNE PRINT_NORM_ITEMS

    MOV DX, OFFSET empty_lbl
    CALL PRINT_STR
    JMP AFTER_NORM_PRINT

PRINT_NORM_ITEMS:
    MOV CL, normal_count        ; CX = number of Normal tokens to print
    MOV CH, 0
    MOV BL, normal_head         ; BX = current circular index starting at head
    MOV BH, 0
    MOV SI, OFFSET normal_queue ; SI = base address of normal_queue

NORM_PRINT_LOOP:
    MOV AL, [BX + SI]           ; Load waiting token from circular array
    CALL PRINT_NUM

    MOV DL, ' '                 ; Print space separator between tokens
    MOV AH, 02h
    INT 21h

    INC BL                      ; Move to next circular index
    CMP BL, MAX_SIZE
    JB NORM_IDX_OK
    MOV BL, 0                   ; Wrap index from 10 back to 0

NORM_IDX_OK:
    LOOP NORM_PRINT_LOOP        ; Decrement CX and repeat until CX == 0

AFTER_NORM_PRINT:
    MOV DX, OFFSET newline
    CALL PRINT_STR

    ; --- Display Total Served Summary ---
    MOV DX, OFFSET served_lbl
    CALL PRINT_STR
    MOV AL, total_served
    CALL PRINT_NUM
    MOV DX, OFFSET newline
    CALL PRINT_STR

    MOV DX, OFFSET queue_ftr
    CALL PRINT_STR

    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
SHOW_QUEUES ENDP

END MAIN
