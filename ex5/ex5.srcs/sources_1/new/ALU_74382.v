`timescale 1ns / 1ps
// ALU_74382: 4-bit Arithmetic Logic Unit (5-bit output for add/sub carry)
// Operations: Add, Subtract, AND, OR, XOR, NOT A
module ALU_74382 (
    input  [3:0] A,
    input  [3:0] B,
    input  [2:0] Sel,
    output reg [4:0] F
);

    always @(*) begin
        case (Sel)
            3'b000: F = {1'b0, A} + {1'b0, B};   // Add (5-bit)
            3'b001: F = {1'b0, A} - {1'b0, B};   // Subtract (5-bit)
            3'b010: F = 5'b00000;                 // Reserved -> zero
            3'b011: F = 5'b00000;                 // Reserved -> zero
            3'b100: F = {1'b0, A ^ B};            // XOR
            3'b101: F = {1'b0, A | B};            // OR
            3'b110: F = {1'b0, A & B};            // AND
            3'b111: F = {1'b0, ~A};               // NOT A
            default: F = 5'b00000;
        endcase
    end

endmodule
