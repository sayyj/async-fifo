module async_fifo_tb;

reg        wclk = 0, rclk = 0;
reg        wrst_n = 0, rrst_n = 0;
reg        winc = 0, rinc = 0;
reg  [7:0] wdata = 0;
wire       wfull, rempty;
wire [7:0] rdata;

async_fifo DUT (.wclk(wclk), .wrst_n(wrst_n), .winc(winc), .wdata(wdata), .wfull(wfull),
                .rclk(rclk), .rrst_n(rrst_n), .rinc(rinc), .rdata(rdata), .rempty(rempty));

// two unrelated clocks: 10 ns and 14 ns periods
always #5 wclk = ~wclk;
always #7 rclk = ~rclk;

// scoreboard
reg [7:0] exp_mem [0:65535];
integer wr_cnt, rd_cnt, errors;
integer w_prob, r_prob;        // chance (out of 100) that winc / rinc is 1
integer saw_full, saw_empty;

// monitor: record every accepted write
always @(posedge wclk) begin
    if (wrst_n && winc && !wfull) begin
        exp_mem[wr_cnt] = wdata;
        wr_cnt = wr_cnt + 1;
    end
    if (wrst_n && wfull) saw_full = saw_full + 1;
end

// monitor: compare every accepted read with what was written
always @(posedge rclk) begin
    if (rrst_n && rinc && !rempty) begin
        if (rdata !== exp_mem[rd_cnt]) begin
            errors = errors + 1;
            $display("MISMATCH #%0d: read %h, expected %h", rd_cnt, rdata, exp_mem[rd_cnt]);
        end
        rd_cnt = rd_cnt + 1;
    end
    if (rrst_n && rempty) saw_empty = saw_empty + 1;
end

// random stimulus, controlled by w_prob / r_prob
task writer_run;
    input integer n;            // number of accepted writes to reach
    begin
        while (wr_cnt < n) begin
            @(posedge wclk); #1;
            winc  = (($random & 32'h7FFFFFFF) % 100) < w_prob;
            wdata = $random;
        end
        @(posedge wclk); #1; winc = 0;
    end
endtask

initial begin : reader_proc
    forever begin
        @(posedge rclk); #1;
        rinc = (($random & 32'h7FFFFFFF) % 100) < r_prob;
    end
end

integer k;

initial begin
    wr_cnt = 0; rd_cnt = 0; errors = 0;
    saw_full = 0; saw_empty = 0;
    w_prob = 0; r_prob = 0;

    // ---- reset ----
    #43; wrst_n = 1; rrst_n = 1;
    repeat (4) @(posedge wclk);
    if (rempty !== 1'b1 || wfull !== 1'b0) begin
        errors = errors + 1; $display("FAIL: wrong flags after reset");
    end else $display("PASS: after reset empty=1, full=0");

    // ---- test 1: fill completely, keep pushing when full ----
    for (k = 0; k < 20; k = k + 1) begin
        @(posedge wclk); #1; winc = 1; wdata = k + 8'hA0;
    end
    @(posedge wclk); #1; winc = 0;
    if (wfull !== 1'b1 || wr_cnt != 16) begin
        errors = errors + 1; $display("FAIL: full test, wr_cnt=%0d wfull=%b", wr_cnt, wfull);
    end else $display("PASS: FIFO full after 16 writes, extra writes ignored");

    // ---- test 2: drain completely, keep reading when empty ----
    repeat (3) @(posedge rclk);
    r_prob = 100;                 // read on every cycle, even when empty
    repeat (25) @(posedge rclk);
    r_prob = 0;
    @(posedge rclk); #1;
    repeat (4) @(posedge wclk);
    if (rempty !== 1'b1 || rd_cnt != 16 || wfull !== 1'b0) begin
        errors = errors + 1; $display("FAIL: drain test, rd_cnt=%0d rempty=%b wfull=%b", rd_cnt, rempty, wfull);
    end else $display("PASS: FIFO empty after 16 reads, full flag cleared");

    // ---- test 3: random traffic, writer faster then reader faster ----
    saw_full = 0; saw_empty = 0;
    w_prob = 80; r_prob = 20;
    writer_run(1016);
    w_prob = 20; r_prob = 80;
    writer_run(2016);
    w_prob = 0;
    repeat (200) @(posedge rclk);
    r_prob = 0;
    @(posedge rclk);

    $display("random phase: full seen %0d cycles, empty seen %0d cycles", saw_full, saw_empty);
    if (rd_cnt != wr_cnt) begin
        errors = errors + 1; $display("FAIL: wrote %0d but read %0d", wr_cnt, rd_cnt);
    end
    $display("words written = %0d, words read = %0d, errors = %0d", wr_cnt, rd_cnt, errors);
    if (errors == 0) $display("ALL TESTS PASSED");
    else             $display("SOME TESTS FAILED");
    $finish;
end

// watchdog: stop if the FIFO ever gets stuck
initial begin
    #2000000;
    $display("TIMEOUT: testbench stuck, wr_cnt=%0d rd_cnt=%0d", wr_cnt, rd_cnt);
    $display("SOME TESTS FAILED");
    $finish;
end

endmodule
