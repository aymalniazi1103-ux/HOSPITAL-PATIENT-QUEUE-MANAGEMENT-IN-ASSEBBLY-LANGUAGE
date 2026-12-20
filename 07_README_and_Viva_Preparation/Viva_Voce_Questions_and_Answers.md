# Viva Voce Questions & Model Answers — Hospital Queue Management System (CS-226L)

Prepare every team member to answer both general 8086 COAL concepts and deep-dive questions on their own procedures.

---

## Part A: Project Overview & Architecture

**Q1. What does your project do, and why is it a functional program rather than a mock-up?**  
**A:** Our project is a working 8086 Assembly Hospital Queue Management System running in emu8086. It takes live keyboard input via `INT 21h`, generates tokens (1–99), stores them inside two 10-byte circular arrays (`emerg_queue` and `normal_queue`), strictly prioritizes Emergency patients over Normal patients, maintains FIFO order within each queue, displays live queue contents and counts, and validates all invalid inputs and boundary conditions.

**Q2. Why did you choose `.MODEL SMALL` and `.STACK 100h`?**  
**A:** `.MODEL SMALL` gives us one code segment (up to 64 KB) and one data/stack segment (up to 64 KB), which is the standard CS-226L format for `.EXE` programs in emu8086. `.STACK 100h` reserves 256 bytes (`256 = 100h`) for `CALL`/`RET` return addresses and `PUSH`/`POP` register saves inside our procedures.

**Q3. Why must we write `MOV AX, @DATA` followed by `MOV DS, AX` at the start of `MAIN`?**  
**A:** In the 8086 architecture, you cannot load an immediate segment value directly into a segment register (`MOV DS, @DATA` is illegal hardware-wise). Therefore, we first move the data segment address into general-purpose register `AX` and then copy `AX` into `DS`.

**Q4. Did you use any external libraries like `emu8086.inc`?**  
**A:** No. Following our approved proposal, we wrote 100% pure 8086 Assembly with zero external libraries—even multi-digit decimal printing (`PRINT_NUM`) is written from scratch using `DIV 10` and `INT 21h`.

---

## Part B: Circular Queues & Data Structures

**Q5. Why did you use circular queues instead of regular linear arrays?**  
**A:** In a linear array queue, removing the front patient either wastes index `0` permanently (so the queue becomes unusable after 10 total registrations) or requires shifting every remaining element left in `O(n)` time. A circular array wraps indices modulo 10, giving `O(1)` constant-time enqueue and dequeue with zero shifting and 100% slot reuse.

**Q6. Why did you store `(head, count)` instead of `(head, tail)`?**  
**A:** With `(head, tail)`, both an empty queue and a full queue satisfy `head == tail`, creating ambiguity. Storing `(head, count)` eliminates that ambiguity completely: `count == 0` always means empty, `count == 10` always means full, and the tail insert position is always computed cleanly as `(head + count) mod 10`.

**Q7. How exactly do you compute `(head + count) mod 10` in 8086 Assembly?**  
**A:**
```asm
MOV AL, emerg_head
ADD AL, emerg_count
MOV AH, 0
MOV BL, MAX_SIZE    ; MAX_SIZE = 10
DIV BL              ; AL = quotient, AH = remainder = (head + count) mod 10
```
Since `head <= 9` and `count <= 9` (checked not full), the sum is at most `18`, which safely fits in `AL`. Dividing `AX` by `BL = 10` places the exact modulo-10 index in `AH`.

**Q8. How does `CALL_NEXT` advance `head` circularly without using `DIV`?**  
**A:** It uses `INC emerg_head`, compares with `MAX_SIZE` (`CMP emerg_head, 10`), and if `emerg_head == 10` (not `< 10`), resets `MOV emerg_head, 0`. Since `head` only increases by 1 at a time, a single compare-and-reset is faster and simpler than `DIV`.

**Q9. What addressing mode do you use to read/write queue elements?**  
**A:** Base-indexed addressing: `MOV [BX + SI], AL` (enqueue) and `MOV AL, [BX + SI]` (dequeue/display). `SI` holds the base offset of `emerg_queue` or `normal_queue`, and `BX` holds the zero-extended byte index (`BH = 0`, `BL = 0..9`).

**Q10. How many bytes of RAM do your queue data structures consume?**  
**A:** Just 26 bytes: `emerg_queue` (10 bytes) + `normal_queue` (10 bytes) + `emerg_head` (1) + `emerg_count` (1) + `normal_head` (1) + `normal_count` (1) + `next_token` (1) + `total_served` (1).

---

## Part C: 8086 Instructions, Registers & Interrupts

**Q11. Explain every `INT 21h` function your program uses.**  
**A:**
- `AH = 01h`: Reads one character from keyboard with echo; returns ASCII code in `AL` (`READ_CHAR`).
- `AH = 02h`: Displays the single ASCII character stored in `DL` (`PRINT_NUM` digits and spaces in `SHOW_QUEUES`).
- `AH = 09h`: Displays a `'$'`-terminated string whose offset is in `DX` (`PRINT_STR`).
- `AH = 4Ch`: Terminates the program cleanly and returns control to DOS/emu8086 (`DO_EXIT`).

**Q12. Why must strings end with `'$'` when using `AH = 09h`?**  
**A:** DOS function `09h` prints bytes sequentially starting at `DS:DX` until it encounters ASCII `24h` (`'$'`). Without `'$'`, it would keep printing adjacent memory bytes as garbage characters.

**Q13. What do `0Dh` and `0Ah` mean in your string definitions?**  
**A:** `0Dh` is ASCII Carriage Return (CR — moves cursor to column 0) and `0Ah` is ASCII Line Feed (LF — moves cursor down one line). Together they form a DOS newline.

