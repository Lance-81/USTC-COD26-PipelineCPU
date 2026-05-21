module BRANCH(
    input                   [ 3 : 0]            br_type,

    input                   [31 : 0]            br_src0,
    input                   [31 : 0]            br_src1,

    output      reg         [ 1 : 0]            npc_sel
);

    // npc_sel信号
    localparam NPC_PC4 = 2'b00; // next_pc = pc + 4
    localparam NPC_BR  = 2'b01; // next_pc = pc + imm(offset)
    localparam NPC_J   = 2'b10; // next_pc = (rs1 + imm) & ~1

    // br_type
    localparam BR_NONE = 4'b0000;
    localparam BR_JAL  = 4'b0001;
    localparam BR_JALR = 4'b0010;
    localparam BR_BEQ  = 4'b0011;
    localparam BR_BNE  = 4'b0100;
    localparam BR_BLT  = 4'b0101;
    localparam BR_BGE  = 4'b0110;
    localparam BR_BLTU = 4'b0111;
    localparam BR_BGEU = 4'b1000;

    always @(*) begin
        // npc_sel默认值
        npc_sel = NPC_PC4;

        // 普通指令/跳转条件不成立: NPC_PC4
        // jal、跳转条件成立: PC_BR
        // jalr: NPC_J
        case (br_type)
            BR_JAL:
                npc_sel = NPC_BR;
            BR_JALR:
                npc_sel = NPC_J;
            BR_BEQ:
                npc_sel = (br_src0 == br_src1) ? NPC_BR : NPC_PC4;
            BR_BNE:
                npc_sel = (br_src0 != br_src1) ? NPC_BR : NPC_PC4;
            BR_BLT:
                npc_sel = ($signed(br_src0) < $signed(br_src1)) ? NPC_BR : NPC_PC4;
            BR_BGE:
                npc_sel = ($signed(br_src0) >= $signed(br_src1)) ? NPC_BR : NPC_PC4;
            BR_BLTU:
                npc_sel = (br_src0 < br_src1) ? NPC_BR : NPC_PC4;
            BR_BGEU:
                npc_sel = (br_src0 >= br_src1) ? NPC_BR : NPC_PC4;
            BR_NONE:
                npc_sel = NPC_PC4;
            default:
                npc_sel = NPC_PC4;
        endcase
    end

endmodule
