// RV32I中的nop为 addi x0, x0, 0，机器码是32'h00000013。
// flush/rst时把指令字段置为nop，控制信号和commit清零，即形成bubble。

module IF_ID_REG (
    input                   [ 0 : 0]            clk,
    input                   [ 0 : 0]            rst,
    input                   [ 0 : 0]            en,
    input                   [ 0 : 0]            stall,
    input                   [ 0 : 0]            flush,

    input                   [ 0 : 0]            commit_i,
    input                   [31 : 0]            pc_i,
    input                   [31 : 0]            pc_add4_i,
    input                   [31 : 0]            inst_i,

    output      reg         [ 0 : 0]            commit_o,
    output      reg         [31 : 0]            pc_o,
    output      reg         [31 : 0]            pc_add4_o,
    output      reg         [31 : 0]            inst_o
);

    localparam NOP_INST = 32'H00000013;

    always @(posedge clk) begin
        if (rst) begin
            commit_o    <= 1'b0;
            pc_o        <= 32'b0;
            pc_add4_o   <= 32'b0;
            inst_o      <= NOP_INST;
        end
        else if (en) begin
            if (flush) begin
                commit_o    <= 1'b0;
                pc_o        <= 32'b0;
                pc_add4_o   <= 32'b0;
                inst_o      <= NOP_INST;
            end
            else if (!stall) begin
                commit_o    <= commit_i;
                pc_o        <= pc_i;
                pc_add4_o   <= pc_add4_i;
                inst_o      <= inst_i;
            end
        end
    end

endmodule

module ID_EX_REG (
    input                   [ 0 : 0]            clk,
    input                   [ 0 : 0]            rst,
    input                   [ 0 : 0]            en,
    input                   [ 0 : 0]            stall,
    input                   [ 0 : 0]            flush,

    input                   [ 0 : 0]            commit_i,
    input                   [31 : 0]            pc_i,
    input                   [31 : 0]            pc_add4_i,
    input                   [31 : 0]            inst_i,
    input                   [ 4 : 0]            alu_op_i,
    input                   [ 3 : 0]            dmem_access_i,
    input                   [31 : 0]            imm_i,
    input                   [ 4 : 0]            rf_ra0_i,
    input                   [ 4 : 0]            rf_ra1_i,
    input                   [ 4 : 0]            rf_wa_i,
    input                   [ 0 : 0]            rf_we_i,
    input                   [ 1 : 0]            rf_wd_sel_i,
    input                   [ 0 : 0]            alu_src0_sel_i,
    input                   [ 0 : 0]            alu_src1_sel_i,
    input                   [ 3 : 0]            br_type_i,
    input                   [31 : 0]            rf_rd0_i,
    input                   [31 : 0]            rf_rd1_i,

    output      reg         [ 0 : 0]            commit_o,
    output      reg         [31 : 0]            pc_o,
    output      reg         [31 : 0]            pc_add4_o,
    output      reg         [31 : 0]            inst_o,
    output      reg         [ 4 : 0]            alu_op_o,
    output      reg         [ 3 : 0]            dmem_access_o,
    output      reg         [31 : 0]            imm_o,
    output      reg         [ 4 : 0]            rf_ra0_o,
    output      reg         [ 4 : 0]            rf_ra1_o,
    output      reg         [ 4 : 0]            rf_wa_o,
    output      reg         [ 0 : 0]            rf_we_o,
    output      reg         [ 1 : 0]            rf_wd_sel_o,
    output      reg         [ 0 : 0]            alu_src0_sel_o,
    output      reg         [ 0 : 0]            alu_src1_sel_o,
    output      reg         [ 3 : 0]            br_type_o,
    output      reg         [31 : 0]            rf_rd0_o,
    output      reg         [31 : 0]            rf_rd1_o
);

    localparam NOP_INST = 32'H00000013;

    always @(posedge clk) begin
        if (rst) begin
            commit_o        <= 1'b0;
            pc_o            <= 32'b0;
            pc_add4_o       <= 32'b0;
            inst_o          <= NOP_INST;
            alu_op_o        <= 5'b0;
            dmem_access_o   <= 4'b0;
            imm_o           <= 32'b0;
            rf_ra0_o        <= 5'b0;
            rf_ra1_o        <= 5'b0;
            rf_wa_o         <= 5'b0;
            rf_we_o         <= 1'b0;
            rf_wd_sel_o     <= 2'b0;
            alu_src0_sel_o  <= 1'b0;
            alu_src1_sel_o  <= 1'b0;
            br_type_o       <= 4'b0;
            rf_rd0_o        <= 32'b0;
            rf_rd1_o        <= 32'b0;
        end
        else if (en) begin
            if (flush) begin
                commit_o        <= 1'b0;
                pc_o            <= 32'b0;
                pc_add4_o       <= 32'b0;
                inst_o          <= NOP_INST;
                alu_op_o        <= 5'b0;
                dmem_access_o   <= 4'b0;
                imm_o           <= 32'b0;
                rf_ra0_o        <= 5'b0;
                rf_ra1_o        <= 5'b0;
                rf_wa_o         <= 5'b0;
                rf_we_o         <= 1'b0;
                rf_wd_sel_o     <= 2'b0;
                alu_src0_sel_o  <= 1'b0;
                alu_src1_sel_o  <= 1'b0;
                br_type_o       <= 4'b0;
                rf_rd0_o        <= 32'b0;
                rf_rd1_o        <= 32'b0;
            end
            else if (!stall) begin
                commit_o        <= commit_i;
                pc_o            <= pc_i;
                pc_add4_o       <= pc_add4_i;
                inst_o          <= inst_i;
                alu_op_o        <= alu_op_i;
                dmem_access_o   <= dmem_access_i;
                imm_o           <= imm_i;
                rf_ra0_o        <= rf_ra0_i;
                rf_ra1_o        <= rf_ra1_i;
                rf_wa_o         <= rf_wa_i;
                rf_we_o         <= rf_we_i;
                rf_wd_sel_o     <= rf_wd_sel_i;
                alu_src0_sel_o  <= alu_src0_sel_i;
                alu_src1_sel_o  <= alu_src1_sel_i;
                br_type_o       <= br_type_i;
                rf_rd0_o        <= rf_rd0_i;
                rf_rd1_o        <= rf_rd1_i;
            end
        end
    end

