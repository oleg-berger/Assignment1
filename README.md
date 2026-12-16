# Assignment 1 — Numeric Data Inspector

## A. Project overview

I used [numeric_inspector.asm](src/numeric_inspector.asm) to see what happens when I copy numbers of different sizes into 64-bit registers. The program saves the copies, does arithmetic with 125 and 8, then adds 8 to −37. It leaves the answers in memory, so the console stays empty.

## B. Environment and program structure

The target is SASM with NASM, Intel syntax and x86-64 mode. For the checks below I used NASM 2.16.03 on an ARM Mac and Blink to execute x86-64 code. The source also assembled as ELF64 and Win64 objects. **SASM verification and screenshots are still pending.**

- `.data` holds the starting values.
- `.bss` reserves space for six copies and six results. Each `resq 1` reserves eight bytes.
- `.text` contains the instructions. `global main` makes the label visible to the linker. The runtime calls `main:`, and `xor eax, eax` followed by `ret` returns zero.

The CPU fetches, decodes and executes instructions. RIP points to the next instruction. General-purpose registers like RAX and RCX hold values inside the CPU. A memory location has an address and can keep a value after I reuse a register. For example, in `mov [product], rax`, RAX is the register operand and the brackets mean the destination is in memory.

## C. Data representation

Binary uses base 2 (0 and 1), decimal uses base 10 (0–9), and hexadecimal uses base 16 (0–9 and A–F). Each hex digit represents four bits. For example, 42 = 32 + 8 + 2, so it is `0010 1010` in binary and `0x2A` in hex. The number 8 is `0000 1000` or `0x08`.

| Variable | Directive | Type | Bytes | Bits | Initial value |
|---|---|---|---:|---:|---|
| byte_value | db | byte | 1 | 8 | 0x2A |
| word_value | dw | word | 2 | 16 | 0x1234 |
| dword_value | dd | doubleword | 4 | 32 | 0x12345678 |
| qword_value | dq | quadword | 8 | 64 | 0x1122334455667788 |
| first_number | dq | quadword | 8 | 64 | 125 |
| second_number | dq | quadword | 8 | 64 | 8 |
| signed_number | dq | quadword | 8 | 64 | −37 |

The directives define how many bytes NASM writes for each value. A variable occupies memory and can change. `MULTIPLIER equ 3` gives a name to a fixed number at assembly time and takes no memory. The multiplication in this task uses 125 and 8, so the constant is only declared.

An unsigned byte ranges from 0 to 255. A signed byte in two's complement ranges from −128 to 127. To get −37 in eight bits, start with 37 (`00100101`), flip the bits (`11011010`) and add one (`11011011`). In 64 bits this becomes `0xFFFFFFFFFFFFFFDB`. The same bits can mean a large positive number if read as unsigned.

x86-64 keeps the little-endian order of earlier x86 processors for compatibility. The least significant byte has the lowest address. For `qword_value` the bytes from offset 0 to 7 are:

```text
Offset   +0 +1 +2 +3 +4 +5 +6 +7
Byte     88 77 66 55 44 33 22 11
```

This means a one-byte read at the same address gives the low byte, 0x88.

## D. Implementation and results

`movzx` copies a smaller value and fills the remaining high bits with zeros. I used it for the byte and word. Plain `mov` copies the specified width. Writing to EAX also clears the high 32 bits of RAX in 64-bit mode, so `mov eax, [dword_value]` is enough. The quadword fits directly in RAX.

I kept 8 in RCX and reloaded 125 into RAX before each new calculation after addition. ADD, SUB and IMUL put the result in RAX. DIV takes its dividend from RDX:RAX, so I cleared EDX first. After division RAX held 15 and RDX held 5. A quick check is that 15 × 8 + 5 = 125.

| Memory location | Source or operation | Expected | Actual (Blink) |
|---|---|---:|---:|
| saved_byte | MOVZX | 0x2A | 0x2A |
| saved_word | MOVZX | 0x1234 | 0x1234 |
| saved_dword | MOV to EAX | 0x12345678 | 0x12345678 |
| saved_qword | MOV to RAX | 0x1122334455667788 | 0x1122334455667788 |
| saved_first | MOV to RAX | 125 | 125 |
| saved_second | MOV to RCX | 8 | 8 |
| sum_result | ADD 125 + 8 | 133 | 133 |
| diff_result | SUB 125 − 8 | 117 | 117 |
| product | IMUL 125 × 8 | 1000 | 1000 |
| quotient | DIV 125 / 8 | 15 | 15 |
| remainder | DIV remainder | 5 | 5 |
| signed_result | ADD −37 + 8 | −29 | −29 |

[Register and memory trace from Blink](docs/screenshots/blink-trace.txt)

A test wrapper called main and read the 12 saved values after it returned. A second run recorded registers just before each store. Both runs gave the same memory values. The last eight bytes were `E3 FF FF FF FF FF FF FF`, which give `0xFFFFFFFFFFFFFFE3` or −29 as a signed quadword.

## E. How to run in SASM

1. Install SASM and select NASM and x64 in the build settings.
2. Open [src/numeric_inspector.asm](src/numeric_inspector.asm). The RTF file in the root is the original draft.
3. Build and run the file. Check the build log for errors.
4. Set breakpoints on `mov [quotient], rax` and on `xor eax, eax` under `inspect_results:`. Start debugging and open the register and memory views.
5. At the first stop check RAX = 15, RCX = 8 and RDX = 5. At the second stop inspect 12 consecutive eight-byte values starting at `saved_byte`. Display the last one as signed decimal. Stepping past the XOR clears RAX, but the saved results remain in memory.

## F. Reflection

The easiest mistake for me to spot was in the original draft. I had an extra letter after the long hex number. I also had to pay attention to how many bytes I was reading. Loading eight bytes from byte_value would pick up parts of the next variables too. Using MOVZX let me read just the one byte and still use RAX.

Division helped me understand why I need to save results. In a high-level language I can write separate expressions for the quotient and remainder. Here one instruction gives me both, but the very next load into RAX replaces the quotient. Saving it first means I can still check it at the end.
