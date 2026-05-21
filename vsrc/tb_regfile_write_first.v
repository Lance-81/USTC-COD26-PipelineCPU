`timescale 1ns / 1ps

module tb_regfile_write_first;
    reg                     clk;
    reg         [ 4 : 0]    rf_ra0;
    reg         [ 4 : 0]    rf_ra1;
    reg         [ 4 : 0]    rf_wa;
    reg         [ 0 : 0]    rf_we;
    reg         [31 : 0]    rf_wd;
    reg         [ 4 : 0]    debug_reg_ra;
    reg         [ 0 : 0]    write_first_pass;

    wire        [31 : 0]    rf_rd0;
    wire        [31 : 0]    rf_rd1;
    wire        [31 : 0]    debug_reg_rd;

    REG_FILE dut (
        .clk            (clk            ),
        .rf_ra0         (rf_ra0         ),
        .rf_ra1         (rf_ra1         ),
        .rf_wa          (rf_wa          ),
        .rf_we          (rf_we          ),
        .rf_wd          (rf_wd          ),
        .debug_reg_ra   (debug_reg_ra   ),
        .rf_rd0         (rf_rd0         ),
        .rf_rd1         (rf_rd1         ),
        .debug_reg_rd   (debug_reg_rd   )
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin
        // 初始化所有输入信号。
        rf_ra0       = 5'd0;
        rf_ra1       = 5'd0;
        rf_wa        = 5'd0;
        rf_we        = 1'b0;
        rf_wd        = 32'h0000_0000;
        debug_reg_ra = 5'd0;
        write_first_pass = 1'b0;

        // 第一步：先把旧值写入x5，模拟寄存器里原本已经有一个旧数据。
        @(negedge clk);
        rf_we = 1'b1;
        rf_wa = 5'd5;
        rf_wd = 32'h1111_2222;
        @(posedge clk);
        #1;
        rf_we = 1'b0;
        rf_ra0 = 5'd5;
        rf_ra1 = 5'd5;
        #1;
        $display("REG_FILE write-first test start:");
        $display("1. After writing old x5 value: rf_rd0 = 0x%08h, rf_rd1 = 0x%08h", rf_rd0, rf_rd1);

        // 第二步：同一个周期内，WB段准备向x5写入新值，ID段同时读取x5。
        // 若寄存器堆是写优先，普通读口应立即读到rf_wd的新值0xAAAA5555。
        @(negedge clk);
        rf_we = 1'b1;
        rf_wa = 5'd5;
        rf_wd = 32'hAAAA_5555;
        rf_ra0 = 5'd5;
        rf_ra1 = 5'd5;
        #1;
        $display("2. Same-cycle write x5=0xAAAA5555 and read x5:");
        $display("   Read ports: rf_rd0 = 0x%08h, rf_rd1 = 0x%08h", rf_rd0, rf_rd1);
        write_first_pass = (rf_rd0 == 32'hAAAA_5555) && (rf_rd1 == 32'hAAAA_5555);

        // 第三步：时钟上升沿之后，新值真正写入寄存器堆。
        @(posedge clk);
        #1;
        rf_we = 1'b0;
        #1;
        $display("3. After clock edge stores new x5 value:");
        $display("   Read ports: rf_rd0 = 0x%08h, rf_rd1 = 0x%08h", rf_rd0, rf_rd1);

        // 观察标准：
        // 如果第2步普通读口已经输出0xAAAA5555，
        // 就说明普通读口使用了写优先旁路逻辑。
        if (write_first_pass) begin
            $display("WRITE_FIRST_TEST_PASS");
        end
        else begin
            $display("WRITE_FIRST_TEST_FAIL");
        end

        $finish;
    end
endmodule
