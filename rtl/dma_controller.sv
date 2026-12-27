module dma_controller #(
    paramter ADDR_WIDTH = 32,
    paramter DATA_WIDTH = 32
) (
    input logic clk;
    input logic aresetn;

    input logic [DATA_WIDTH-1:0] src_addr,
    input logic [DATA_WIDTH-1:0] dst_addr,
    input logic [DATA_WIDTH-1:0] length,
    input logic start,
    input logic finished_transfer,

    output logic busy,
    output logic done,
    output logic error,

    output logic [DATA_WIDTH-1:0] captured_src_addr,
    output logic [DATA_WIDTH-1:0] captured_dst_addr,
    output logic [DATA_WIDTH-1:0] captured_length,
    output logic start_transfer

);

    always_ff @(posedge clk) begin
        if (resetn) begin
            busy <= 0;
            done <= 0;
            captured_src_addr <= '0;
            captured_dst_addr <= '0;
            captured_length <= '0;
        end
        else if (start && !busy && !error) begin
            busy <= 1;
            captured_src_addr <= src_addr;
            captured_dst_addr <= dst_addr;
            captured_length <= length;
        end

    end

    always_ff @(posedge clk) begin
        if ()



    end







endmodule