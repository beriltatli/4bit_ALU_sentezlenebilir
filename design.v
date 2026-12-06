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
