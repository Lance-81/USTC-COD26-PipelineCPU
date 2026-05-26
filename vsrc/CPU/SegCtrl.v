module SegCtrl (
    input                   [ 0 : 0]            rf_we_ex,
    input                   [ 1 : 0]            rf_wd_sel_ex,
    input                   [ 4 : 0]            rf_wa_ex,
    input                   [ 4 : 0]            rf_ra0_id,
    input                   [ 4 : 0]            rf_ra1_id,
    input                   [ 1 : 0]            npc_sel_ex,

    output      reg         [ 0 : 0]            stall_pc,
    output      reg         [ 0 : 0]            stall_if_id,
    output      reg         [ 0 : 0]            flush_if_id,
    output      reg         [ 0 : 0]            flush_id_ex
);

    localparam RF_WD_DMEM = 2'b10;
    localparam NPC_PC4    = 2'b00;

    wire [ 0 : 0] load_use_hazard;
    wire [ 0 : 0] control_hazard;

    // Lab6新增：EX段如果是load，数据要到MEM段末尾才产生，
    // 下一条ID段指令若立刻使用该寄存器，就必须插入一个气泡。
    assign load_use_hazard = rf_we_ex &&
                             (rf_wd_sel_ex == RF_WD_DMEM) &&
                             (rf_wa_ex != 5'd0) &&
                             ((rf_ra0_id == rf_wa_ex) ||
                              (rf_ra1_id == rf_wa_ex));

    // Lab6新增：本CPU默认预测PC+4，只有EX段发现实际需要跳转时，
    // IF/ID和ID/EX里顺序取到的两条指令才是错误路径，需要冲刷。
    assign control_hazard = (npc_sel_ex != NPC_PC4);

    always @(*) begin
        stall_pc    = 1'b0;
        stall_if_id = 1'b0;
        flush_if_id = 1'b0;
        flush_id_ex = 1'b0;

        if (control_hazard) begin
            // 跳转目标已经由npc_sel_ex选出，PC不能停驻；
            // 只清空错误路径上的IF/ID和ID/EX两级。
            flush_if_id = 1'b1;
            flush_id_ex = 1'b1;
        end
        else if (load_use_hazard) begin
            // Load-Use需要让load继续向MEM/WB流动，同时把使用者留在ID段。
            // 因此PC与IF/ID停驻，ID/EX清空为nop，等价于插入一个气泡。
            stall_pc    = 1'b1;
            stall_if_id = 1'b1;
            flush_id_ex = 1'b1;
        end
    end

endmodule
