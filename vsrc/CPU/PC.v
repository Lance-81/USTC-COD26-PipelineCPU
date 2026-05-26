module PC (
    input                   [ 0 : 0]            clk,
    input                   [ 0 : 0]            rst,
    input                   [ 0 : 0]            en,
    input                   [ 0 : 0]            stall,
    input                   [ 0 : 0]            flush,
    input                   [31 : 0]            npc,

    output      reg         [31 : 0]            pc
);
always @(posedge clk) begin
    if (rst)
        pc <= 32'h00400000; // RV32I指令集，PC复位值为0x00400000
    else if (en) begin
        // Lab6新增：PC在流水线里也相当于段间寄存器。
        // flush来自控制冒险，此时npc已经是修正后的跳转目标，所以优先写入npc。
        if (flush)
            pc <= npc;
        // Load-Use冒险时停驻PC，避免IF段继续取下一条指令。
        else if (!stall)
            pc <= npc; // npc: next pc
    end
end
endmodule
