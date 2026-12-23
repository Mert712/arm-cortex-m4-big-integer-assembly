# ARM Cortex-M4 Big Integer Addition (Thumb-2 Assembly)

An arbitrary-precision unsigned decimal integer addition routine written in **ARM Cortex-M4 Thumb-2 Assembly** (`AssemblyCode.s`) and invoked from C (`main.c`) on the **STM32F407VG** microcontroller. It eliminates the standard 32-bit unsigned integer overflow limit (`0xFFFFFFFF` / `4,294,967,295`).

![Architecture](https://img.shields.io/badge/Arch-ARM%20Cortex--M4-blue)
![ISA](https://img.shields.io/badge/ISA-Thumb--2%20Assembly-green)
![MCU](https://img.shields.io/badge/MCU-STM32F407VG-orange)

---

## Problem Statement

Converting numeric ASCII strings into 32-bit registers overflows whenever a value or sum exceeds `2^32 - 1` (`4,294,967,295`). This project performs digit-by-digit addition directly on null-terminated ASCII decimal strings (`fnumber` and `snumber`), writing the exact decimal result into `rnumber` up to the caller-allocated buffer size (512 bytes in `main.c`).

---

## C-to-Assembly Interface

```c
extern void AssemblyCode(const char *fnumber, const char *snumber, char *rnumber);
```

Following the **AAPCS** (ARM Architecture Procedure Call Standard):

| Register | Purpose |
|---|---|
| `r0` → `r4` | Pointer to `fnumber` (null-terminated ASCII decimal string) |
| `r1` → `r5` | Pointer to `snumber` (null-terminated ASCII decimal string) |
| `r2` → `r6` | Pointer to output buffer `rnumber` |
| `r7`, `r8` | Current string lengths / remaining digit indices of `fnumber` and `snumber` |
| `r9` | Output write index counting down from `max(len1, len2)` to `1` |
| `r10` | Carry flag (`0` or `1`) |
| `r11` | `max(len(fnumber), len(snumber))` |
| `r3`, `r12` | Scratch registers used by `StrLen` and shifting loop |

---

## Algorithm Overview

1. **Compute string lengths:** Calls the internal `StrLen` helper for both `fnumber` and `snumber`.
2. **Reserve output space:** Sets `r11 = max(len1, len2)`, reserves `rnumber[0]` for a potential final carry, and places the null terminator `'\0'` at `rnumber[r11 + 1]`.
3. **Reverse digit-by-digit addition (`AddLoop`):**
   - Reads digits from right to left (least significant digit first).
   - Converts ASCII `'0'–'9'` to numeric `0–9` by subtracting `0x30`.
   - Adds both digits plus incoming carry (`r10`).
   - If the sum is `>= 10`, subtracts `10` and sets carry `r10 = 1`; otherwise sets `r10 = 0`.
   - Converts back to ASCII (`+ 0x30`) and stores at `rnumber[r9]`.
4. **Finalize leading carry (`AddDone` / `ShiftLoop`):**
   - Writes the final carry (`'0'` or `'1'`) to `rnumber[0]`.
   - If carry is `'0'`, shifts the string left by 1 byte in place so no leading zero remains.
5. **Preserve callee-saved registers:** Restores `{r4–r11, pc}` on return.

---

## Example Test Cases

| `fnumber` | `snumber` | `rnumber` | Notes |
|---|---|---|---|
| `"89999"` | `"362"` | `"90361"` | Default values in `main.c`, different lengths |
| `"4294967295"` | `"1"` | `"4294967296"` | Exceeds 32-bit `UINT32_MAX` without overflow |
| `"99999999999999999999"` | `"1"` | `"100000000000000000000"` | Full carry propagation across 20 digits |

---

## Repository Structure

```text
arm-cortex-m4-big-integer-assembly/
├── Core/
│   └── Src/
│       ├── AssemblyCode.s    # Thumb-2 arbitrary-precision addition & StrLen
│       └── main.c            # Minimal test harness calling AssemblyCode
├── STM32F407VGTX_FLASH.ld    # Linker script for STM32F407VG
├── .gitignore
└── README.md
```

---

## How to Run

1. Open **STM32CubeIDE** and create/import an STM32F407VG project containing `Core/Src/AssemblyCode.s`, `Core/Src/main.c`, and the linker script.
2. Build in **Debug** configuration and start a debug session on an STM32F407VG Discovery board (or compatible simulator).
3. Run to the infinite loop `for (;;);` and pause.
4. Inspect `rnumber` in the **Expressions** or **Memory** view (ASCII mode) to verify the computed decimal result.

---

## Contributors

- **Esat Mert Sayıcı** — [@Mert712](https://github.com/Mert712)
- **İbrahim Anapalı**
