`define ADD                 5'B00000
`define SUB                 5'B00010
`define SLT                 5'B00100
`define SLTU                5'B00101
`define AND                 5'B01001
`define OR                  5'B01010
`define XOR                 5'B01011
`define SLL                 5'B01110
`define SRL                 5'B01111
`define SRA                 5'B10000
`define SRC0                5'B10001
`define SRC1                5'B10010

module ALU (
    input                   [31 : 0]            alu_src0,
    input                   [31 : 0]            alu_src1,
    input                   [ 4 : 0]            alu_op,

    output      reg         [31 : 0]            alu_res
);
    always @(*) begin
        case(alu_op)
            `ADD  :
                // 加法
                alu_res = alu_src0 + alu_src1;
            `SUB  :
                // 减法
                alu_res = alu_src0 - alu_src1;
            `SLT  :
                // 有符号比较，小于时结果为1，否则为0
                alu_res = ($signed(alu_src0) < $signed(alu_src1)) ? 32'd1 : 32'd0;
            `SLTU :
                // 无符号比较，小于时结果为1，否则为0
                alu_res = (alu_src0 < alu_src1) ? 32'd1 : 32'd0;
            `AND  :
                // 按位与
                alu_res = alu_src0 & alu_src1;
            `OR   :
                // 按位或
                alu_res = alu_src0 | alu_src1;
            `XOR  :
                // 按位异或
                alu_res = alu_src0 ^ alu_src1;
            `SLL  :
                // 逻辑左移，移位位数取alu_src1低5位
                alu_res = alu_src0 << alu_src1[4:0];
            `SRL  :
                // 逻辑右移，移位位数取alu_src1低5位
                alu_res = alu_src0 >> alu_src1[4:0];
            `SRA  :
                // 算术右移，移位位数取alu_src1低5位
                alu_res = $signed(alu_src0) >>> alu_src1[4:0];
            `SRC0 :
                // 直接输出源操作数0
                alu_res = alu_src0;
            `SRC1 :
                // 直接输出源操作数1
                alu_res = alu_src1;
            default :
                // 操作码未定义时输出0
                alu_res = 32'H0;
        endcase
    end
endmodule
