# Hospital Queue Management System — 8086 Assembly Language (CS-226L)

**University:** Air University, Islamabad  
**Department:** Computer Science  
**Course:** Computer Organization and Assembly Language (CS-226L)  
**Class / Section:** BS-CS 3C (BSCS-3-C)  
**Instructor:** Wahab Ali  
**Simulator:** emu8086 (8086 Assembly Language, DOS Interrupts `INT 21h`)

---

## 1. Project Overview

The **Hospital Queue Management System** is a complete, menu-driven 8086 Assembly application designed for a hospital outpatient reception desk. Built strictly within the CS-226L COAL lab syllabus (with zero external libraries), it manages two fixed-capacity **circular FIFO queues**—one for **Emergency** patients and one for **Normal** patients—holding up to **10 patients each**.

### Key Features
- **Automatic Token Generation (1–99):** Sequentially issues unique tokens (wrapping cleanly from `99` back to `1`) and only advances the token counter on successful registration.
- **Dual Circular Queues (`O(1)` Operations):** Uses two 10-byte `DB` arrays (`emerg_queue`, `normal_queue`) with `(head, count)` pointers and modulo-10 arithmetic (`(head + count) mod 10` via `DIV BL`), eliminating array shifting.
- **Strict Emergency Priority + FIFO Order:** Calling the next patient (`Option 2`) always serves the oldest **Emergency** patient first; when the Emergency queue is empty, it serves the oldest **Normal** patient in FIFO order.
- **Live Queue Display (`Option 3`):** Traverses both circular queues via the hardware `LOOP` instruction and `[BX + SI]` base-indexed addressing, printing all waiting token numbers, queue counts, and total patients served.
- **Complete Input Validation & Boundary Handling:**
  - Rejects invalid menu choices (`Invalid choice!`) and re-displays the menu.
  - Rejects invalid priority keys (`Invalid priority!`) and immediately re-prompts (`E` / `N`, case-insensitive).
  - Prevents buffer overflow when a queue reaches 10 patients (`Normal queue full!` / `Emergency queue full!`).
  - Handles empty queues safely (`No patients waiting.`).

---

## 2. Project Folder Structure

```text
Coal Project V2/
├── README.md                                                    # Quick-start project overview
├── 01_Source_Code/
│   └── hospital_queue.asm                                       # Complete, commented 8086 Assembly source code
├── 02_Final_Project_Report/
│   ├── Final_Project_Report.docx                                # Editable Microsoft Word Final Project Report
│   └── Final_Project_Report.pdf                                 # Submission-ready PDF Final Project Report
├── 03_COAL_Lab_Report/
│   ├── COAL_Lab_Report.docx                                     # Editable Microsoft Word COAL Lab Report
│   └── COAL_Lab_Report.pdf                                      # Submission-ready PDF COAL Lab Report
├── 04_Demonstration_Report/
│   └── Hospital_Queue_Demonstration_Report.pdf                  # Dedicated visual walkthrough & testing PDF
├── 05_Presentation/
│   └── Hospital_Queue_Management_Presentation.pptx              # 12-slide university defense PowerPoint
├── 06_Screenshots_and_Testing_Evidence/
│   ├── 01_emu8086_editor_source.png                             # Source loaded in emu8086 editor
│   ├── 02_emu8086_emulator_registers.png                        # Disassembly & 8086 CPU registers
│   ├── 03_main_menu_startup.png                                 # Startup banner & Main Menu
│   ├── 04_T1_T2_register_normal_and_emergency.png               # T1 (Normal #1) & T2 (Emergency #2)
│   ├── 05_view_queues_populated.png                             # Option 3: View populated queues
│   ├── 06_T3_emergency_priority.png                             # T3: Emergency #3 called before Normal #1, #2
│   ├── 07_T4_normal_fifo_order.png                              # T4: Normal FIFO (#1 then #2)
│   ├── 08_T5_empty_queues_boundary.png                          # T5: Empty queue ('No patients waiting.')
│   ├── 09_T6_queue_full_boundary.png                            # T6: Queue full on 11th Normal patient
│   ├── 10_T7_invalid_menu_choice.png                            # T7: Invalid menu key '9'
│   ├── 11_T8_invalid_priority_input.png                         # T8: Invalid priority 'X' & recovery
│   ├── 12_circular_wraparound_and_exit.png                      # T9 (Circular Wrap 4..13) & T10 (Clean Exit)
│   ├── 13_emu8086_variables_memory.png                          # Live emu8086 Variables memory inspector
│   └── Diagrams/                                                # High-resolution 300-DPI architecture/flow diagrams
└── 07_README_and_Viva_Preparation/
    ├── README.md                                                # Full setup & execution guide
    ├── Test_Cases_and_Verification_Matrix.md                    # Complete T1–T10 verification log
    ├── Viva_Voce_Questions_and_Answers.md                       # 25 CS-226L viva defense Q&As
    └── Team_Member_Contributions.md                             # Individual team responsibilities & talking points
```

---

## 3. Installation & Execution Instructions (emu8086)

### Prerequisites
- Windows PC (Windows 7 / 10 / 11)
- **emu8086** (v4.08 or compatible) installed (e.g., `C:\emu8086\emu8086.exe`)

### Step-by-Step Execution
1. Launch **emu8086**.
2. Click **Open** (or `File -> Open`) and select:
   `01_Source_Code\hospital_queue.asm`
3. Click the **emulate** toolbar button (or press `F5`).
   - emu8086 assembles the `.MODEL SMALL` program with **0 errors** and opens the **8086 Emulator** window.
4. *(Optional)* Click **vars** in the Emulator window to observe live RAM values of `EMERG_QUEUE`, `NORMAL_QUEUE`, `EMERG_HEAD`, `EMERG_COUNT`, `NORMAL_HEAD`, `NORMAL_COUNT`, `NEXT_TOKEN`, and `TOTAL_SERVED`.
5. Click **run** in the Emulator window. The **emulator screen (80x25 chars)** opens showing the Hospital Queue Management System banner and Main Menu.
6. Use single keystrokes (no Enter key required):
   - Press `1` -> then `E` (Emergency) or `N` (Normal) to register a patient.
   - Press `2` -> call the next highest-priority patient.
   - Press `3` -> view waiting queues, counts, and total served.
   - Press `4` -> view session summary and exit cleanly (`INT 21h, AH=4Ch`).

---

## 4. Team Members

| # | Name | Registration No. | Primary Responsibility |
|---|---|---|---|
| 1 | **Mubeen Amjad** | `2501261` | Registration & input validation (`ADD_PATIENT`, `READ_CHAR`) |
| 2 | **Muhammad Arham Ghani** | `2501270` | Queue logic & emergency priority (`CALL_NEXT`) |
| 3 | **Sharjeel Ahmed** | `2501234` | Menu & display (`MAIN` loop, `PRINT_STR`, `PRINT_NUM`) |
| 4 | **Aymal Khan Niazi** | `2501231` | Error messages, `SHOW_QUEUES`, circular indexing, T1–T8 testing, report & demo |
