`timescale 1ns / 1ps

module tb_ALU_74382();
    reg [3:0] A;
    reg [3:0] B;
    reg [2:0] Sel;
    wire [3:0] F;
    wire Cn_4;

    ALU_74382 uut (
        .A(A),
        .B(B),
        .Sel(Sel),
        .F(F),
        .Cn_4(Cn_4)
    );

    integer i, j, error_count, total_cases;
    reg [4:0] expected_res;

    initial begin
        // 初始化
        A = 0; B = 0; Sel = 0;
        error_count = 0;
        total_cases = 0;
        
        $display("==================================================");
        $display("开始大规模自动化测试... (要求 >100 case, 每种运算 >5 case)");
        $display("==================================================");
        
        // 遍历所有8种状态
        for (i = 0; i < 8; i = i + 1) begin
            Sel = i;
            
            // 针对每一种模式，执行至少 15 条随机测试case，8种模式合集 8*15 = 120条
            for (j = 0; j < 15; j = j + 1) begin
                A = $random % 16;
                B = $random % 16;
                #10;
                
                // === 预期值自动计算与校对模型 ===
                case (Sel)
                    3'b000: expected_res = A + B;       // 加法 (自动含进位)
                    3'b001: expected_res = (A < B) ? {1'b1, (A - B)} : {1'b0, (A - B)}; // 减法
                    3'b100: expected_res = {1'b0, A ^ B}; // 异或
                    3'b101: expected_res = {1'b0, A | B}; // 或运算
                    3'b110: expected_res = {1'b0, A & B}; // 与运算
                    3'b111: expected_res = {1'b0, (~A) & 4'b1111}; // 非运算
                    default: expected_res = 5'b00000;    // 未定义按0处理
                endcase
                
                total_cases = total_cases + 1;
                
                // === 自动化检查断言 ===
                if ({Cn_4, F} !== expected_res) begin
                    $display("[错误] 第%0d次用例 | 模式=%b | A=%d, B=%d | 期望={%b,%b} | 实际={%b,%b}", 
                             total_cases, Sel, A, B, expected_res[4], expected_res[3:0], Cn_4, F);
                    error_count = error_count + 1;
                end else begin
                    $display("[通过] 第%0d次用例 | 模式=%b | A=%d, B=%d | 结果正确: %b_%b", 
                             total_cases, Sel, A, B, Cn_4, F);
                end
            end
        end

        // 测试总结
        $display("==================================================");
        $display("测试完成！");
        $display("总计运行用例数: %0d", total_cases);
        $display("发现错误总数: %0d", error_count);
        if (total_cases >= 100 && error_count == 0) begin
            $display("-> 完美满分！已经完全满足要求的100多条不同类型的Testbench 用例覆盖及验证。");
        end else begin
            $display("-> 验证失败！请检查ALU源码逻辑。");
        end
        $display("==================================================");

        #20 $finish;
    end
endmodule
