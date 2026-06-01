`timescale 1ns / 1ps
// 8-digit 7-segment display driver
// Common cathode: seg high = ON, dig low = active
module seg_display (
    input  clk,
    input  rst_n,
    input  [3:0] val0, val1, val2, val3,  // values for digits 1-4 (left to right)
    input  [3:0] val4, val5, val6, val7,  // values for digits 5-8
    output reg [7:0] dig,                 // digit select (active low)
    output reg [7:0] seg                  // {dp, g, f, e, d, c, b, a}
);

    // Scan counter: ~1kHz per digit, 50MHz / 50000 ≈ 1kHz → use 16-bit counter
    reg [15:0] scan_cnt;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            scan_cnt <= 0;
        else
            scan_cnt <= scan_cnt + 1;
    end

    // Digit select (3 bits for 8 digits)
    wire [2:0] dig_sel = scan_cnt[15:13];

    // Current value for selected digit
    reg [3:0] cur_val;

    always @(*) begin
        case (dig_sel)
            3'd0: cur_val = val0;
            3'd1: cur_val = val1;
            3'd2: cur_val = val2;
            3'd3: cur_val = val3;
            3'd4: cur_val = val4;
            3'd5: cur_val = val5;
            3'd6: cur_val = val6;
            3'd7: cur_val = val7;
        endcase
    end

    // 7-segment encoding (common cathode: high = ON)
    always @(*) begin
        case (cur_val)
            4'd0: seg = 8'b0011_1111;  // 0
            4'd1: seg = 8'b0000_0110;  // 1
            4'd2: seg = 8'b0101_1011;  // 2
            4'd3: seg = 8'b0100_1111;  // 3
            4'd4: seg = 8'b0110_0110;  // 4
            4'd5: seg = 8'b0110_1101;  // 5
            4'd6: seg = 8'b0111_1101;  // 6
            4'd7: seg = 8'b0000_0111;  // 7
            4'd8: seg = 8'b0111_1111;  // 8
            4'd9: seg = 8'b0110_1111;  // 9
            default: seg = 8'b0000_0000; // blank
        endcase
    end

    // Digit select (active low)
    always @(*) begin
        case (dig_sel)
            3'd0: dig = 8'b1111_1110;  // dig1 (leftmost)
            3'd1: dig = 8'b1111_1101;  // dig2
            3'd2: dig = 8'b1111_1011;  // dig3
            3'd3: dig = 8'b1111_0111;  // dig4
            3'd4: dig = 8'b1110_1111;  // dig5
            3'd5: dig = 8'b1101_1111;  // dig6
            3'd6: dig = 8'b1011_1111;  // dig7
            3'd7: dig = 8'b0111_1111;  // dig8 (rightmost)
            default: dig = 8'b1111_1111;
        endcase
    end

endmodule
