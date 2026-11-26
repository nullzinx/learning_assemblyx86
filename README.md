# asm-calc

A command-line calculator written in **x86-64 Assembly (Intel syntax)** for Linux. It uses no libc: only raw syscalls (`write` and `exit`) and its own text ↔ number conversion routines.

## Requirements

- Linux x86-64 (on ARM devices such as a Raspberry Pi or a phone, you need `qemu-x86_64`)
- `as` and `ld` (from the `binutils` package)

## Building

```bash
as calc.s -o calc.o
ld calc.o -o calc
```

## Usage

**Binary operations** (two numbers):

```
./calc <number> <operator> <number>
```

**Unary operations** (one number):

```
./calc <operator> <number>
```

### Operators

| Operator | Type   | Description          | Example               | Output |
|----------|--------|----------------------|-----------------------|--------|
| `+`      | binary | addition             | `./calc 5 + 3`        | `8`    |
| `-`      | binary | subtraction          | `./calc 3 - 10`       | `-7`   |
| `*`      | binary | multiplication       | `./calc 6 '*' 7`      | `42`   |
| `&`      | binary | bitwise AND          | `./calc 12 '&' 10`    | `8`    |
| `\|`     | binary | bitwise OR           | `./calc 12 '\|' 3`    | `15`   |
| `^`      | binary | bitwise XOR          | `./calc 5 '^' 3`      | `6`    |
| `-`      | unary  | negation             | `./calc - 5`          | `-5`   |
| `~`      | unary  | bitwise NOT          | `./calc '~' 5`        | `-6`   |

### ⚠️ Quote special operators

The shell interprets `*`, `&`, `|` and `~` before the program ever receives its arguments.
Always wrap them in single quotes: `'*'`, `'&'`, `'|'`, `'~'`.

## Exit codes

| Code | Meaning                                               |
|------|-------------------------------------------------------|
| `0`  | operation performed, result printed to stdout         |
| `1`  | wrong number of arguments or unknown operator         |

On error the program **prints no message**; it simply exits with code `1`.
To check: `./calc 1 '?' 2; echo $?`

## How it works

1. On entry, `[rsp]` holds `argc`:
   - `argc == 4` → binary operation (`argv[1] op argv[3]`, operator in `argv[2]`)
   - `argc == 3` → unary operation (operator in `argv[1]`, number in `argv[2]`)
   - any other value → error
2. Only the **first character** of the operator is compared.
3. `atoi` converts the decimal string into a 64-bit integer.
4. The operation is performed in registers (`add`, `sub`, `imul`, `and`, `or`, `xor`, `neg`, `not`).
5. `print` converts the (signed) result to text in a 32-byte buffer in `.bss`, writing from the end backwards, then outputs it with the `write` syscall.
6. The program terminates with the `exit` syscall.

## Known limitations

- **Negative numbers as input do not work.** `atoi` does not handle the `-` sign, so `./calc -5 + 3` produces a wrong result. To get negative values, use the result of an operation or the unary negation.
- **No digit validation.** Inputs such as `abc` or `12x` do not raise an error; they produce meaningless values.
- **Integers only.** No floating-point support.
- **No division or modulo.**
- **Silent overflow.** Values are signed 64-bit and wrap around when the limit is exceeded.
- The operator is validated by its first character only: `./calc 1 +abc 2` is accepted as an addition.


