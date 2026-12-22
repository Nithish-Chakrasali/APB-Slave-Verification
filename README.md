# APB Slave Verification using SystemVerilog

## Overview

This project focuses on the functional verification of an APB (Advanced Peripheral Bus) slave using SystemVerilog.

A layered testbench architecture is developed to verify the APB slave functionality, including read and write transactions, reset behaviour, wait states and error responses.

The verification environment uses constrained-random stimulus generation, transaction monitoring, a reference scoreboard and functional coverage to evaluate the DUT.

## Objectives

- Understand and verify APB slave operation.
- Generate random read and write transactions.
- Verify APB SETUP and ACCESS phases.
- Verify reset functionality.
- Verify slave wait-state behaviour.
- Check error responses.
- Implement a reference model using a scoreboard.
- Measure functional coverage.

## APB Protocol

The APB interface uses the following signals:

| Signal | Description |
|---|---|
| PCLK | APB clock |
| PRESET | Active-low reset |
| PSEL | Selects the APB slave |
| PENABLE | Indicates the ACCESS phase |
| PWRITE | Selects read or write operation |
| PADDR | Address bus |
| PWDATA | Write data |
| PRDATA | Read data |
| PREADY | Indicates transfer completion |
| PSLVERR | Indicates an error response |

An APB transfer consists of two main phases:

1. **SETUP phase:** PSEL is asserted and PENABLE is low.
2. **ACCESS phase:** PSEL and PENABLE are asserted. The transfer completes when PREADY is high.

## Testbench Architecture

The verification environment follows a layered architecture consisting of:

- **Transaction:** Defines the transaction data and random variables.
- **Generator:** Generates randomized transactions and sends them to the driver.
- **Driver:** Drives APB signals through the virtual interface.
- **Monitor:** Observes APB bus activity and collects completed transactions.
- **Scoreboard:** Maintains a reference model and compares expected and actual results.
- **Environment:** Instantiates and connects the verification components.
- **Test:** Controls the verification execution.
- **Interface:** Connects the testbench and DUT.

## Architecture Diagram

```text
                 TEST
                  |
             ENVIRONMENT
                  |
       +----------+----------+
       |          |          |
   GENERATOR    DRIVER     MONITOR
       |          |          |
       |      APB INTERFACE  |
       |          |          |
       |        DUT          |
       |          |          |
       |          +----------+
       |                     |
       |                 SCOREBOARD
       |                     |
       +---------------------+
```

## DUT Features

The APB slave design includes:

- APB read and write operations.
- Internal memory.
- Control and status registers.
- Timer registers.
- Active-low reset.
- Randomized wait-state generation.
- Error response generation.

### Register Map

| Address | Register |
|---|---|
| 0x00 | Control Register |
| 0x04 | Status Register |
| 0x08 | Timer 0 |
| 0x0C | Timer 1 |

Other supported addresses access the internal memory.

## Verification Features

### 1. Constrained Random Verification

Random transactions are generated with randomized address, write control and write data.

### 2. Reset Verification

The testbench checks the DUT reset behaviour and reset recovery.

### 3. Read and Write Verification

The driver generates APB read and write transfers, while the monitor captures completed transactions.

### 4. Wait-State Verification

The DUT supports randomized wait states. The testbench checks transfer completion through PREADY.

### 5. Error Verification

An invalid address is used to verify the slave error response through PSLVERR.

### 6. Scoreboard Verification

The scoreboard maintains a reference model for memory and registers and compares the expected read data against the actual DUT response.

## Functional Coverage

Functional coverage is implemented using SystemVerilog covergroups and coverpoints.

The coverage model includes:

- Address coverage.
- Write-data coverage.
- Read-data coverage.
- PSEL coverage.
- PWRITE coverage.
- Cross coverage between write data and PWRITE.
- Cross coverage between read data and PWRITE.

## Simulation Results

**Simulator:** Synopsys VCS

**Latest simulation results:**

| Coverage Item | Coverage |
|---|---:|
| CP1 – Address | 100% |
| CP2 – Write Data | 100% |
| CP3 – Read Data | 100% |
| CP4 – PSEL | 100% |
| CP5 – PWRITE | 100% |
| CP2 × CP5 | 50% |
| CP3 × CP5 | 100% |
| Overall Coverage | 92.85714% |

**Scoreboard Result:**

- Total mismatched transactions: 0
- Read/write checking: Passed
- Error response verification: Passed

## Tools Used

- SystemVerilog
- Synopsys VCS
- EDA Playground (for online HDL experimentation, if applicable)
- Git and GitHub

## Future Improvements

- Improve cross-coverage closure.
- Add directed corner-case scenarios.
- Expand protocol assertion checking.
- Improve regression automation.
- Add more detailed verification reports.

## Author

**Nithish Chakrasali**

GitHub: [Add your GitHub profile URL here]

---

*This project is developed as a hands-on learning exercise in SystemVerilog-based functional verification and APB protocol verification.*
