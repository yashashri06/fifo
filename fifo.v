module fifo (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       wr_en,
    input  wire       rd_en,
    input  wire [7:0] data_in,
    output reg  [7:0] data_out,
    output wire       full,
    output wire       empty
);

    // 16x8 FIFO Memory
    reg [7:0] mem [0:15];

    // 5-bit pointers: MSB tracks wrap-around, lower 4 bits index the 16 memory locations
    reg [4:0] wr_ptr;
    reg [4:0] rd_ptr;

    // Status Flags
    assign empty = (wr_ptr == rd_ptr);
    assign full  = (wr_ptr[4] != rd_ptr[4]) && (wr_ptr[3:0] == rd_ptr[3:0]);

    // Synchronous Write Logic
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            wr_ptr <= 5'd0;
        end else if (wr_en && !full) begin
            mem[wr_ptr[3:0]] <= data_in;
            wr_ptr           <= wr_ptr + 1'b1;
        end
    end

    // Synchronous Read Logic
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rd_ptr   <= 5'd0;
            data_out <= 8'd0;
        end else if (rd_en && !empty) begin
            data_out <= mem[rd_ptr[3:0]];
            rd_ptr   <= rd_ptr + 1'b1;
        end
    end

endmodule
