module async_fifo_demo_tb;

reg        wclk = 0, rclk = 0;
reg        wrst_n = 0, rrst_n = 0;
reg        winc = 0, rinc = 0;
reg  [7:0] wdata = 0;
wire       wfull, rempty;
wire [7:0] rdata;

async_fifo DUT (.wclk(wclk), .wrst_n(wrst_n), .winc(winc), .wdata(wdata), .wfull(wfull),
                .rclk(rclk), .rrst_n(rrst_n), .rinc(rinc), .rdata(rdata), .rempty(rempty));

always #5 wclk = ~wclk;     // 10 ns write clock
always #8 rclk = ~rclk;     // 16 ns read clock

integer k;

initial begin
    $dumpfile("fifo_demo.vcd");
    $dumpvars(0, async_fifo_demo_tb);

    #43; wrst_n = 1; rrst_n = 1;
    repeat (3) @(posedge wclk);

    // 1) write 6 words one per cycle
    for (k = 0; k < 6; k = k + 1) begin
        @(posedge wclk); #1; winc = 1; wdata = 8'hA1 + k;
    end
    @(posedge wclk); #1; winc = 0;
    repeat (5) @(posedge rclk);

    // 2) read them back
    for (k = 0; k < 6; k = k + 1) begin
        @(posedge rclk); #1; rinc = 1;
    end
    @(posedge rclk); #1; rinc = 0;
    repeat (3) @(posedge rclk);

    // 3) fill the FIFO: 18 write attempts, only 16 are accepted
    for (k = 0; k < 18; k = k + 1) begin
        @(posedge wclk); #1; winc = 1; wdata = 8'hC0 + k;
    end
    @(posedge wclk); #1; winc = 0;
    repeat (3) @(posedge rclk);

    // 4) drain the FIFO: 18 read attempts, only 16 words come out
    for (k = 0; k < 18; k = k + 1) begin
        @(posedge rclk); #1; rinc = 1;
    end
    @(posedge rclk); #1; rinc = 0;
    repeat (4) @(posedge rclk);

    $display("demo done at %0t", $time);
    $finish;
end

always @(posedge wclk) if (winc && !wfull) $display("%0t WRITE %h", $time, wdata);
always @(posedge rclk) if (rinc && !rempty) $display("%0t READ  %h", $time, rdata);
endmodule
