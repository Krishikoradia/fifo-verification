`timescale 1ns/1ps

module fifo_tb;

    // Testbench signals - these connect to the FIFO's ports
    reg clk;
    reg rst;
    reg wr_en;
    reg [7:0] wr_data;
    reg rd_en;
    wire [7:0] rd_data;
    wire full;
    wire empty;

    integer errors = 0;
    integer i;

    // Instantiate the actual FIFO design (the thing we're testing)
    fifo #(
        .DATA_WIDTH(8),
        .DEPTH(8)
    ) dut (
        .clk(clk),
        .rst(rst),
        .wr_en(wr_en),
        .wr_data(wr_data),
        .rd_en(rd_en),
        .rd_data(rd_data),
        .full(full),
        .empty(empty)
    );

    // Clock generator: toggle every 5ns -> 10ns period
    always #5 clk = ~clk;

    initial begin
        $dumpfile("sim/fifo_wave.vcd");
        $dumpvars(0, fifo_tb);

        // Initialize everything to a known state
        clk = 0;
        rst = 1;
        wr_en = 0;
        rd_en = 0;
        wr_data = 0;

        // Hold reset for a couple clock cycles
        #12;
        rst = 0;

        // Test 1: FIFO should be empty right after reset
        #1;
        if (empty !== 1'b1) begin
            $display("FAIL: FIFO should be empty after reset");
            errors = errors + 1;
        end else begin
            $display("PASS: FIFO is empty after reset");
        end

        // Test 2: Write one byte, then read it back
        @(posedge clk);
        wr_en = 1;
        wr_data = 8'hA5;
        @(posedge clk);
        wr_en = 0;

        @(posedge clk);
        rd_en = 1;
        @(posedge clk);
        rd_en = 0;

        #1;
        if (rd_data !== 8'hA5) begin
            $display("FAIL: Expected rd_data = 0xA5, got 0x%0h", rd_data);
            errors = errors + 1;
        end else begin
            $display("PASS: Read back correct value 0xA5");
        end

        // Test 3: Fill the FIFO completely (depth = 8)
        for (i = 0; i < 8; i = i + 1) begin
            @(posedge clk);
            wr_en = 1;
            wr_data = i;
            @(negedge clk);
        end
        wr_en = 0;

        #1;
        if (full !== 1'b1) begin
            $display("FAIL: FIFO should be full after 8 writes");
            errors = errors + 1;
        end else begin
            $display("PASS: FIFO correctly reports full after 8 writes");
        end

        // Test 4: Try to write ONE MORE time while full (should be ignored)
        @(posedge clk);
        wr_en = 1;
        wr_data = 8'hFF;
        @(posedge clk);
        wr_en = 0;

        // Test 5: Drain the FIFO completely, checking FIFO ordering
        for (i = 0; i < 8; i = i + 1) begin
            @(posedge clk);
            rd_en = 1;
            @(negedge clk);
            if (rd_data !== i) begin
                $display("FAIL: Expected rd_data = %0d, got %0d", i, rd_data);
                errors = errors + 1;
            end else begin
                $display("PASS: Correctly read back %0d in order", i);
            end
        end
        rd_en = 0;

        #1;
        if (empty !== 1'b1) begin
            $display("FAIL: FIFO should be empty after draining all 8 entries");
            errors = errors + 1;
        end else begin
            $display("PASS: FIFO correctly reports empty after full drain");
        end

        // Final report
        #10;
        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TEST(S) FAILED", errors);

        $finish;
    end

endmodule
