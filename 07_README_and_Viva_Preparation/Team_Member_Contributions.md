# Individual Team Member Contributions

**Project:** Hospital Queue Management System (8086 Assembly Language)  
**Course:** Computer Organization and Assembly Language (CS-226L)  
**Class / Section:** BS-CS 3C (BSCS-3-C)  
**Instructor:** Wahab Ali  

All work was divided strictly according to Section 8 of the approved project proposal so that each member owned independent, testable 8086 procedures and corresponding documentation/testing deliverables.

---

## 1. Mubeen Amjad — Reg. No. `2501261`
- **Assigned Area:** Patient Registration & Input Validation
- **Owned Procedures:** `ADD_PATIENT`, `READ_CHAR`
- **Key Contributions:**
  - Implemented `READ_CHAR` using DOS `INT 21h (AH=01h)` for responsive single-keystroke input with echo.
  - Designed and coded `ADD_PATIENT` with case-insensitive priority validation (`E`/`e`, `N`/`n`) and an error re-prompt loop (`ASK_PRIORITY`) satisfying Test Case **T8**.
  - Implemented full-queue boundary guards (`CMP emerg_count, MAX_SIZE` and `CMP normal_count, MAX_SIZE`) preventing buffer overflow and preserving `next_token` on rejection (**T6**).
  - Implemented circular tail computation `tail = (head + count) mod 10` using 8086 `DIV BL`, base-indexed insertion `MOV [BX + SI], AL`, and token range wrapping (`1–99`).
- **Viva Focus Topics:** `INT 21h AH=01h`, priority validation loop, `DIV BL` modulo arithmetic, full-queue guard, and `next_token` wrap logic.

---

## 2. Muhammad Arham Ghani — Reg. No. `2501270`
- **Assigned Area:** Queue Dequeue Logic & Emergency Priority Scheduling
- **Owned Procedure:** `CALL_NEXT`
- **Key Contributions:**
  - Engineered the strict two-tier triage priority decision (`CMP emerg_count, 0` checked ahead of `normal_count`), ensuring Emergency patients are always served before earlier Normal patients (**T3**).
  - Implemented FIFO dequeue via base-indexed addressing (`MOV AL, [BX + SI]`) from `emerg_queue` and `normal_queue` (**T4**).
  - Implemented `O(1)` circular head advancement (`INC head` with wraparound `10 -> 0`), waiting-count decrement (`DEC`), and `total_served` tracking.
  - Implemented empty-queue safety check (`NO_PATIENTS`) printing `"No patients waiting."` when both queues are empty (**T5**).
- **Viva Focus Topics:** Emergency-first branching, FIFO circular head wraparound, preventing underflow on empty queues, and `NOW SERVING` output formatting.

---

## 3. Sharjeel Ahmed — Reg. No. `2501234`
- **Assigned Area:** Main Menu Loop & Console Output Utilities
- **Owned Procedures:** `MAIN`, `PRINT_STR`, `PRINT_NUM`
- **Key Contributions:**
  - Implemented `.MODEL SMALL` / `.STACK 100h` / `.DATA` initialization (`MOV AX, @DATA`, `MOV DS, AX`), startup banner, interactive `MENU_LOOP`, choice dispatching (`'1'`–`'4'`), invalid menu handling (**T7**), and clean DOS shutdown (`INT 21h, AH=4Ch`).
  - Built `PRINT_STR` (`INT 21h, AH=09h`) with stack preservation of `AX` for clean, reusable string rendering.
  - Designed `PRINT_NUM` from scratch (no external libraries) using `DIV 10` to extract tens and ones digits, suppress leading zeros for 1-digit tokens, convert binary values to ASCII (`ADD DL, '0'`), and display via `INT 21h, AH=02h`.
- **Viva Focus Topics:** Segment initialization (`DS`), `MENU_LOOP` jump table, `DIV 10` decimal conversion, why `AH` is saved in `BH`, and DOS `AH=09h`/`02h`/`4Ch`.

---

## 4. Aymal Khan Niazi — Reg. No. `2501231`
- **Assigned Area:** Queue Display, Circular Indexing Verification, Error Messages, Testing & Documentation
- **Owned Procedure & Deliverables:** `SHOW_QUEUES`, Error String Design, Testing **T1–T8** (+ **T9–T10**), Reports & Demo
- **Key Contributions:**
  - Built `SHOW_QUEUES` to traverse both `emerg_queue` and `normal_queue` circularly from `head` for `count` iterations using `CX` and the hardware `LOOP` instruction with `[BX + SI]` addressing and index wrap (`10 -> 0`).
  - Crafted consistent user-facing error messages (`inv_choice_m`, `inv_prio_m`, `emerg_full_m`, `norm_full_m`, `no_wait_msg`) matching the proposal specifications.
  - Executed and verified all 8 required test cases (**T1–T8**) plus circular wraparound (**T9**) and clean exit (**T10**) inside `emu8086`, capturing all 13 genuine screenshots and live memory variable proofs.
  - Coordinated the Final Project Report, COAL Lab Report, Demonstration PDF, and University Presentation deck.
- **Viva Focus Topics:** `LOOP` instruction and `CX=0` protection, circular traversal wraparound (`4 5 6 ... 13`), emu8086 Variables memory inspection, and test verification evidence.

---

## Contribution Summary Matrix

| Member | Reg. No. | Assembly Procedures | Testing & Docs Share | Overall Share |
|---|---|---|---|---|
| Mubeen Amjad | 2501261 | `ADD_PATIENT`, `READ_CHAR` | T1, T2, T6, T8 verification & validation section | 25% |
| Muhammad Arham Ghani | 2501270 | `CALL_NEXT` | T3, T4, T5 verification & architecture/priority section | 25% |
| Sharjeel Ahmed | 2501234 | `MAIN`, `PRINT_STR`, `PRINT_NUM` | T7, T10 verification & COAL instruction reference | 25% |
| Aymal Khan Niazi | 2501231 | `SHOW_QUEUES`, Error Messages | Full T1–T10 integration, screenshots, reports & slides | 25% |
