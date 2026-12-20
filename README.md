# 4-bit-ALU-in-Verilog
## 1-Bit Full Adder and 4-Bit Ripple-Carry Adder

This repository implements a 1-bit full adder and chains four instances into a 4-bit ripple-carry adder in Verilog, simulated with **Icarus Verilog** and viewed in **EPWave** on EDA Playground.

### EDA Playground Links

- **1-bit full adder:** https://www.edaplayground.com/x/YBVK
- **4-bit ripple-carry adder:** https://www.edaplayground.com/x/daHB

### Repository Structure

```text
adder/
  README.md
  src/
    full_adder_1bit.v
    ripple_carry_adder_4bit.v
  tb/
    tb_full_adder_1bit.v
    tb_ripple_carry_adder_4bit.v
  waveforms/
    full_adder_1bit.png
    ripple_carry_adder_4bit.png
    sim_log.txt
```

### Design

#### 1-Bit Full Adder (`src/full_adder_1bit.v`)

Takes inputs `a`, `b`, and `cin`, and computes `sum` and `cout`:

- `sum = a ^ b ^ cin`
- `cout = (a & b) | (cin & (a ^ b))`

#### 4-Bit Ripple-Carry Adder (`src/ripple_carry_adder_4bit.v`)

Instantiates four `full_adder_1bit` modules (`fa0` through `fa3`) connected in series using internal carry wires `c1`, `c2`, and `c3`:

- `fa0`: `a[0]`, `b[0]`, `cin` -> `sum[0]`, `c1`
- `fa1`: `a[1]`, `b[1]`, `c1` -> `sum[1]`, `c2`
- `fa2`: `a[2]`, `b[2]`, `c2` -> `sum[2]`, `c3`
- `fa3`: `a[3]`, `b[3]`, `c3` -> `sum[3]`, `cout`

### Simulation and Waveforms

Both testbenches loop through every input combination, compare `{cout, sum}` against `a + b + cin`, and dump waveforms to `dump.vcd` for inspection in EPWave.

| Module | Testbench | Input Combinations | Console Log |
| --- | --- | --- | --- |
| `full_adder_1bit` | `tb/tb_full_adder_1bit.v` | 8 (`2^3`) | `waveforms/sim_log.txt` |
| `ripple_carry_adder_4bit` | `tb/tb_ripple_carry_adder_4bit.v` | 512 (`2^9`) | `waveforms/sim_log.txt` |

#### 1-Bit Full Adder Waveform

![1-bit full adder waveform](adder/waveforms/full_adder_1bit.png)

#### 4-Bit Ripple-Carry Adder Waveform

Shows `a`, `b`, `cin`, `sum`, `cout`, and internal carries `dut.c1`, `dut.c2`, and `dut.c3`:

![4-bit ripple-carry adder waveform](adder/waveforms/ripple_carry_adder_4bit.png)

### Carry Propagation

In a ripple-carry adder, bit position `i` depends on the carry-out from bit position `i - 1`. Each stage's carry-out follows:

```text
c_{i+1} = G_i | (P_i & c_i)
```

- **Generate (`G_i = a[i] & b[i]`):** Forces a carry-out of `1` regardless of `c_i` (both input bits are `1`).
- **Propagate (`P_i = a[i] ^ b[i]`):** Passes the incoming carry `c_i` directly to `c_{i+1}` (exactly one input bit is `1`).

#### Worst-Case Carry Path

The longest path happens when every stage is in propagate mode, forcing a change on `cin` to travel across all four bits before `sum[3]` and `cout` settle. Starting from `a = 4'b1111`, `b = 4'b0000`, `cin = 0` (`sum = 4'b1111`, `cout = 0`), flipping `cin` to `1` causes:

1. `fa0` updates `sum[0]` to `0` and drives `c1` from `0` to `1`.
2. `fa1` receives `c1`, updates `sum[1]` to `0`, and drives `c2` from `0` to `1`.
3. `fa2` receives `c2`, updates `sum[2]` to `0`, and drives `c3` from `0` to `1`.
4. `fa3` receives `c3`, updates `sum[3]` to `0`, and drives `cout` from `0` to `1`.

Final result: `cout = 1`, `sum = 4'b0000` (`15 + 0 + 1 = 16`).

#### Delay Notes

- **In zero-delay RTL simulation:** All four stages settle within the same timestamp in EPWave (delta cycles) because no gate delays are modeled in `full_adder_1bit.v`.
- **In real hardware:** If each full adder has carry delay `t_c`, the worst-case carry delay grows linearly as `N * t_c` (`4 * t_c` for 4 bits). Because delay scales as `O(N)`, ripple-carry adders are compact for small widths like 4 bits but become slow for wider datapaths (such as 32-bit or 64-bit ALUs), which use carry-lookahead or parallel prefix adders instead.
