module DECODER (
    input                   [31 : 0]            inst,

    output      reg         [ 4 : 0]            alu_op,

    output                  [ 3 : 0]            dmem_access,

    output      reg         [31 : 0]            imm,

    output                  [ 4 : 0]            rf_ra0,
    output                  [ 4 : 0]            rf_ra1,
    output                  [ 4 : 0]            rf_wa,
    output                  [ 0 : 0]            rf_we,
    output      reg         [ 1 : 0]            rf_wd_sel,

    output                  [ 0 : 0]            alu_src0_sel,
    output                  [ 0 : 0]            alu_src1_sel,

    output                  [ 3 : 0]            br_type
);

    localparam ALU_ADD  = 5'b00000;
    localparam ALU_SUB  = 5'b00010;
    localparam ALU_SLT  = 5'b00100;
    localparam ALU_SLTU = 5'b00101;
    localparam ALU_AND  = 5'b01001;
    localparam ALU_OR   = 5'b01010;
    localparam ALU_XOR  = 5'b01011;
    localparam ALU_SLL  = 5'b01110;
    localparam ALU_SRL  = 5'b01111;
    localparam ALU_SRA  = 5'b10000;
    localparam ALU_SRC1 = 5'b10010;

    localparam OPCODE_LOAD   = 7'b0000011;
    localparam OPCODE_I      = 7'b0010011;
    localparam OPCODE_AUIPC  = 7'b0010111;
    localparam OPCODE_STORE  = 7'b0100011;
    localparam OPCODE_R      = 7'b0110011;
    localparam OPCODE_LUI    = 7'b0110111;
    localparam OPCODE_BRANCH = 7'b1100011;
    localparam OPCODE_JALR   = 7'b1100111;
    localparam OPCODE_JAL    = 7'b1101111;

    localparam DMEM_NONE = 4'b0000;
    localparam DMEM_LB   = 4'b0001;
    localparam DMEM_LH   = 4'b0010;
    localparam DMEM_LW   = 4'b0011;
    localparam DMEM_LBU  = 4'b0100;
    localparam DMEM_LHU  = 4'b0101;
    localparam DMEM_SB   = 4'b1001;
    localparam DMEM_SH   = 4'b1010;
    localparam DMEM_SW   = 4'b1011;

    // 写回寄存器堆的数据来自哪里
    localparam RF_WD_PC4  = 2'b00;
    localparam RF_WD_ALU  = 2'b01;
    localparam RF_WD_DMEM = 2'b10; // 数据存储器
    localparam RF_WD_ZERO = 2'b11;

    localparam BR_NONE = 4'b0000;
    localparam BR_JAL  = 4'b0001;
    localparam BR_JALR = 4'b0010;
    localparam BR_BEQ  = 4'b0011;
    localparam BR_BNE  = 4'b0100;
    localparam BR_BLT  = 4'b0101;
    localparam BR_BGE  = 4'b0110;
    localparam BR_BLTU = 4'b0111;
    localparam BR_BGEU = 4'b1000;

    wire [ 6 : 0] opcode = inst[ 6 :  0];
    wire [ 2 : 0] funct3 = inst[14 : 12];
    wire [ 6 : 0] funct7 = inst[31 : 25];

    reg  [ 3 : 0] dmem_access_r;
    reg  [ 0 : 0] rf_we_r;
    reg  [ 0 : 0] alu_src0_sel_r;
    reg  [ 0 : 0] alu_src1_sel_r;
    reg  [ 3 : 0] br_type_r;

    assign rf_ra0 = inst[19 : 15];
    assign rf_ra1 = inst[24 : 20];
    assign rf_wa  = inst[11 :  7];

    assign dmem_access = dmem_access_r;
    assign rf_we = rf_we_r;
    assign alu_src0_sel = alu_src0_sel_r;
    assign alu_src1_sel = alu_src1_sel_r;
    assign br_type = br_type_r;

    always @(*) begin
        alu_op         = ALU_ADD;
        dmem_access_r  = DMEM_NONE;
        imm            = 32'b0;
        rf_we_r        = 1'b0;
        rf_wd_sel      = RF_WD_ZERO;
        alu_src0_sel_r = 1'b0;       // 0: rf_rd0, 1: pc
        alu_src1_sel_r = 1'b0;       // 0: rf_rd1, 1: imm
        br_type_r      = BR_NONE;

        case (opcode)
            OPCODE_R: begin
                rf_we_r        = 1'b1;
                rf_wd_sel      = RF_WD_ALU;
                alu_src0_sel_r = 1'b0;
                alu_src1_sel_r = 1'b0;
                case ({funct7, funct3})
                    10'b0000000_000: alu_op = ALU_ADD;   // add
                    10'b0100000_000: alu_op = ALU_SUB;   // sub
                    10'b0000000_001: alu_op = ALU_SLL;   // sll
                    10'b0000000_010: alu_op = ALU_SLT;   // slt
                    10'b0000000_011: alu_op = ALU_SLTU;  // sltu
                    10'b0000000_100: alu_op = ALU_XOR;   // xor
                    10'b0000000_101: alu_op = ALU_SRL;   // srl
                    10'b0100000_101: alu_op = ALU_SRA;   // sra
                    10'b0000000_110: alu_op = ALU_OR;    // or
                    10'b0000000_111: alu_op = ALU_AND;   // and
                    default: begin
                        rf_we_r = 1'b0;
                        rf_wd_sel = RF_WD_ZERO;
                    end
                endcase
            end

            OPCODE_I: begin
                rf_we_r        = 1'b1;
                rf_wd_sel      = RF_WD_ALU;
                alu_src0_sel_r = 1'b0;
                alu_src1_sel_r = 1'b1;
                imm            = {{20{inst[31]}}, inst[31 : 20]};
                case (funct3)
                    3'b000: alu_op = ALU_ADD;   // addi
                    3'b010: alu_op = ALU_SLT;   // slti
                    3'b011: alu_op = ALU_SLTU;  // sltiu
                    3'b100: alu_op = ALU_XOR;   // xori
                    3'b110: alu_op = ALU_OR;    // ori
                    3'b111: alu_op = ALU_AND;   // andi
                    3'b001: begin               // slli
                        if (funct7 == 7'b0000000) begin
                            alu_op = ALU_SLL;
                            imm = {27'b0, inst[24 : 20]};
                        end
                        else begin
                            rf_we_r = 1'b0;
                            rf_wd_sel = RF_WD_ZERO;
                        end
                    end
                    3'b101: begin
                        imm = {27'b0, inst[24 : 20]};
                        if (funct7 == 7'b0000000)
                            alu_op = ALU_SRL;   // srli
                        else if (funct7 == 7'b0100000)
                            alu_op = ALU_SRA;   // srai
                        else begin
                            rf_we_r = 1'b0;
                            rf_wd_sel = RF_WD_ZERO;
                        end
                    end
                    default: begin
                        rf_we_r = 1'b0;
                        rf_wd_sel = RF_WD_ZERO;
                    end
                endcase
            end

            OPCODE_LUI: begin
                rf_we_r        = 1'b1;
                rf_wd_sel      = RF_WD_ALU; // 从ALU取src1
                imm            = {inst[31 : 12], 12'b0};
                alu_src0_sel_r = 1'b0;
                alu_src1_sel_r = 1'b1;
                alu_op         = ALU_SRC1;
            end

            OPCODE_AUIPC: begin
                rf_we_r        = 1'b1;
                rf_wd_sel      = RF_WD_ALU;
                imm            = {inst[31 : 12], 12'b0};
                alu_src0_sel_r = 1'b1;
                alu_src1_sel_r = 1'b1;
                alu_op         = ALU_ADD;
            end

            OPCODE_LOAD: begin
                rf_we_r        = 1'b1;
                rf_wd_sel      = RF_WD_DMEM; // 从数据存储器中load到寄存器
                imm            = {{20{inst[31]}}, inst[31 : 20]};
                alu_src0_sel_r = 1'b0;
                alu_src1_sel_r = 1'b1;
                alu_op         = ALU_ADD;
                case (funct3)
                    3'b000: dmem_access_r = DMEM_LB;
                    3'b001: dmem_access_r = DMEM_LH;
                    3'b010: dmem_access_r = DMEM_LW;
                    3'b100: dmem_access_r = DMEM_LBU;
                    3'b101: dmem_access_r = DMEM_LHU;
                    default: begin
                        rf_we_r = 1'b0;
                        rf_wd_sel = RF_WD_ZERO;
                        dmem_access_r = DMEM_NONE;
                    end
                endcase
            end

            OPCODE_STORE: begin
                rf_we_r        = 1'b0;
                rf_wd_sel      = RF_WD_ZERO; // store不写回寄存器
                imm            = {{20{inst[31]}}, inst[31 : 25], inst[11 : 7]};
                alu_src0_sel_r = 1'b0;
                alu_src1_sel_r = 1'b1;
                alu_op         = ALU_ADD;
                case (funct3)
                    3'b000: dmem_access_r = DMEM_SB;
                    3'b001: dmem_access_r = DMEM_SH;
                    3'b010: dmem_access_r = DMEM_SW;
                    default: dmem_access_r = DMEM_NONE;
                endcase
            end

            OPCODE_BRANCH: begin
                imm       = {{19{inst[31]}}, inst[31], inst[7], inst[30 : 25], inst[11 : 8], 1'b0};
                rf_we_r   = 1'b0;
                rf_wd_sel = RF_WD_ZERO;
                case (funct3)
                    3'b000: br_type_r = BR_BEQ;
                    3'b001: br_type_r = BR_BNE;
                    3'b100: br_type_r = BR_BLT;
                    3'b101: br_type_r = BR_BGE;
                    3'b110: br_type_r = BR_BLTU;
                    3'b111: br_type_r = BR_BGEU;
                    // br_type默认为BR_NONE
                    default: br_type_r = BR_NONE;
                endcase
            end

            OPCODE_JAL: begin
                rf_we_r        = 1'b1;
                rf_wd_sel      = RF_WD_PC4;
                imm            = {{11{inst[31]}}, inst[31], inst[19 : 12], inst[20], inst[30 : 21], 1'b0};
                br_type_r      = BR_JAL;
            end

            OPCODE_JALR: begin
                if (funct3 == 3'b000) begin
                    rf_we_r        = 1'b1;
                    rf_wd_sel      = RF_WD_PC4;
                    imm            = {{20{inst[31]}}, inst[31 : 20]};
                    alu_src0_sel_r = 1'b0;
                    alu_src1_sel_r = 1'b1;
                    alu_op         = ALU_ADD;
                    br_type_r      = BR_JALR;
                end
            end

            default: begin
                alu_op         = ALU_ADD;
                dmem_access_r  = DMEM_NONE;
                imm            = 32'b0;
                rf_we_r        = 1'b0;
                rf_wd_sel      = RF_WD_ZERO;
                alu_src0_sel_r = 1'b0;
                alu_src1_sel_r = 1'b0;
                br_type_r      = BR_NONE;
            end
        endcase
    end

endmodule
