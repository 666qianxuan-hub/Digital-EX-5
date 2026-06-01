`timescale 1ns / 1ps
// Top module for ALU Experiment 5
// Inputs:  DIP switches (J10), PL_KEY1 (Sel increment)
// Outputs: 8-digit 7-segment display (J11)
module top (
    input  clk,           // 50MHz
    input  rst_n,         // reset (active low)
    input  [7:0] sw,      // DIP switches: sw[7:4]=A, sw[3:0]=B
    input  key1,          // PL_KEY1: Sel increment (active low)

    output [7:0] dig,     // digit select (active low)
    output [7:0] seg      // {dp,g,f,e,d,c,b,a}
);

    // Button debounce
    wire btn_sel_inc;
    debounce u_debounce (
        .clk     (clk),
        .rst_n   (rst_n),
        .btn_in  (key1),
        .btn_press(btn_sel_inc)
    );

    // Sel counter (3-bit, 0→7→0)
    reg [2:0] Sel;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            Sel <= 0;
        else if (btn_sel_inc)
            Sel <= Sel + 1;
    end

    // Input assignment
    wire [3:0] A = sw[7:4];
    wire [3:0] B = sw[3:0];

    // ALU instance
    wire [4:0] F;
    ALU_74382 u_alu (
        .A   (A),
        .B   (B),
        .Sel (Sel),
        .F   (F)
    );

    // Binary to decimal conversion (5-bit input: 0-31)
    function [3:0] tens; input [4:0] v; begin
        tens = (v >= 30) ? 3 : (v >= 20) ? 2 : (v >= 10) ? 1 : 0;
    end endfunction
    function [3:0] ones; input [4:0] v; begin
        ones = (v >= 30) ? v - 30 : (v >= 20) ? v - 20 : (v >= 10) ? v - 10 : v;
    end endfunction

    wire [3:0] A_tens = tens(A);
    wire [3:0] A_ones = ones(A);
    wire [3:0] B_tens = tens(B);
    wire [3:0] B_ones = ones(B);
    wire [3:0] F_tens = tens(F);
    wire [3:0] F_ones = ones(F);
    wire [3:0] Sel_tens = 0;  // Sel ≤ 7, tens always 0
    wire [3:0] Sel_ones = {1'b0, Sel};

    // Display layout (left to right):
    // [A_tens][A_ones][B_tens][B_ones][F_tens][F_ones][Sel_tens][Sel_ones]
    seg_display u_seg (
        .clk  (clk),
        .rst_n(rst_n),
        .val0 (A_tens),
        .val1 (A_ones),
        .val2 (B_tens),
        .val3 (B_ones),
        .val4 (F_tens),
        .val5 (F_ones),
        .val6 (Sel_tens),
        .val7 (Sel_ones),
        .dig  (dig),
        .seg  (seg)
    );

endmodule