**Q14. Trace `PRINT_NUM` step-by-step when `AL = 13` vs when `AL = 5`.**  
**A:**
- For `AL = 13`: `AH = 0`, `BL = 10`, `DIV BL` -> `AL = 1` (tens), `AH = 3` (ones). Save `AH` into `BH`. Since `AL != 0`, convert `1 + '0' = 31h ('1')` and print via `AH = 02h`. Then convert `BH = 3 + '0' = 33h ('3')` and print. Output: `13`.
- For `AL = 5`: `DIV BL` -> `AL = 0`, `AH = 5`. Save `AH` in `BH`. `CMP AL, 0` jumps to `PRINT_ONES_DIGIT`, skipping the leading zero, and prints `'5'`.

**Q15. Why do we save `AH` into `BH` inside `PRINT_NUM` before calling `INT 21h`?**  
**A:** Because we must load `MOV AH, 02h` to print the tens digit—if we hadn't moved the ones digit out of `AH` into `BH` first, `MOV AH, 02h` would overwrite and destroy the ones digit!

**Q16. Why do you use `JB` and `JAE` instead of `JL` and `JGE` when checking `count` or `MAX_SIZE`?**  
**A:** `JB` (Jump if Below) and `JAE` (Jump if Above or Equal) are **unsigned** comparisons checking the Carry Flag (`CF`), whereas `JL`/`JGE` are signed comparisons. Queue indices, counts, and tokens (0–99) are unsigned quantities, so `JB`/`JAE` is strictly correct.

**Q17. How does the `LOOP` instruction work in `SHOW_QUEUES`?**  
**A:** `LOOP label` automatically decrements `CX` by 1 and jumps to `label` if `CX != 0`. Before entering the loop, we check `CMP count, 0` (so we never enter `LOOP` with `CX = 0`, which would otherwise wrap `CX` to `FFFFh` and loop 65,536 times!), then load `CL = count` and `CH = 0`.

**Q18. Why do procedures `PUSH` registers at the start and `POP` them in reverse order at the end?**  
**A:** The 8086 stack is Last-In-First-Out (LIFO). Saving modified registers ensures modularity: for example, `SHOW_QUEUES` calls `PRINT_NUM` inside a loop using `CX` and `BX`; because `PRINT_NUM` pushes and pops `AX, BX, DX`, `SHOW_QUEUES`'s index `BX` and loop counter `CX` stay completely untouched.

**Q19. What happens at the hardware level when `CALL ADD_PATIENT` and `RET` execute?**  
**A:** `CALL` decrements `SP` by 2, pushes the 16-bit return `IP` onto the stack at `SS:SP`, and loads `ADD_PATIENT`'s offset into `IP`. `RET` pops that 16-bit address from `SS:SP` back into `IP` and increments `SP` by 2, resuming the instruction immediately after `CALL`.

---

## Part D: Edge Cases & Member-Specific Questions

**Q20. What happens if the Normal queue is full (10 patients) and the operator tries to register an 11th Normal patient (Test Case T6)?**  
**A:** `ADD_PATIENT` checks `CMP normal_count, MAX_SIZE` (`JAE NORM_IS_FULL`) *before* inserting or advancing `next_token`. It prints `Normal queue full! Cannot register patient.` and returns—preserving all 10 existing tokens and ensuring `next_token` is not wasted.

**Q21. What happens if the user presses lowercase `e` or `n` instead of uppercase `E` or `N`?**  
**A:** `ADD_PATIENT` checks both `'E'`/`'e'` and `'N'`/`'n'`, so both uppercase and lowercase inputs work seamlessly regardless of Caps Lock.

**Q22. What happens when `next_token` reaches 99 and another patient registers?**  
**A:** After issuing token 99, `INC next_token` makes it 100; `CMP next_token, 100 / JB ADD_DONE` detects it reached 100 and resets `MOV next_token, 1`, keeping all tokens strictly in the 1–99 two-digit range.

**Q23. (For Mubeen Amjad — `ADD_PATIENT` & `READ_CHAR`) How does T8 (Invalid Priority `'X'`) recover without going back to the Main Menu?**  
**A:** When `BL` matches none of `'E'`, `'e'`, `'N'`, `'n'`, `ADD_PATIENT` prints `inv_prio_m` and executes `JMP ASK_PRIORITY`, immediately re-displaying the priority prompt inside `ADD_PATIENT` until a valid priority is entered.

**Q24. (For Muhammad Arham Ghani — `CALL_NEXT`) How do you guarantee Emergency patients always get called before Normal patients (T3)?**  
**A:** The very first check in `CALL_NEXT` is `CMP emerg_count, 0 / JE CHECK_NORMAL_QUEUE`. As long as at least one Emergency patient is waiting (`emerg_count > 0`), `CALL_NEXT` serves from `emerg_queue` and jumps directly to `CALL_DONE`, never touching `normal_queue`.

**Q25. (For Sharjeel Ahmed & Aymal Khan Niazi — `MAIN`, `PRINT_NUM`, `SHOW_QUEUES`) How did you verify circular wraparound in emu8086?**  
**A:** We filled `normal_queue` with tokens `#1`–`#10` (`head=0, count=10`), called `CALL_NEXT` three times to serve `#1, #2, #3` (`head=3, count=7`), then registered `#11, #12, #13` which wrapped into array slots `[0], [1], [2]`. Pressing Option `3` (`SHOW_QUEUES`) started at `head = 3`, wrapped `BL` from `10 -> 0`, and printed `4 5 6 7 8 9 10 11 12 13` in exact FIFO order (captured in `12_circular_wraparound_and_exit.png`).