endmodule

module EX_MEM_REG (
    input                   [ 0 : 0]            clk,
    input                   [ 0 : 0]            rst,
    input                   [ 0 : 0]            en,
    input                   [ 0 : 0]            stall,
    input                   [ 0 : 0]            flush,

    input                   [ 0 : 0]            commit_i,
    input                   [31 : 0]            pc_i,
    input                   [31 : 0]            pc_add4_i,
    input                   [31 : 0]            inst_i,
    input                   [ 3 : 0]            dmem_access_i,
    input                   [ 4 : 0]            rf_wa_i,
    input                   [ 0 : 0]            rf_we_i,
    input                   [ 1 : 0]            rf_wd_sel_i,
    input                   [31 : 0]            alu_res_i,
    input                   [31 : 0]            rf_rd1_i,

    output      reg         [ 0 : 0]            commit_o,
    output      reg         [31 : 0]            pc_o,
    output      reg         [31 : 0]            pc_add4_o,
    output      reg         [31 : 0]            inst_o,
    output      reg         [ 3 : 0]            dmem_access_o,
    output      reg         [ 4 : 0]            rf_wa_o,
    output      reg         [ 0 : 0]            rf_we_o,
    output      reg         [ 1 : 0]            rf_wd_sel_o,
    output      reg         [31 : 0]            alu_res_o,
    output      reg         [31 : 0]            rf_rd1_o
);

    localparam NOP_INST = 32'H00000013;

    always @(posedge clk) begin
        if (rst) begin
            commit_o        <= 1'b0;
            pc_o            <= 32'b0;
            pc_add4_o       <= 32'b0;
            inst_o          <= NOP_INST;
            dmem_access_o   <= 4'b0;
            rf_wa_o         <= 5'b0;
            rf_we_o         <= 1'b0;
            rf_wd_sel_o     <= 2'b0;
            alu_res_o       <= 32'b0;
            rf_rd1_o        <= 32'b0;
        end
        else if (en) begin
            if (flush) begin
                commit_o        <= 1'b0;
                pc_o            <= 32'b0;
                pc_add4_o       <= 32'b0;
                inst_o          <= NOP_INST;
                dmem_access_o   <= 4'b0;
                rf_wa_o         <= 5'b0;
                rf_we_o         <= 1'b0;
                rf_wd_sel_o     <= 2'b0;
                alu_res_o       <= 32'b0;
                rf_rd1_o        <= 32'b0;
            end
            else if (!stall) begin
                commit_o        <= commit_i;
                pc_o            <= pc_i;
                pc_add4_o       <= pc_add4_i;
                inst_o          <= inst_i;
                dmem_access_o   <= dmem_access_i;
                rf_wa_o         <= rf_wa_i;
                rf_we_o         <= rf_we_i;
                rf_wd_sel_o     <= rf_wd_sel_i;
                alu_res_o       <= alu_res_i;
                rf_rd1_o        <= rf_rd1_i;
            end
        end
    end

