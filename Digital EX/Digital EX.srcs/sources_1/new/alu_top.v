module alu_top (
    input        clk,      // 系统时钟 50MHz
    input        rst_n,    // 复位，接KEY1 (N15)
    input  [3:0] sw_A,     // 拨码开关 SW7~SW4 -> A
    input  [3:0] sw_B,     // 拨码开关 SW3~SW0 -> B
    // pl_key 用来提供 Sel，开发板上的 KEY2(N16), KEY3(T17), KEY4(R17)
    input  [2:0] pl_key,  
    output [7:0] seg_sel,  // 数码管位选 (dig8~dig1低电平有效)
    output [7:0] seg_data, // 数码管段选 (dp,g,f,e,d,c,b,a 高电平有效)
    output [2:0] led_mode  // 矩阵键盘扩展板上的LED灯(J11)，用于显示当前的运算模式 Sel
);

    // ==========================================
    // ALU 输入处理
    // ==========================================
    wire [3:0] A = sw_A;
    wire [3:0] B = sw_B;
    // 按键不按时为高电平，按下为低电平（取反转为高电平有效，作为 Sel 选择信号）
    wire [2:0] Sel = ~pl_key;

    wire [3:0] F; // ALU 运算结果
    wire Cn_4;    // 进位标志

    ALU_74382 u_alu (
        .A(A),
        .B(B),
        .Sel(Sel),
        .F(F),
        .Cn_4(Cn_4)
    );

    // ==========================================
    // 数码管动态扫描显示逻辑
    // 数码管布局：[A] [B] [ ] [ ]  [ ] [ ] [Sel] [F]
    // dig8~dig1 分别对应显示的内容
    // ==========================================
    
    // 1. 分频产生扫描时钟（约 760Hz）
    reg [15:0] scan_cnt;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) 
            scan_cnt <= 16'd0;
        else 
            scan_cnt <= scan_cnt + 1'b1;
    end
    
    // 2. 位选计数器
    reg [2:0] sel_cnt;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) 
            sel_cnt <= 3'd0;
        else if (scan_cnt == 16'hFFFF) 
            sel_cnt <= sel_cnt + 1'b1;
    end
    
    // 3. 数据分配（十进制显示版）
    reg [7:0] seg_sel_r;
    reg [4:0] disp_data; // 0~9为数字，16为空白
    
    // 提取真正的5位运算结果（仅加法时补充进位位）
    wire [4:0] Result5 = (Sel == 3'b000) ? {Cn_4, F} : {1'b0, F};

    wire [4:0] A_tens  = (A >= 10) ? 5'd1 : 5'd16; // 高位为0时熄灭
    wire [4:0] A_units = (A >= 10) ? (A - 4'd10) : {1'b0, A};
    wire [4:0] B_tens  = (B >= 10) ? 5'd1 : 5'd16;
    wire [4:0] B_units = (B >= 10) ? (B - 4'd10) : {1'b0, B};
    
    // Result5 取值范围 0~30
    wire [4:0] F_tens  = (Result5 >= 30) ? 5'd3 : (Result5 >= 20) ? 5'd2 : (Result5 >= 10) ? 5'd1 : 5'd16;
    wire [4:0] F_units = (Result5 >= 30) ? (Result5 - 5'd30) : (Result5 >= 20) ? (Result5 - 5'd20) : (Result5 >= 10) ? (Result5 - 5'd10) : Result5;

    always @(*) begin
        case (sel_cnt)
            3'd0: begin seg_sel_r = 8'b1111_1110; disp_data = F_tens;      end // dig1: F 十位
            3'd1: begin seg_sel_r = 8'b1111_1101; disp_data = F_units;     end // dig2: F 个位
            3'd2: begin seg_sel_r = 8'b1111_1011; disp_data = 5'd16;       end // dig3: 空白
            3'd3: begin seg_sel_r = 8'b1111_0111; disp_data = 5'd16;       end // dig4: 之前显示Sel，现改为不显示/空白
            3'd4: begin seg_sel_r = 8'b1110_1111; disp_data = B_tens;      end // dig5: B 十位
            3'd5: begin seg_sel_r = 8'b1101_1111; disp_data = B_units;     end // dig6: B 个位
            3'd6: begin seg_sel_r = 8'b1011_1111; disp_data = A_tens;      end // dig7: A 十位
            3'd7: begin seg_sel_r = 8'b0111_1111; disp_data = A_units;     end // dig8: A 个位
            default: begin seg_sel_r = 8'b1111_1111; disp_data = 5'd16;    end
        endcase
    end
    
    // ==========================================
    // LED 模式显示赋值
    // ==========================================
    // 矩阵键盘扩展板上的 LED 为低电平点亮
    // 我们将 Sel 的 3 个比特直接传给前3个 LED（取反以实现 0=灭，1=亮）
    assign led_mode = ~Sel;
    
    // 4. 段选解码 (高电平有效)
    reg [7:0] seg_data_r;
    always @(*) begin
        case (disp_data)
            5'h00: seg_data_r = 8'h3F; // 0
            5'h01: seg_data_r = 8'h06; // 1
            5'h02: seg_data_r = 8'h5B; // 2
            5'h03: seg_data_r = 8'h4F; // 3
            5'h04: seg_data_r = 8'h66; // 4
            5'h05: seg_data_r = 8'h6D; // 5
            5'h06: seg_data_r = 8'h7D; // 6
            5'h07: seg_data_r = 8'h07; // 7
            5'h08: seg_data_r = 8'h7F; // 8
            5'h09: seg_data_r = 8'h6F; // 9
            5'h0A: seg_data_r = 8'h77; // A
            5'h0B: seg_data_r = 8'h7C; // b
            5'h0C: seg_data_r = 8'h39; // C
            5'h0D: seg_data_r = 8'h5E; // d
            5'h0E: seg_data_r = 8'h79; // E
            5'h0F: seg_data_r = 8'h71; // F
            default: seg_data_r = 8'h00; // 16 代表全灭
        endcase
    end

    assign seg_sel = seg_sel_r;
    assign seg_data = seg_data_r;

endmodule
