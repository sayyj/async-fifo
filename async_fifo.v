module async_fifo #(parameter DATA_WIDTH = 8, ADDR_WIDTH = 4) (
    input                   wclk, wrst_n, winc,
    input  [DATA_WIDTH-1:0] wdata,
    output                  wfull,
    input                   rclk, rrst_n, rinc,
    output [DATA_WIDTH-1:0] rdata,
    output                  rempty
);
    wire [ADDR_WIDTH-1:0] waddr, raddr;
    wire [ADDR_WIDTH:0]   wptr, rptr, wq2_rptr, rq2_wptr;

    sync_2ff #(ADDR_WIDTH+1) sync_r2w (
        .clk(wclk), .rst_n(wrst_n), .d(rptr), .q(wq2_rptr));

    sync_2ff #(ADDR_WIDTH+1) sync_w2r (
        .clk(rclk), .rst_n(rrst_n), .d(wptr), .q(rq2_wptr));

    fifo_mem #(DATA_WIDTH, ADDR_WIDTH) mem_u (
        .wclk(wclk), .wen(winc), .full(wfull),
        .waddr(waddr), .raddr(raddr), .wdata(wdata), .rdata(rdata));

    wptr_full #(ADDR_WIDTH) wptr_u (
        .wclk(wclk), .wrst_n(wrst_n), .winc(winc),
        .wq2_rptr(wq2_rptr), .wfull(wfull), .waddr(waddr), .wptr(wptr));

    rptr_empty #(ADDR_WIDTH) rptr_u (
        .rclk(rclk), .rrst_n(rrst_n), .rinc(rinc),
        .rq2_wptr(rq2_wptr), .rempty(rempty), .raddr(raddr), .rptr(rptr));
endmodule
