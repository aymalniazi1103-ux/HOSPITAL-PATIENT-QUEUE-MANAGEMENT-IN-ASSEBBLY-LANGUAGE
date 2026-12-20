# Test Cases & Verification Matrix (T1–T10)

**Project:** Hospital Queue Management System (8086 Assembly)  
**Source File:** `01_Source_Code/hospital_queue.asm`  
**Verification Environment:** `C:\emu8086\emu8086.exe` (Real Execution — Zero Fabricated Results)

---

## Summary
- **Proposal-Required Test Cases (T1–T8):** **8 / 8 PASSED**
- **Extended Boundary Tests (T9–T10):** **2 / 2 PASSED**
- **Assembly Errors / Warnings:** **0**

---

## Detailed Verification Table

| ID | Test Case | Category | Input Sequence | Expected Output | Actual Observed Output in emu8086 | Evidence Screenshot | Status |
|---|---|---|---|---|---|---|---|
| **T1** | Register a normal patient | Normal | Option `1`, then `N` | Token `1` issued; Normal queue count becomes `1` | `Token issued: #1 -> Added to NORMAL queue. (Count: 1)` | `04_T1_T2_register_normal_and_emergency.png` | **PASS** |
| **T2** | Register an emergency patient | Normal | Option `1`, then `E` | Next token (`2`) issued; Emergency queue count becomes `1` | `Token issued: #2 -> Added to EMERGENCY queue. (Count: 1)` | `04_T1_T2_register_normal_and_emergency.png` | **PASS** |
| **T3** | Emergency priority | Priority | Register Normal `#1`, Normal `#2`, Emergency `#3`; View (`3`); Option `2` | Token `3` is called first | View showed `Emergency (Count: 1): 3`, `Normal (Count: 2): 1 2`; Option `2` output `>> NOW SERVING [EMERGENCY] - Token #3` | `06_T3_emergency_priority.png` & `13_emu8086_variables_memory.png` | **PASS** |
| **T4** | First-come-first-served (FIFO) | FIFO | Option `2` repeatedly with only Normal tokens `#1`, `#2` waiting | Tokens called in registration order (`#1`, then `#2`) | First call: `>> NOW SERVING [NORMAL] - Token #1`; Second call: `>> NOW SERVING [NORMAL] - Token #2` | `07_T4_normal_fifo_order.png` | **PASS** |
| **T5** | Empty queues | Boundary | Option `2` with both queues empty | `"No patients waiting"` message | View confirmed both queues `Count: 0: Empty`; Option `2` output `No patients waiting.` | `08_T5_empty_queues_boundary.png` | **PASS** |
| **T6** | Queue full | Boundary | Register 10 Normal patients (`#1`–`#10`), then register 11th Normal patient (`1`, `N`) | `"Normal queue full"` message; no token added | View confirmed `Normal Queue (Count: 10): 1 2 3 4 5 6 7 8 9 10`; 11th attempt output `Normal queue full! Cannot register patient.` (count stayed 10, `next_token` not wasted) | `09_T6_queue_full_boundary.png` | **PASS** |
| **T7** | Invalid menu choice | Invalid Input | Press key `9` at the Main Menu | `"Invalid choice"` message; menu shown again | Output `Invalid choice! Please select 1, 2, 3, or 4.` and immediately re-displayed Main Menu | `10_T7_invalid_menu_choice.png` | **PASS** |
| **T8** | Invalid priority | Invalid Input | Option `1`, then `X` (followed by valid `E`) | Error message; priority asked again | Output `Invalid priority! Please enter E or N.`, re-prompted for priority, and upon `e` issued Token `#3` cleanly | `11_T8_invalid_priority_input.png` | **PASS** |
| **T9*** | Circular queue wraparound | Extended Boundary | Fill Normal (`#1`–`#10`), Call Next 3 times (serves `#1`–`#3`, `head` becomes `3`), register 3 Normal (`#11`–`#13`), View (`3`) | Tail wraps to indices `[0], [1], [2]`; queue prints `4..13` in FIFO order | Output `Normal Queue (Count: 10): 4 5 6 7 8 9 10 11 12 13` and `Total Patients Served: 3` | `12_circular_wraparound_and_exit.png` | **PASS** |
| **T10*** | Clean program termination | Extended Functional | Option `4` at Main Menu | Displays served summary and terminates cleanly via DOS `INT 21h, AH=4Ch` | Output `System shutting down. Total served: 3` + Goodbye banner and exited cleanly | `12_circular_wraparound_and_exit.png` | **PASS** |

---

## Live Memory Inspection Verification (`13_emu8086_variables_memory.png`)

Captured directly from emu8086's **Variables** window right after registering Normal `#1`, Normal `#2`, and Emergency `#3`:

| Variable | Observed Hex Value | Decimal Meaning | Expected | Match |
|---|---|---|---|---|
| `EMERG_QUEUE[0]` | `03h` | Token `#3` waiting at front of Emergency queue | `03h` | YES |
| `NORMAL_QUEUE[0]` | `01h` | Token `#1` waiting at front of Normal queue | `01h` | YES |
| `EMERG_HEAD` | `00h` | Emergency front index = `0` | `00h` | YES |
| `EMERG_COUNT` | `01h` | 1 patient waiting in Emergency queue | `01h` | YES |
| `NORMAL_HEAD` | `00h` | Normal front index = `0` | `00h` | YES |
| `NORMAL_COUNT` | `02h` | 2 patients waiting in Normal queue | `02h` | YES |
| `NEXT_TOKEN` | `04h` | Next token to be issued = `#4` | `04h` | YES |
| `TOTAL_SERVED` | `00h` | 0 patients served so far | `00h` | YES |
