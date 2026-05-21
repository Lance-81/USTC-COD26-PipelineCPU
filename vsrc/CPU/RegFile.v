module REG_FILE (
    input                   [ 0 : 0]        clk,

    input                   [ 4 : 0]        rf_ra0,
    input                   [ 4 : 0]        rf_ra1,   
    input                   [ 4 : 0]        rf_wa,
    input                   [ 0 : 0]        rf_we,
    input                   [31 : 0]        rf_wd,

    input                   [ 4 : 0]        debug_reg_ra,

    output                  [31 : 0]        rf_rd0,
    output                  [31 : 0]        rf_rd1,

    output                  [31 : 0]        debug_reg_rd
);

    reg [31 : 0] reg_file [0 : 31];

    // 用于初始化寄存器
    integer i;
    initial begin
        for (i = 0; i < 32; i = i + 1)
            reg_file[i] = 0;
    end

    // 寄存器堆写操作：仅写使能有效且写地址不为0时进行写入
    // 保证了0号寄存器始终为0（其被初始化为0）
    always @(posedge clk) begin
        if (rf_we && (rf_wa != 5'd0))
            reg_file[rf_wa] <= rf_wd;
    end

    // 寄存器堆读操作：时钟异步，且采用“写优先”模式。
    // 在五级流水线中，WB段写回和ID段读寄存器会出现在同一个周期。
    // 如果ID段正好读取WB段即将写入的寄存器，就直接旁路rf_wd，
    // 等价于“先写后读”，避免无冒险流水线中相隔两条nop的依赖仍读到旧值。
    assign rf_rd0 = (rf_ra0 == 5'd0) ? 32'd0 :
                    ((rf_we && (rf_wa != 5'd0) && (rf_ra0 == rf_wa)) ? rf_wd : reg_file[rf_ra0]);
    assign rf_rd1 = (rf_ra1 == 5'd0) ? 32'd0 :
                    ((rf_we && (rf_wa != 5'd0) && (rf_ra1 == rf_wa)) ? rf_wd : reg_file[rf_ra1]);

    // debug接口用于外部查看真实寄存器文件内容，不参与写优先旁路。
    assign debug_reg_rd = (debug_reg_ra == 5'd0) ? 32'd0 : reg_file[debug_reg_ra];
endmodule
