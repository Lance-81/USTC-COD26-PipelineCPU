module SLU (
    input                   [31 : 0]                addr,
    input                   [ 3 : 0]                dmem_access,

    input                   [31 : 0]                rd_in,
    input                   [31 : 0]                wd_in,

    output      reg         [31 : 0]                rd_out,
    output      reg         [31 : 0]                wd_out
);

    localparam DMEM_NONE = 4'b0000;
    localparam DMEM_LB   = 4'b0001;
    localparam DMEM_LH   = 4'b0010;
    localparam DMEM_LW   = 4'b0011;
    localparam DMEM_LBU  = 4'b0100;
    localparam DMEM_LHU  = 4'b0101;
    localparam DMEM_SB   = 4'b1001;
    localparam DMEM_SH   = 4'b1010;
    localparam DMEM_SW   = 4'b1011;

    reg [ 7 : 0] byte_data;
    reg [15 : 0] half_data;

    // 数据存储器按字(word)访存，1 word = 4 byte
    // 地址精确到byte
    // 地址最低两位addr[1:0]就表示这个地址在当前4字节word里的偏移量
    always @(*) begin
        // 默认值
        byte_data = 8'b0;
        half_data = 16'b0;

        // 取byte_data
        case (addr[1 : 0])
            2'b00: byte_data = rd_in[ 7 :  0];
            2'b01: byte_data = rd_in[15 :  8];
            2'b10: byte_data = rd_in[23 : 16];
            2'b11: byte_data = rd_in[31 : 24];
            default: byte_data = 8'b0;
        endcase
        
        // 取half_data
        case (addr[1])
            1'b0: half_data = rd_in[15 :  0];
            1'b1: half_data = rd_in[31 : 16];
            default: half_data = 16'b0;
        endcase
    end

    always @(*) begin
        // 默认不处理直接输出
        rd_out = rd_in;
        wd_out = wd_in;

        case (dmem_access)
            DMEM_LB: // SEXT
                rd_out = {{24{byte_data[7]}}, byte_data};
            DMEM_LH:
                // addr[0] == 1'b0: 合法半字访问，做SEXT
                // addr[0] == 1'b1: 不合法半字访问，不做处理直接输出
                rd_out = (addr[0] == 1'b0) ? {{16{half_data[15]}}, half_data} : rd_in;
            DMEM_LW:
                rd_out = rd_in;
            DMEM_LBU: // ZEXT
                rd_out = {24'b0, byte_data};
            DMEM_LHU:
                rd_out = (addr[0] == 1'b0) ? {16'b0, half_data} : rd_in;
            DMEM_SB: begin
                case (addr[1 : 0])
                    // 只写对应的字节，不破坏其他字节
                    2'b00: wd_out = {rd_in[31 :  8], wd_in[ 7 : 0]};
                    2'b01: wd_out = {rd_in[31 : 16], wd_in[ 7 : 0], rd_in[ 7 : 0]};
                    2'b10: wd_out = {rd_in[31 : 24], wd_in[ 7 : 0], rd_in[15 : 0]};
                    2'b11: wd_out = {wd_in[ 7 : 0], rd_in[23 : 0]};
                    default: wd_out = rd_in;
                endcase
            end
            DMEM_SH: begin
                case (addr[1 : 0])
                    // 只写对应的半字，不破坏其他半字
                    2'b00: wd_out = {rd_in[31 : 16], wd_in[15 : 0]};
                    2'b10: wd_out = {wd_in[15 : 0], rd_in[15 : 0]};
                    default: wd_out = rd_in;
                endcase
            end
            DMEM_SW:
                // 整个字store，无需处理
                wd_out = wd_in;
            DMEM_NONE: begin
                rd_out = rd_in;
                wd_out = wd_in;
            end
            default: begin
                rd_out = rd_in;
                wd_out = wd_in;
            end
        endcase
    end

endmodule
