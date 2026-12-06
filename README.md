# Assignment 4 – 4-Bit Synthesizable ALU (`always @(*)` + `case`)

![Verilog](https://img.shields.io/badge/HDL-Verilog-blue) ![Simulator](https://img.shields.io/badge/simulated%20with-Icarus%20Verilog%2012-success) ![Course](https://img.shields.io/badge/course-EEM4005-orange) ![Style](https://img.shields.io/badge/modelling-behavioral%20%2F%20synthesizable-8957e5) ![Tests](https://img.shields.io/badge/self--checking%20tests-2064%20passed-brightgreen)

A **4-bit Arithmetic Logic Unit** with eight operations selected by a 3-bit opcode. It is written in synthesizable behavioural style (`always @(*)` with a complete `case`) and has a carry output for the adder.

![ALU surface](images/alu_surface.png)
*Output of the simulated ALU for every `A`,`B` pair (16 × 16) and every opcode.*

## Table of contents
1. [Specification](#specification)
2. [Operations](#operations)
3. [Design notes](#design-notes)
4. [Testbench](#testbench)
5. [Results](#results)
6. [Running it yourself](#running-it-yourself)
7. [Repository layout](#repository-layout)

## Specification

| Port | Dir | Width | Description |
|---|---|:-:|---|
| `A` | in | 4 | operand A |
| `B` | in | 4 | operand B |
| `ALU_Sel` | in | 3 | operation select |
| `ALU_Out` | out (`reg`) | 4 | result |
| `CarryOut` | out (`reg`) | 1 | carry out of the addition (0 for every other operation) |

## Operations

| ALU_Sel | Operation | Expression | Notes |
|:-:|:-:|:-:|---|
| `000` | ADD | `A + B` | 5-bit sum: carry goes to `CarryOut` |
| `001` | SUB | `A - B` | modulo 16 |
| `010` | AND | `A & B` | bit-wise |
| `011` | OR | `A | B` | bit-wise |
| `100` | XOR | `A ^ B` | bit-wise |
| `101` | NOT | `~A` | B ignored |
| `110` | SHL | `A << 1` | logical shift left, MSB lost |
| `111` | SHR | `A >> 1` | logical shift right, 0 enters MSB |

```mermaid
flowchart LR
    A["A[3:0]"] --> ALU
    B["B[3:0]"] --> ALU
    S["ALU_Sel[2:0]"] --> ALU
    ALU{"alu_4bit<br/>always @(*) + case"} --> O["ALU_Out[3:0]"]
    ALU --> C["CarryOut"]
```

## Design notes

* **No latches.** `ALU_Out` and `CarryOut` get default values at the top of the `always @(*)` block, and the `case` also has a `default` branch, so every path assigns both outputs.
* **Carry for free.** `{CarryOut, ALU_Out} = A + B;` is evaluated in a 5-bit context, so bit 4 of the sum becomes the carry.
* **Subtraction** is evaluated modulo 16 (e.g. `3 - 5 = 14`); the unused borrow is not exported.
* Shifts are **logical**; a bit shifted out is discarded.

<details>
<summary><b>design.v</b> (click to expand)</summary>

```verilog
`timescale 1ns/1ps

// EEM4005 - Odev 4
// 4 bitlik sentezlenebilir ALU - always @(*) ve case yapisi
//
// ALU_Sel  Islem
//  000     Toplama          A + B   (elde CarryOut'a)
//  001     Cikarma          A - B
//  010     AND              A & B
//  011     OR               A | B
//  100     XOR              A ^ B
//  101     NOT              ~A
//  110     Sola kaydirma    A << 1
//  111     Saga kaydirma    A >> 1

module alu_4bit (
    input      [3:0] A,
    input      [3:0] B,
    input      [2:0] ALU_Sel,
    output reg [3:0] ALU_Out,
    output reg       CarryOut
);

    always @(*) begin
        // Varsayilan degerler: tum kollarda atama yapilir, boylece latch olusmaz
        ALU_Out  = 4'b0000;
        CarryOut = 1'b0;

        case (ALU_Sel)
            3'b000:  {CarryOut, ALU_Out} = A + B;   // 5 bitlik sonuc: elde + 4 bit toplam
            3'b001:  ALU_Out = A - B;
            3'b010:  ALU_Out = A & B;
            3'b011:  ALU_Out = A | B;
            3'b100:  ALU_Out = A ^ B;
            3'b101:  ALU_Out = ~A;
            3'b110:  ALU_Out = A << 1;
            3'b111:  ALU_Out = A >> 1;
            default: begin
                ALU_Out  = 4'b0000;
                CarryOut = 1'b0;
            end
        endcase
    end

endmodule
```
</details>

## Testbench

`testbench.v` is **self-checking**: every result (and the carry) is compared with an independently computed expected value. The stimulus is 16 directed corner cases plus a full **exhaustive sweep** of 8 opcodes × 16 × 16 operand pairs = 2048 vectors, i.e. **2064 checks** in total. `$dumpoff` is used after the directed section so that the VCD file stays small.

<details>
<summary><b>testbench.v</b> (click to expand)</summary>

```verilog
`timescale 1ns/1ps

module testbench;

    reg  [3:0] A, B;
    reg  [2:0] sel;
    wire [3:0] out;
    wire       cout;

    integer s, x, y;
    integer errors;
    integer t0;
    reg [4:0] beklenen;   // {elde, sonuc}

    // Test edilecek modul
    alu_4bit uut (.A(A), .B(B), .ALU_Sel(sel), .ALU_Out(out), .CarryOut(cout));

    // Bagimsiz referans: islem sonucu ve elde biti
    function [4:0] alu_ref(input [2:0] s_, input [3:0] a_, input [3:0] b_);
        begin
            case (s_)
                3'd0: alu_ref = {1'b0, 4'd0} + a_ + b_;       // 5 bit: elde dahil
                3'd1: alu_ref = {1'b0, a_ - b_};
                3'd2: alu_ref = {1'b0, a_ & b_};
                3'd3: alu_ref = {1'b0, a_ | b_};
                3'd4: alu_ref = {1'b0, a_ ^ b_};
                3'd5: alu_ref = {1'b0, ~a_};
                3'd6: alu_ref = {1'b0, a_ << 1};
                3'd7: alu_ref = {1'b0, a_ >> 1};
            endcase
        end
    endfunction

    task apply(input [2:0] s_, input [3:0] a_, input [3:0] b_, input verbose);
        begin
            t0 = $time;
            sel = s_; A = a_; B = b_;
            #5;
            beklenen = alu_ref(s_, a_, b_);
            if ({cout, out} !== beklenen) begin
                errors = errors + 1;
                $display("HATA: Sel=%b A=%0d B=%0d Out=%0d Cout=%b beklenen=%0d", s_, a_, b_, out, cout, beklenen);
            end
            if (verbose)
                $display("t=%0d ns | Sel=%b A=%2d B=%2d | Out=%2d Cout=%b", t0, s_, a_, b_, out, cout);
            #5;
        end
    endtask

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, testbench);
        errors = 0;

        // 1. asama: her islem icin ornek senaryolar (dalga formu icin)
        apply(0, 3,  4,  1);
        apply(0, 9,  6,  1);
        apply(0, 15, 1,  1);
        apply(0, 15, 15, 1);
        apply(1, 9,  4,  1);
        apply(1, 3,  5,  1);
        apply(2, 12, 10, 1);
        apply(3, 12, 10, 1);
        apply(4, 12, 10, 1);
        apply(5, 5,  0,  1);
        apply(5, 4,  0,  1);
        apply(6, 6,  0,  1);
        apply(6, 9,  0,  1);
        apply(7, 11, 0,  1);
        apply(7, 1,  0,  1);
        apply(0, 7,  7,  1);

        // 2. asama: 8 islem x 16 x 16 tum kombinasyonlar (log yazdirilmaz)
        $dumpoff;
        for (s = 0; s < 8; s = s + 1)
            for (x = 0; x < 16; x = x + 1)
                for (y = 0; y < 16; y = y + 1)
                    apply(s[2:0], x[3:0], y[3:0], 0);

        $display("--------------------------------------------------");
        $display("Toplam 2064 test uygulandi, hata sayisi = %0d", errors);
        if (errors == 0) $display("SONUC: BASARILI");
        else             $display("SONUC: BASARISIZ");
        $finish;
    end

endmodule
```
</details>

## Results

```text
Toplam 2064 test uygulandi, hata sayisi = 0
SONUC: BASARILI            (= "2064 tests applied, 0 errors – PASSED")
```

### Worked example: `A = 1011 (11)`, `B = 0110 (6)`

| ALU_Sel | Op | A | B | ALU_Out | CarryOut |
|:-:|:-:|:-:|:-:|:-:|:-:|
| `000` | ADD | `1011` | `0110` | `0001` (1) | 1 |
| `001` | SUB | `1011` | `0110` | `0101` (5) | 0 |
| `010` | AND | `1011` | `0110` | `0010` (2) | 0 |
| `011` | OR | `1011` | `0110` | `1111` (15) | 0 |
| `100` | XOR | `1011` | `0110` | `1101` (13) | 0 |
| `101` | NOT | `1011` | `0110` | `0100` (4) | 0 |
| `110` | SHL | `1011` | `0110` | `0110` (6) | 0 |
| `111` | SHR | `1011` | `0110` | `0101` (5) | 0 |

![Worked example](images/worked_example.png)

![Waveform](images/waveform.png)

### Carry behaviour

Of the 256 additions, **120** overflow past 15 (the orange area, `A + B ≥ 16`) – exactly the lower-right triangle, as expected for 4-bit unsigned numbers.

![Carry map](images/carry_map.png)

## Running it yourself

```bash
iverilog -g2012 -o sim design.v testbench.v
vvp sim
```

## Repository layout

```text
.
├── design.v        # alu_4bit
├── testbench.v     # directed + exhaustive self-checking testbench
├── images/         # ALU surfaces, carry map, waveform, worked example
└── README.md
```

## Author

**Beril TATLI** – Student ID 240603062 – EEM4005 Verilog HDL course.
