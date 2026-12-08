module fifo_mem #(parameter DATA_WIDTH = 8, ADDR_WIDTH = 4) (
    input                   wclk,
    input                   wen,
    input                   full,
    input  [ADDR_WIDTH-1:0] waddr,
    input  [ADDR_WIDTH-1:0] raddr,
    input  [DATA_WIDTH-1:0] wdata,
    output [DATA_WIDTH-1:0] rdata
);
    reg [DATA_WIDTH-1:0] mem [0:(1<<ADDR_WIDTH)-1];

    assign rdata = mem[raddr];

    always @(posedge wclk) begin
        if (wen && !full)
            mem[waddr] <= wdata;
    end
endmodule

