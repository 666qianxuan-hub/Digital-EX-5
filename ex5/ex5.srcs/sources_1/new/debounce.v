`timescale 1ns / 1ps
// Debounce module for button input
// Debounce time configurable via CNT_MAX parameter
// With 50MHz: CNT_MAX=500000 → 10ms debounce
module debounce #(
    parameter integer CNT_MAX = 500000
) (
    input  clk,
    input  rst_n,
    input  btn_in,     // active low
    output btn_press   // single pulse on press (1→0 edge)
);

    reg [2:0] sync;
    reg [19:0] cnt;
    reg btn_debounced;
    reg btn_prev;

    // Synchronize async input
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            sync <= 3'b111;
        else
            sync <= {sync[1:0], btn_in};
    end

    // Debounce counter (single if-else chain)
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cnt <= 0;
            btn_debounced <= 1'b1;
        end else begin
            if (cnt >= CNT_MAX) begin
                btn_debounced <= sync[2];
                cnt <= 0;
            end else if (sync[2] != btn_debounced) begin
                cnt <= cnt + 1;
            end else begin
                cnt <= 0;
            end
        end
    end

    // Edge detection (previous value vs new debounced value)
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            btn_prev <= 1'b1;
        else
            btn_prev <= btn_debounced;
    end

    // Press = 1→0 transition (active-low button goes low)
    assign btn_press = btn_prev & ~btn_debounced;

endmodule
