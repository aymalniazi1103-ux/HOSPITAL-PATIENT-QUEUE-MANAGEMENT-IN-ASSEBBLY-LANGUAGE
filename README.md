# Hospital Queue Management System (32-bit MASM / Irvine32)

**Course:** Computer Organization and Assembly Language (CS-226L)  
**University:** Air University, Islamabad  
**Environment:** Microsoft Visual Studio (MASM 32-bit) + Irvine32 Library  

---

## Project Overview

A console-based Hospital Queue Management System written in 32-bit x86 Assembly (MASM) using the Irvine32 library. It manages three priority-based circular FIFO queues (**Emergency**, **Urgent**, and **Normal**), patient records (`PATIENT` struct), doctor assignments, hospital statistics, and binary file persistence (`hospital_data.dat`).

---

## Project Structure

```text
HOSPITAL-PATIENT-QUEUE-MANAGEMENT-IN-ASSEBBLY-LANGUAGE/
├── HospitalQueue32.sln        # Visual Studio Solution file
├── HospitalQueue32.vcxproj    # Visual Studio MASM project configuration (Win32)
├── hospital_queue_32.asm      # Complete 32-bit MASM source code
├── hospital_data.dat          # Saved patient/queue/doctor binary data (HQ32 format)
└── README.md                  # Build and usage instructions
```

---

## Features (Menu Options 1–10)

| Option | Feature | Procedure |
|---|---|---|
| 1 | Register New Patient | `AddPatient` |
| 2 | Call Next Patient (Emergency → Urgent → Normal) | `CallNext` |
| 3 | View Waiting Queues | `ShowQueues` |
| 4 | Search Patient (by ID or Token) | `SearchPatient` |
| 5 | Cancel Patient Registration | `CancelPatient` |
| 6 | Assign Doctor (First Available) | `AssignDoctor` |
| 7 | View Doctor's Patients | `ViewDoctorPatients` |
| 8 | Hospital Statistics Dashboard | `ShowDashboard` |
| 9 | Save Records (`hospital_data.dat`) | `SaveRecords` |
| 10 | Exit System | `main` (`OPT_10`) |

---

## Prerequisites

1. **Microsoft Visual Studio** with **Desktop development with C++** and **MASM** build customizations (`masm.props` / `masm.targets`).
2. **Irvine32 Library** installed at `C:\Irvine\` containing:
   - `Irvine32.inc`
   - `Irvine32.lib`
   - `SmallWin.inc` / `VirtualKeys.inc` (standard Irvine32 headers)

*(If your Irvine32 folder is in another location, update `IncludePaths` and `AdditionalLibraryDirectories` in `HospitalQueue32.vcxproj`.)*

---

## How to Build and Run in Visual Studio

1. Open `HospitalQueue32.sln` in **Visual Studio**.
2. Set the solution configuration to **Debug** (or **Release**) and platform to **x86 (Win32)**.
3. Build the solution: **Build → Build Solution** (`Ctrl+Shift+B`).
4. Run without debugging: **Debug → Start Without Debugging** (`Ctrl+F5`).

On startup, the program automatically checks for `hospital_data.dat` in the working directory and loads saved records if the `HQ32` file signature is valid.
