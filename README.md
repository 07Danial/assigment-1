# Assignment 1: Numeric Data Inspector

## A. Project Overview

This project demonstrates basic x86-64 data representation, NASM declarations, register-to-memory transfers, and integer arithmetic. The `numeric_inspector.asm` program loads values of several sizes, saves inspection copies in `.bss`, performs five requested calculations, and stores each result in memory. It intentionally prints nothing: the assignment asks for verification in SASM's debugger and memory/register views.

## B. Environment and Program Structure

The target environment is SASM with NASM selected, x86-64 mode, and NASM (Intel) syntax. The source uses three standard sections:

- `.data` contains initialized variables and the `MULTIPLIER` assembly-time constant.
- `.bss` reserves writable, initially uninitialized storage for loaded copies and results.
- `.text` contains executable instructions.

`global main` makes the `main` symbol visible to the SASM build/runtime. Execution begins at `main:`. The final `xor eax, eax` sets the return value to zero; `ret` returns to the runtime.

Registers are small, fast storage locations inside the CPU. Memory holds the program's variables and results. Instructions move values between the two and operate on register or memory operands. This program uses registers as the path for copies and arithmetic, then writes observable results back to memory.

## C. Data Representation

### Declared variables and sizes

| Name | Declaration | Size | Initial value |
|---|---:|---:|---:|
| `byte_value` | `db` | 1 byte | `0x2A` (42) |
| `word_value` | `dw` | 2 bytes | `0x1234` (4660) |
| `dword_value` | `dd` | 4 bytes | `0x12345678` (305419896) |
| `qword_value` | `dq` | 8 bytes | `0x1122334455667788` |
| `first_number` | `dq` | 8 bytes | 125 |
| `second_number` | `dq` | 8 bytes | 8 |
| `signed_number` | `dq` | 8 bytes | -37 |

`db`, `dw`, `dd`, and `dq` reserve/initialize 1, 2, 4, and 8 bytes respectively. A variable occupies storage and can have its contents changed at runtime. `MULTIPLIER equ 3` is an assembly-time constant: NASM substitutes its value where referenced; it does not allocate a writable memory location. It is declared as required, though the required multiplication is specifically `125 * 8`.

### Number systems and conversions

Binary is base 2 and uses digits 0 and 1; decimal is base 10 and uses digits 0 through 9; hexadecimal is base 16 and uses digits 0 through 9 and A through F. Hex is compact for byte-oriented values because each hex digit represents four bits.

`42` decimal is `00101010` in binary (or `101010` without leading zeroes) and `0x2A` in hexadecimal. `0x1234` is `00010010 00110100` in binary, and `0x12345678` is `00010010 00110100 01010110 01111000`.

A byte is 8 bits, a word is 16 bits, a doubleword is 32 bits, and a quadword is 64 bits. Unsigned integers represent values from zero upward. Signed integers reserve the most significant bit to encode sign using two's complement, reducing the positive range for the same bit width. To form a negative two's-complement value, invert the positive bit pattern and add one. For example, -37 in 64 bits is `0xFFFFFFFFFFFFFFDB`; after adding 8, -29 is `0xFFFFFFFFFFFFFFE3`.

### Little-endian bytes

x86-64 stores the least significant byte at the lowest memory address. Thus `qword_value = 0x1122334455667788` appears in increasing memory addresses as:

`88 77 66 55 44 33 22 11`

The bit pattern is unchanged; only the order of its bytes in memory is little-endian. Little-endian ordering lets the processor access the low-order byte/word at the start of an integer's storage, which is useful for byte and word operations and aligns with the architecture's established encoding and compatibility. It is a hardware convention, not a rule that the programmer must reverse when writing the value.

### Registers and extension

A register is CPU storage used directly by instructions; a memory location is an addressable slot in RAM or the program's data area. `MOVZX` copies an 8- or 16-bit source into a larger destination and fills all newly added high bits with zero. `MOVZX` therefore preserves an unsigned value. `MOV` copies bits without that zero-extension behavior; operands must have compatible sizes, except for valid x86-64 forms such as a 32-bit register write, which also clears the upper half of the corresponding 64-bit register. `MOVZX` does not take a 32-bit source to a 64-bit destination; for `dword_value` the program writes `ECX`, which zero-extends into `RCX` by x86-64 architectural rule.

The instruction pointer (RIP) identifies the next instruction to execute and advances or changes with control flow. General-purpose registers hold operands, addresses, and intermediate values used by instructions.

## D. Implementation and Results

`MOVZX` loads `byte_value` and `word_value` into 64-bit registers with zero-extension. `MOV ECX, [dword_value]` loads the doubleword; writing ECX clears the upper 32 bits of RCX. `MOV RDX, [qword_value]` loads all 64 bits. The loaded values are copied into separate reserved qwords using register-to-memory `MOV` instructions. In `mov [byte_loaded], rax`, the register supplies the value and the bracketed operand names a memory location; in `movzx rax, byte [byte_value]`, memory is the source and a register is the destination.

Arithmetic is performed by the CPU instructions in the source. `ADD` sums, `SUB` subtracts, two-operand `IMUL` multiplies the destination by the source, and unsigned `DIV` divides the 128-bit value in `RDX:RAX` by its operand. Before dividing 125 by 8, the program clears RDX, making the dividend `0:125`. The quotient is returned in RAX and remainder in RDX. The signed addition uses the same two's-complement bit arithmetic; `-37 + 8` yields -29.

