module fifo #(
    parameter DATA_WIDTH = 8,
    parameter DEPTH      = 8       // number of storage slots
)(
    input  wire                      clk,
    input  wire                      rst,
    input  wire                      wr_en,
    input  wire [DATA_WIDTH-1:0]     wr_data,
    input  wire                      rd_en,
    output reg  [DATA_WIDTH-1:0]     rd_data,
    output wire                      full,
    output wire                      empty
);

    localparam PTR_WIDTH = $clog2(DEPTH);

    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];
    reg [PTR_WIDTH-1:0]  wr_ptr;
    reg [PTR_WIDTH-1:0]  rd_ptr;
    reg [PTR_WIDTH:0]    count;   // one extra bit to count up to DEPTH itself

    assign full  = (count == DEPTH);
    assign empty = (count == 0);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            wr_ptr <= 0;
            rd_ptr <= 0;
            count  <= 0;
            rd_data <= 0;
        end else begin
            // Write
            if (wr_en && !full) begin
                mem[wr_ptr] <= wr_data;
                wr_ptr      <= wr_ptr + 1;
            end

            // Read
            if (rd_en && !empty) begin
                rd_data <= mem[rd_ptr];
                rd_ptr  <= rd_ptr + 1;
            end

            // Update count based on whether we wrote, read, both, or neither
            case ({wr_en && !full, rd_en && !empty})
                2'b10:   count <= count + 1;  // write only
                2'b01:   count <= count - 1;  // read only
                default: count <= count;       // both or neither -> no net change
            endcase
        end
    end

endmodule