endmodule

module MEM_WB_REG (
    input                   [ 0 : 0]            clk,
    input                   [ 0 : 0]            rst,
    input                   [ 0 : 0]            en,
    input                   [ 0 : 0]            stall,
    input                   [ 0 : 0]            flush,

    input                   [ 0 : 0]            commit_i,
    input                   [31 : 0]            pc_i,
    input                   [31 : 0]            pc_add4_i,
    input                   [31 : 0]            inst_i,
    input                   [ 4 : 0]            rf_wa_i,
    input                   [ 0 : 0]            rf_we_i,
    input                   [ 1 : 0]            rf_wd_sel_i,
    input                   [31 : 0]            alu_res_i,
    input                   [31 : 0]            dmem_rd_i,
    input                   [ 0 : 0]            dmem_we_i,
    input                   [31 : 0]            dmem_addr_i,
    input                   [31 : 0]            dmem_wdata_i,

    output      reg         [ 0 : 0]            commit_o,
    output      reg         [31 : 0]            pc_o,
    output      reg         [31 : 0]            pc_add4_o,
    output      reg         [31 : 0]            inst_o,
    output      reg         [ 4 : 0]            rf_wa_o,
    output      reg         [ 0 : 0]            rf_we_o,
    output      reg         [ 1 : 0]            rf_wd_sel_o,
    output      reg         [31 : 0]            alu_res_o,
    output      reg         [31 : 0]            dmem_rd_o,
    output      reg         [ 0 : 0]            dmem_we_o,
    output      reg         [31 : 0]            dmem_addr_o,
    output      reg         [31 : 0]            dmem_wdata_o
);

    localparam NOP_INST = 32'H00000013;

    always @(posedge clk) begin
        if (rst) begin
            commit_o        <= 1'b0;
            pc_o            <= 32'b0;
            pc_add4_o       <= 32'b0;
            inst_o          <= NOP_INST;
            rf_wa_o         <= 5'b0;
            rf_we_o         <= 1'b0;
            rf_wd_sel_o     <= 2'b0;
            alu_res_o       <= 32'b0;
            dmem_rd_o       <= 32'b0;
            dmem_we_o       <= 1'b0;
            dmem_addr_o     <= 32'b0;
            dmem_wdata_o    <= 32'b0;
        end
        else if (en) begin
            if (flush) begin
                commit_o        <= 1'b0;
                pc_o            <= 32'b0;
                pc_add4_o       <= 32'b0;
                inst_o          <= NOP_INST;
                rf_wa_o         <= 5'b0;
                rf_we_o         <= 1'b0;
                rf_wd_sel_o     <= 2'b0;
                alu_res_o       <= 32'b0;
                dmem_rd_o       <= 32'b0;
                dmem_we_o       <= 1'b0;
                dmem_addr_o     <= 32'b0;
                dmem_wdata_o    <= 32'b0;
            end
            else if (!stall) begin
                commit_o        <= commit_i;
                pc_o            <= pc_i;
                pc_add4_o       <= pc_add4_i;
                inst_o          <= inst_i;
                rf_wa_o         <= rf_wa_i;
                rf_we_o         <= rf_we_i;
                rf_wd_sel_o     <= rf_wd_sel_i;
                alu_res_o       <= alu_res_i;
                dmem_rd_o       <= dmem_rd_i;
                dmem_we_o       <= dmem_we_i;
                dmem_addr_o     <= dmem_addr_i;
                dmem_wdata_o    <= dmem_wdata_i;
            end
        end
    end

endmodule
