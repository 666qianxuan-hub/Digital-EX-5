module ALU_74382 (
    input  [3:0] A,      
    input  [3:0] B,       
    input  [2:0] Sel,      // 选择信号  
    output reg [3:0]  F,   // 运算结果  
    output reg Cn_4        // 进位/借位标志
);
    // 000: A + B
    // 001: A - B
    // 100: A ^ B
    // 101: A | B
    // 110: A & B
    // 111: ~A
    // 其他: 0
    always @(*) begin
        Cn_4 = 1'b0;
        case (Sel)
            3'b000: {Cn_4, F} = A + B;
            3'b001: begin F = A - B; Cn_4 = (A < B); end
            3'b100: F = A ^ B;
            3'b101: F = A | B;
            3'b110: F = A & B;
            3'b111: F = ~A;
            default: F = 4'b0000;
        endcase
    end
endmodule
