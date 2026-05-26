`define HALT_INST           32'H00100073

module CPU (
    input                   [ 0 : 0]            clk,
    input                   [ 0 : 0]            rst,

    input                   [ 0 : 0]            global_en,

/* ------------------------------ Memory (inst) ----------------------------- */
    output                  [31 : 0]            imem_raddr,
    input                   [31 : 0]            imem_rdata,

/* ------------------------------ Memory (data) ----------------------------- */
    input                   [31 : 0]            dmem_rdata,
    output                  [ 0 : 0]            dmem_we,
    output                  [31 : 0]            dmem_addr,
    output                  [31 : 0]            dmem_wdata,

/* ---------------------------------- Debug --------------------------------- */
    output                  [ 0 : 0]            commit,
    output                  [31 : 0]            commit_pc,
    output                  [31 : 0]            commit_instr,
    output                  [ 0 : 0]            commit_halt,
    output                  [ 0 : 0]            commit_reg_we,
    output                  [ 4 : 0]            commit_reg_wa,
    output                  [31 : 0]            commit_reg_wd,
    output                  [ 0 : 0]            commit_dmem_we,
    output                  [31 : 0]            commit_dmem_wa,
    output                  [31 : 0]            commit_dmem_wd,

    input                   [ 4 : 0]            debug_reg_ra,
    output                  [31 : 0]            debug_reg_rd
);

    localparam NPC_PC4 = 2'b00;
    localparam NPC_BR  = 2'b01;
    localparam NPC_J   = 2'b10;

    localparam DMEM_SB = 4'b1001;
    localparam DMEM_SH = 4'b1010;
    localparam DMEM_SW = 4'b1011;

/* -------------------------------- IF stage -------------------------------- */
    wire [31 : 0] pc_if;
    wire [31 : 0] pc_add4_if;
    wire [31 : 0] npc_if;
    wire [31 : 0] inst_if;
    wire [ 0 : 0] commit_if;

    // IF段只负责根据PC取指。无冒险流水线默认预测“下一条为PC+4”。
    assign pc_add4_if = pc_if + 32'd4;
    assign imem_raddr = pc_if;
    assign inst_if    = imem_rdata;
    assign commit_if  = 1'b1;

/* -------------------------------- ID stage -------------------------------- */
    wire [ 0 : 0] commit_id;
    wire [31 : 0] pc_id;
    wire [31 : 0] pc_add4_id;
    wire [31 : 0] inst_id;

    wire [ 4 : 0] alu_op_id;
    wire [ 3 : 0] dmem_access_id;
    wire [31 : 0] imm_id;
    wire [ 4 : 0] rf_ra0_id;
    wire [ 4 : 0] rf_ra1_id;
    wire [ 4 : 0] rf_wa_id;
    wire [ 0 : 0] rf_we_id;
    wire [ 1 : 0] rf_wd_sel_id;
    wire [ 0 : 0] alu_src0_sel_id;
    wire [ 0 : 0] alu_src1_sel_id;
    wire [ 3 : 0] br_type_id;
    wire [31 : 0] rf_rd0_id;
    wire [31 : 0] rf_rd1_id;

/* -------------------------------- EX stage -------------------------------- */
    wire [ 0 : 0] commit_ex;
    wire [31 : 0] pc_ex;
    wire [31 : 0] pc_add4_ex;
    wire [31 : 0] inst_ex;
    wire [ 4 : 0] alu_op_ex;
    wire [ 3 : 0] dmem_access_ex;
    wire [31 : 0] imm_ex;
    wire [ 4 : 0] rf_wa_ex;
    wire [ 0 : 0] rf_we_ex;
    wire [ 1 : 0] rf_wd_sel_ex;
    wire [ 0 : 0] alu_src0_sel_ex;
    wire [ 0 : 0] alu_src1_sel_ex;
    wire [ 3 : 0] br_type_ex;
    wire [ 4 : 0] rf_ra0_ex;
    wire [ 4 : 0] rf_ra1_ex;
    wire [31 : 0] rf_rd0_raw_ex;
    wire [31 : 0] rf_rd1_raw_ex;
    wire [31 : 0] rf_rd0_ex;
    wire [31 : 0] rf_rd1_ex;
    wire [ 0 : 0] rf_rd0_fe;
    wire [ 0 : 0] rf_rd1_fe;
    wire [31 : 0] rf_rd0_fd;
    wire [31 : 0] rf_rd1_fd;
    wire [31 : 0] alu_src0_ex;
    wire [31 : 0] alu_src1_ex;
    wire [31 : 0] alu_res_ex;
    wire [31 : 0] pc_branch_ex;
    wire [31 : 0] pc_j_ex;
    wire [ 1 : 0] npc_sel_ex;
    wire [ 0 : 0] stall_pc;
    wire [ 0 : 0] stall_if_id;
    wire [ 0 : 0] flush_if_id;
    wire [ 0 : 0] flush_id_ex;

/* -------------------------------- MEM stage ------------------------------- */
    wire [ 0 : 0] commit_mem;
    wire [31 : 0] pc_mem;
    wire [31 : 0] pc_add4_mem;
    wire [31 : 0] inst_mem;
    wire [ 3 : 0] dmem_access_mem;
    wire [ 4 : 0] rf_wa_mem;
    wire [ 0 : 0] rf_we_mem;
    wire [ 1 : 0] rf_wd_sel_mem;
    wire [31 : 0] alu_res_mem;
    wire [31 : 0] rf_rd1_mem;
    wire [31 : 0] rf_wd_mem;
    wire [ 0 : 0] dmem_we_raw_mem;
    wire [31 : 0] dmem_rd_out_mem;
    wire [31 : 0] dmem_wd_out_mem;

/* -------------------------------- WB stage -------------------------------- */
    wire [ 0 : 0] commit_wb;
    wire [31 : 0] pc_wb;
    wire [31 : 0] pc_add4_wb;
    wire [31 : 0] inst_wb;
    wire [ 4 : 0] rf_wa_wb;
    wire [ 0 : 0] rf_we_wb;
    wire [ 1 : 0] rf_wd_sel_wb;
    wire [31 : 0] alu_res_wb;
    wire [31 : 0] dmem_rd_wb;
    wire [ 0 : 0] dmem_we_wb;
    wire [31 : 0] dmem_addr_wb;
    wire [31 : 0] dmem_wdata_wb;
    wire [31 : 0] rf_wd_wb;
    wire [ 0 : 0] rf_we_en_wb;

/* ------------------------------ PC and IF/ID ------------------------------ */
    PC my_pc (
        .clk            (clk            ),
        .rst            (rst            ),
        .en             (global_en      ),
        .stall          (stall_pc       ),
        .flush          (flush_if_id    ),
        .npc            (npc_if         ),
        .pc             (pc_if          )
    );

    MUX2 #(
        .WIDTH          (32             )
    ) mux_npc (
        .src0           (pc_add4_if     ),
        .src1           (pc_branch_ex   ),
        .src2           (pc_j_ex        ),
        .src3           (32'b0          ),
        .sel            (npc_sel_ex     ),
        .res            (npc_if         )
    );

    // Lab6新增：集中产生PC和段间寄存器的停驻/冲刷控制信号。
    // 控制冒险时flush_if_id同时交给PC，表示PC应采用已经修正好的npc。
    // commit_ex用于避免气泡中的控制信号误触发Load-Use停顿。
    SegCtrl my_segctrl (
        .rf_we_ex       (commit_ex & rf_we_ex ),
        .rf_wd_sel_ex   (rf_wd_sel_ex         ),
        .rf_wa_ex       (rf_wa_ex             ),
        .rf_ra0_id      (rf_ra0_id            ),
        .rf_ra1_id      (rf_ra1_id            ),
        .npc_sel_ex     (npc_sel_ex           ),
        .stall_pc       (stall_pc             ),
        .stall_if_id    (stall_if_id          ),
        .flush_if_id    (flush_if_id          ),
        .flush_id_ex    (flush_id_ex          )
    );

    IF_ID_REG if_id_reg (
        .clk            (clk            ),
        .rst            (rst            ),
        .en             (global_en      ),
        .stall          (stall_if_id    ),
        .flush          (flush_if_id    ),
        .commit_i       (commit_if      ),
        .pc_i           (pc_if          ),
        .pc_add4_i      (pc_add4_if     ),
        .inst_i         (inst_if        ),
        .commit_o       (commit_id      ),
        .pc_o           (pc_id          ),
        .pc_add4_o      (pc_add4_id     ),
        .inst_o         (inst_id        )
    );

/* ------------------------------ ID and ID/EX ------------------------------ */
    DECODER my_decoder (
        .inst           (inst_id            ),
        .alu_op         (alu_op_id          ),
        .dmem_access    (dmem_access_id     ),
        .imm            (imm_id             ),
        .rf_ra0         (rf_ra0_id          ),
        .rf_ra1         (rf_ra1_id          ),
        .rf_wa          (rf_wa_id           ),
        .rf_we          (rf_we_id           ),
        .rf_wd_sel      (rf_wd_sel_id       ),
        .alu_src0_sel   (alu_src0_sel_id    ),
        .alu_src1_sel   (alu_src1_sel_id    ),
        .br_type        (br_type_id         )
    );

    REG_FILE my_reg_file (
        .clk            (clk            ),
        .rf_ra0         (rf_ra0_id      ),
        .rf_ra1         (rf_ra1_id      ),
        .rf_wa          (rf_wa_wb       ),
        .rf_we          (rf_we_en_wb    ),
        .rf_wd          (rf_wd_wb       ),
        .debug_reg_ra   (debug_reg_ra   ),
        .rf_rd0         (rf_rd0_id      ),
        .rf_rd1         (rf_rd1_id      ),
        .debug_reg_rd   (debug_reg_rd   )
    );

    ID_EX_REG id_ex_reg (
        .clk                (clk                ),
        .rst                (rst                ),
        .en                 (global_en          ),
        .stall              (1'b0               ),
        .flush              (flush_id_ex        ),
        .commit_i           (commit_id          ),
        .pc_i               (pc_id              ),
        .pc_add4_i          (pc_add4_id         ),
        .inst_i             (inst_id            ),
        .alu_op_i           (alu_op_id          ),
        .dmem_access_i      (dmem_access_id     ),
        .imm_i              (imm_id             ),
        .rf_ra0_i           (rf_ra0_id          ),
        .rf_ra1_i           (rf_ra1_id          ),
        .rf_wa_i            (rf_wa_id           ),
        .rf_we_i            (rf_we_id           ),
        .rf_wd_sel_i        (rf_wd_sel_id       ),
        .alu_src0_sel_i     (alu_src0_sel_id    ),
        .alu_src1_sel_i     (alu_src1_sel_id    ),
        .br_type_i          (br_type_id         ),
        .rf_rd0_i           (rf_rd0_id          ),
        .rf_rd1_i           (rf_rd1_id          ),
        .commit_o           (commit_ex          ),
        .pc_o               (pc_ex              ),
        .pc_add4_o          (pc_add4_ex         ),
        .inst_o             (inst_ex            ),
        .alu_op_o           (alu_op_ex          ),
        .dmem_access_o      (dmem_access_ex     ),
        .imm_o              (imm_ex             ),
        .rf_ra0_o           (rf_ra0_ex          ),
        .rf_ra1_o           (rf_ra1_ex          ),
        .rf_wa_o            (rf_wa_ex           ),
        .rf_we_o            (rf_we_ex           ),
        .rf_wd_sel_o        (rf_wd_sel_ex       ),
        .alu_src0_sel_o     (alu_src0_sel_ex    ),
        .alu_src1_sel_o     (alu_src1_sel_ex    ),
        .br_type_o          (br_type_ex         ),
        .rf_rd0_o           (rf_rd0_raw_ex      ),
        .rf_rd1_o           (rf_rd1_raw_ex      )
    );

/* ----------------------------- EX and EX/MEM ------------------------------ */
    Forwarding my_forwarding (
        .rf_we_mem      (commit_mem & rf_we_mem ),
        .rf_we_wb       (commit_wb & rf_we_wb   ),
        .rf_wa_mem      (rf_wa_mem              ),
        .rf_wa_wb       (rf_wa_wb               ),
        .rf_wd_mem      (rf_wd_mem              ),
        .rf_wd_wb       (rf_wd_wb               ),
        .rf_ra0_ex      (rf_ra0_ex              ),
        .rf_ra1_ex      (rf_ra1_ex              ),
        .rf_rd0_fe      (rf_rd0_fe              ),
        .rf_rd1_fe      (rf_rd1_fe              ),
        .rf_rd0_fd      (rf_rd0_fd              ),
        .rf_rd1_fd      (rf_rd1_fd              )
    );

    // Lab6新增：段间寄存器保存的是寄存器堆读出的原始值，
    // 真正进入EX段使用前，需要先根据前递单元选择最新数据。
    MUX1 #(
        .WIDTH          (32             )
    ) mux_rf_rd0_forward (
        .src0           (rf_rd0_raw_ex  ),
        .src1           (rf_rd0_fd      ),
        .sel            (rf_rd0_fe      ),
        .res            (rf_rd0_ex      )
    );

    MUX1 #(
        .WIDTH          (32             )
    ) mux_rf_rd1_forward (
        .src0           (rf_rd1_raw_ex  ),
        .src1           (rf_rd1_fd      ),
        .sel            (rf_rd1_fe      ),
        .res            (rf_rd1_ex      )
    );

    MUX1 #(
        .WIDTH          (32             )
    ) mux_alu_src0 (
        .src0           (rf_rd0_ex      ),
        .src1           (pc_ex          ),
        .sel            (alu_src0_sel_ex),
        .res            (alu_src0_ex    )
    );

    MUX1 #(
        .WIDTH          (32             )
    ) mux_alu_src1 (
        .src0           (rf_rd1_ex      ),
        .src1           (imm_ex         ),
        .sel            (alu_src1_sel_ex),
        .res            (alu_src1_ex    )
    );

    ALU my_alu (
        .alu_src0       (alu_src0_ex    ),
        .alu_src1       (alu_src1_ex    ),
        .alu_op         (alu_op_ex      ),
        .alu_res        (alu_res_ex     )
    );

    BRANCH my_branch (
        .br_type        (br_type_ex     ),
        .br_src0        (rf_rd0_ex      ),
        .br_src1        (rf_rd1_ex      ),
        .npc_sel        (npc_sel_ex     )
    );

    // 分支和jal的目标是pc+offset；jalr的目标是(rs1+offset)&~1。
    assign pc_branch_ex = pc_ex + imm_ex;
    assign pc_j_ex      = {alu_res_ex[31 : 1], 1'b0};

    EX_MEM_REG ex_mem_reg (
        .clk                (clk                ),
        .rst                (rst                ),
        .en                 (global_en          ),
        .stall              (1'b0               ),
        .flush              (1'b0               ),
        .commit_i           (commit_ex          ),
        .pc_i               (pc_ex              ),
        .pc_add4_i          (pc_add4_ex         ),
        .inst_i             (inst_ex            ),
        .dmem_access_i      (dmem_access_ex     ),
        .rf_wa_i            (rf_wa_ex           ),
        .rf_we_i            (rf_we_ex           ),
        .rf_wd_sel_i        (rf_wd_sel_ex       ),
        .alu_res_i          (alu_res_ex         ),
        .rf_rd1_i           (rf_rd1_ex          ),
        .commit_o           (commit_mem         ),
        .pc_o               (pc_mem             ),
        .pc_add4_o          (pc_add4_mem        ),
        .inst_o             (inst_mem           ),
        .dmem_access_o      (dmem_access_mem    ),
        .rf_wa_o            (rf_wa_mem          ),
        .rf_we_o            (rf_we_mem          ),
        .rf_wd_sel_o        (rf_wd_sel_mem      ),
        .alu_res_o          (alu_res_mem        ),
        .rf_rd1_o           (rf_rd1_mem         )
    );

/* ----------------------------- MEM and MEM/WB ----------------------------- */
    // Lab6新增：MEM段可立即前递的是上一拍EX段算出的ALU结果。
    // load的数据要到MEM段末尾才有效，Load-Use冒险已由SegCtrl插入气泡，
    // 因此真正需要load结果的指令会在下一拍从WB段前递。
    assign rf_wd_mem = alu_res_mem;

    assign dmem_we_raw_mem = commit_mem &&
                             ((dmem_access_mem == DMEM_SB) ||
                              (dmem_access_mem == DMEM_SH) ||
                              (dmem_access_mem == DMEM_SW));

    assign dmem_we    = global_en & dmem_we_raw_mem;
    assign dmem_addr  = alu_res_mem;
    assign dmem_wdata = dmem_wd_out_mem;

    SLU my_slu (
        .addr           (alu_res_mem        ),
        .dmem_access    (dmem_access_mem    ),
        .rd_in          (dmem_rdata         ),
        .wd_in          (rf_rd1_mem         ),
        .rd_out         (dmem_rd_out_mem    ),
        .wd_out         (dmem_wd_out_mem    )
    );

    MEM_WB_REG mem_wb_reg (
        .clk                (clk                ),
        .rst                (rst                ),
        .en                 (global_en          ),
        .stall              (1'b0               ),
        .flush              (1'b0               ),
        .commit_i           (commit_mem         ),
        .pc_i               (pc_mem             ),
        .pc_add4_i          (pc_add4_mem        ),
        .inst_i             (inst_mem           ),
        .rf_wa_i            (rf_wa_mem          ),
        .rf_we_i            (rf_we_mem          ),
        .rf_wd_sel_i        (rf_wd_sel_mem      ),
        .alu_res_i          (alu_res_mem        ),
        .dmem_rd_i          (dmem_rd_out_mem    ),
        .dmem_we_i          (dmem_we_raw_mem    ),
        .dmem_addr_i        (alu_res_mem        ),
        .dmem_wdata_i       (dmem_wd_out_mem    ),
        .commit_o           (commit_wb          ),
        .pc_o               (pc_wb              ),
        .pc_add4_o          (pc_add4_wb         ),
        .inst_o             (inst_wb            ),
        .rf_wa_o            (rf_wa_wb           ),
        .rf_we_o            (rf_we_wb           ),
        .rf_wd_sel_o        (rf_wd_sel_wb       ),
        .alu_res_o          (alu_res_wb         ),
        .dmem_rd_o          (dmem_rd_wb         ),
        .dmem_we_o          (dmem_we_wb         ),
        .dmem_addr_o        (dmem_addr_wb       ),
        .dmem_wdata_o       (dmem_wdata_wb      )
    );

/* -------------------------------- WB stage -------------------------------- */
    MUX2 #(
        .WIDTH          (32             )
    ) mux_rf_wd (
        .src0           (pc_add4_wb     ),
        .src1           (alu_res_wb     ),
        .src2           (dmem_rd_wb     ),
        .src3           (32'b0          ),
        .sel            (rf_wd_sel_wb   ),
        .res            (rf_wd_wb       )
    );

    // 真实写寄存器堆时要同时满足：该流水级有效、指令需要写回、目的寄存器不是x0。
    assign rf_we_en_wb = global_en & commit_wb & rf_we_wb & (rf_wa_wb != 5'd0);

/* -------------------------------- Commit ---------------------------------- */
    reg  [ 0 : 0]   commit_reg          ;
    reg  [31 : 0]   commit_pc_reg       ;
    reg  [31 : 0]   commit_instr_reg    ;
    reg  [ 0 : 0]   commit_halt_reg     ;
    reg  [ 0 : 0]   commit_reg_we_reg   ;
    reg  [ 4 : 0]   commit_reg_wa_reg   ;
    reg  [31 : 0]   commit_reg_wd_reg   ;
    reg  [ 0 : 0]   commit_dmem_we_reg  ;
    reg  [31 : 0]   commit_dmem_wa_reg  ;
    reg  [31 : 0]   commit_dmem_wd_reg  ;

    // commit端口描述的是“本拍已经完成并写回/访存的指令”。
    // 因为寄存器堆写入发生在时钟沿，commit也打一拍寄存，保证外部debug读到的是提交后的状态。
    always @(posedge clk) begin
        if (rst) begin
            commit_reg          <= 1'b0;
            commit_pc_reg       <= 32'b0;
            commit_instr_reg    <= 32'b0;
            commit_halt_reg     <= 1'b0;
            commit_reg_we_reg   <= 1'b0;
            commit_reg_wa_reg   <= 5'b0;
            commit_reg_wd_reg   <= 32'b0;
            commit_dmem_we_reg  <= 1'b0;
            commit_dmem_wa_reg  <= 32'b0;
            commit_dmem_wd_reg  <= 32'b0;
        end
        else if (global_en) begin
            commit_reg          <= commit_wb;
            commit_pc_reg       <= commit_wb ? pc_wb : 32'b0;
            commit_instr_reg    <= commit_wb ? inst_wb : 32'b0;
            commit_halt_reg     <= commit_wb && (inst_wb == `HALT_INST);
            commit_reg_we_reg   <= commit_wb ? rf_we_wb : 1'b0;
            commit_reg_wa_reg   <= (commit_wb && rf_we_wb) ? rf_wa_wb : 5'b0;
            commit_reg_wd_reg   <= (commit_wb && rf_we_wb && (rf_wa_wb != 5'd0)) ? rf_wd_wb : 32'b0;
            commit_dmem_we_reg  <= commit_wb ? dmem_we_wb : 1'b0;
            commit_dmem_wa_reg  <= (commit_wb && dmem_we_wb) ? dmem_addr_wb : 32'b0;
            commit_dmem_wd_reg  <= (commit_wb && dmem_we_wb) ? dmem_wdata_wb : 32'b0;
        end
    end

    assign commit               = commit_reg;
    assign commit_pc            = commit_pc_reg;
    assign commit_instr         = commit_instr_reg;
    assign commit_halt          = commit_halt_reg;
    assign commit_reg_we        = commit_reg_we_reg;
    assign commit_reg_wa        = commit_reg_wa_reg;
    assign commit_reg_wd        = commit_reg_wd_reg;
    assign commit_dmem_we       = commit_dmem_we_reg;
    assign commit_dmem_wa       = commit_dmem_wa_reg;
    assign commit_dmem_wd       = commit_dmem_wd_reg;

endmodule