| Result variable | Operation | Expected | Actual (decimal) | Actual (64-bit hex) |
|---|---|---:|---:|---:|
| `sum_result` | 125 + 8 | 133 | 133 | `0x0000000000000085` |
| `difference_result` | 125 - 8 | 117 | 117 | `0x0000000000000075` |
| `product_result` | 125 * 8 | 1000 | 1000 | `0x00000000000003E8` |
| `quotient_result` | 125 / 8 | 15 | 15 | `0x000000000000000F` |
| `remainder_result` | 125 mod 8 | 5 | 5 | `0x0000000000000005` |
| `signed_result` | -37 + 8 | -29 | -29 | `0xFFFFFFFFFFFFFFE3` |

The program was assembled and executed in SASM. The debugger confirmed each actual arithmetic result shown above. `verification_status` evaluated to `1`, confirming that all six saved copies matched their sources. The signed result is `0xFFFFFFFFFFFFFFE3` (-29). The full-width qword copy was confirmed as decimal `1234605616436508552` (`0x1122334455667788`).

### SASM verification screenshot

The debugger screenshot shows all six arithmetic results and `verification_status = 1`, alongside the live register values. A second view shows the loaded copies in SASM's memory panel and prints the eight bytes of `qword_value` in little-endian order.

![SASM debugger results](docs/screenshots/results.png)

![SASM memory values and little-endian byte order](docs/screenshots/results1.png)
### Source screenshots

These additional screenshots show the declarations, register and memory transfers, copy checks, and arithmetic instructions in SASM.

![Data declarations in SASM](docs/screenshots/source-data.png)

![Register transfers and verification checks in SASM](docs/screenshots/source-transfer-checks.png)

![Arithmetic instructions in SASM](docs/screenshots/source-arithmetic.png)

## E. Instructions to Assemble and Run

1. Open SASM and select NASM as the assembler, x86-64 mode, and NASM/Intel syntax.
2. Open `src/numeric_inspector.asm`.
3. Assemble and execute the program.
4. Set a breakpoint on the final `xor eax, eax` or step through `main` before it returns.
5. Inspect the registers after each relevant instruction. For example, `RAX`/`RDX` contain quotient/remainder immediately after `DIV`; `RCX` contains the zero-extended doubleword.
6. Inspect the memory labels in `.bss`: `byte_loaded`, `word_loaded`, `dword_loaded`, `qword_loaded`, `first_loaded`, `second_loaded`, and each `*_result` variable. Confirm the bytes of `qword_value` are `88 77 66 55 44 33 22 11` from low to high address.
7. The SASM results and memory screenshots are included in `docs/screenshots/results.png` and `docs/screenshots/results1.png`. The second screenshot includes the byte-by-byte `qword_value` display.

The source file is `src/numeric_inspector.asm`. No keyboard input, formatted output, or external arithmetic library is required. The SASM debugger command field evaluates expressions directly: enter `sum_result`, `verification_status`, or `*(unsigned long long*)&qword_loaded` and choose Perform to inspect them.

## F. Reflection

This assignment helped me connect integer representations to the bytes and registers used by an x86-64 program. The declarations reserve storage in memory, while instructions move values into registers, operate on them, and save the results. A key implementation detail was unsigned division: the dividend uses the combined `RDX:RAX` registers, so `RDX` must be cleared before dividing 125 by 8. The debugger made it possible to check both the numeric results and the stored bit patterns.

In a high-level language, an expression such as `125 / 8` hides most of the work. In assembly, I had to choose operand sizes, move values explicitly, use the required arithmetic instruction, and store the quotient and remainder separately. This made register and memory behavior more visible, while also requiring more care with signed values, zero extension, and instruction-specific register conventions.

## Verification checklist

- [x] Assemble and execute in SASM with the specified NASM x86-64 configuration.
- [x] Verify the loaded registers and the six saved copies.
- [x] Verify all arithmetic results, including RDX remainder after division.
- [x] Confirm `signed_result` is `0xFFFFFFFFFFFFFFE3` (signed -29).
- [x] Add SASM screenshots showing the calculation results, loaded copies, and qword byte order; link them in this README.
- [ ] Push the project to a GitHub repository and submit its URL through Moodle.



## G. GitHub Workflow

The project directory follows the required layout. The supplied archive contains the source, report, and screenshots, but does not include Git history and has not been published to GitHub.

```text
assignment1-numeric-inspector/
├── src/numeric_inspector.asm
├── docs/screenshots/
├── README.md
└── .gitignore
```

The assignment gives the following example commit sequence for documenting development in Git history:

```text
init: create assembly project structure
feat(data): declare variables and constants
feat(transfer): implement register and memory operations
feat(arithmetic): implement basic arithmetic operations
test: verify register and memory values
docs: complete README report and add screenshots
release: submit assignment 1
```

Remaining submission steps: create or choose a GitHub repository under your account, commit and push the project, make the repository accessible to the instructor, and submit the repository URL through Moodle. The commit examples above are suggestions; they do not represent commits already present in this archive.

