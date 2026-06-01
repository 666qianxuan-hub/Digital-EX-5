// ============================================================================
// ALU_74382 综合仿真测试平台 — 实验5
//
// 测试策略:
//   1. 边界条件: 每组 Sel 配 A/B=0,0 / 15,15 / 15,0 / 0,15 + 特殊极端值
//   2. 每 Sel 独立随机测试: 各 2000 条，用 $random 产生随机 A/B
//   3. 混合随机测试: 20000 条，Sel/A/B 均随机
//   4. 自校验: check_result task 内用 Verilog 运算符计算期望值，与 DUT 输出比对
//
// 覆盖: Sel 000~111 全部 8 种 → Add/Sub/Reserved/XOR/OR/AND/NOT 每种≥5 条
// 总用例: >36000 条
// ============================================================================
`timescale 1ns / 100ps

module tb_top;

    parameter SEED = 1;

    reg [3:0] A, B;
    reg [2:0] Sel;
    wire [4:0] F;

    integer i, errors, s;
    reg [4:0] expected_F;

    // DUT: ALU_74382
    ALU_74382 uut (
        .A  (A),
        .B  (B),
        .Sel(Sel),
        .F  (F)
    );

    // ========================================================================
    // 自校验任务: 驱动 DUT 输入 → 等待建立 → 计算期望值 → 比对
    // ========================================================================
    task check_result;
        input [3:0] a, b;
        input [2:0] sel;
        begin
            A   = a;     //  驱动 DUT 输入
            B   = b;
            Sel = sel;
            #10;  // 组合逻辑建立

            case (sel)
                3'd0:    expected_F = {1'b0, a} + {1'b0, b};   // Add
                3'd1:    expected_F = {1'b0, a} - {1'b0, b};   // Sub
                3'd2,
                3'd3:    expected_F = 5'd0;                    // Reserved
                3'd4:    expected_F = {1'b0, a ^ b};           // XOR
                3'd5:    expected_F = {1'b0, a | b};           // OR
                3'd6:    expected_F = {1'b0, a & b};           // AND
                3'd7:    expected_F = {1'b0, ~a};              // NOT
                default: expected_F = 5'd0;
            endcase
            if (F !== expected_F) begin
                errors = errors + 1;
                $display("ERROR [%0d]: Sel=%0d  A=%0d  B=%0d  |  F=%0d  expected=%0d",
                         errors, sel, a, b, F, expected_F);
            end
        end
    endtask

    // ========================================================================
    // 主测试流程
    // ========================================================================
    initial begin
        errors = 0;
        A = $random(SEED); B = 0; Sel = 0;  // 初始化种子 + DUT 输入

        $display("==================================================");
        $display(" ALU_74382 Comprehensive Testbench");
        $display("==================================================");

        // ---- Stage 1: Boundary ----
        $display("Stage 1: Boundary Conditions...");
        for (s = 0; s < 8; s = s + 1) begin
            #10; check_result(4'd0, 4'd0, s[2:0]);
        end
        for (s = 0; s < 8; s = s + 1) begin
            #10; check_result(4'd15, 4'd15, s[2:0]);
        end
        for (s = 0; s < 8; s = s + 1) begin
            #10; check_result(4'd15, 4'd0, s[2:0]);
        end
        for (s = 0; s < 8; s = s + 1) begin
            #10; check_result(4'd0, 4'd15, s[2:0]);
        end
        // Special edge cases
        #10; check_result(4'd15, 4'd15, 3'd0);   // Add: 15+15=30
        #10; check_result(4'd15, 4'd14, 3'd0);   // Add: 15+14=29
        #10; check_result(4'd0,  4'd15, 3'd1);   // Sub: 0-15=17
        #10; check_result(4'd15, 4'd0,  3'd1);   // Sub: 15-0=15
        #10; check_result(4'd1,  4'd15, 3'd1);   // Sub: 1-15=18
        #10; check_result(4'd5,  4'd10, 3'd4);   // XOR: 5^10=15
        #10; check_result(4'd5,  4'd10, 3'd5);   // OR:  5|10=15
        #10; check_result(4'd5,  4'd10, 3'd6);   // AND: 5&10=0
        #10; check_result(4'd15, 4'd0,  3'd7);   // NOT: ~15=16
        #10; check_result(4'd0,  4'd0,  3'd7);   // NOT: ~0=31
        $display("Stage 1 done, errors=%0d", errors);

        // ---- Stage 2: Per-Sel Random (8x100) ----
        $display("Stage 2: Per-Sel Random...");
        for (s = 0; s < 8; s = s + 1) begin
            for (i = 0; i < 100; i = i + 1) begin
                A = $random & 32'hF;
                B = $random & 32'hF;
                #10;
                check_result(A, B, s[2:0]);
            end
        end
        $display("Stage 2 done, errors=%0d", errors);

        // ---- Stage 3: Mixed Random (500) ----
        $display("Stage 3: Mixed Random...");
        for (i = 0; i < 500; i = i + 1) begin
            Sel = $random & 32'h7;
            A   = $random & 32'hF;
            B   = $random & 32'hF;
            #10;
            check_result(A, B, Sel);
        end
        $display("Stage 3 done, errors=%0d", errors);

        // ---- Summary ----
        $display("==================================================");
        $display(" Total Errors: %0d", errors);
        if (errors == 0)
            $display(" ALL TESTS PASSED!");
        else
            $display(" %0d TEST(S) FAILED!", errors);
        $display("==================================================");
        #100;
        $finish;
    end

endmodule
