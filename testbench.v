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
