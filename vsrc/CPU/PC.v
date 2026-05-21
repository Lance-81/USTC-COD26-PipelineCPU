module PC (
    input                   [ 0 : 0]            clk,
    input                   [ 0 : 0]            rst,
    input                   [ 0 : 0]            en,
    input                   [31 : 0]            npc,

    output      reg         [31 : 0]            pc
);
always @(posedge clk) begin
    if (rst)
        pc <= 32'h00400000; // RV32I指令集，PC复位值为0x00400000
    else if (en) // 写使能有效时更新pc为npc
        pc <= npc; // npc: next pc
end
endmodule