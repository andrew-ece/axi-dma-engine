module fifo 
# (parameter DATA_WIDTH = 32, parameter DEPTH = 8) 
(input clk, aresetn, push, pop, input [DATA_WIDTH-1:0] in_data, output [DATA_WIDTH-1:0] out_data, output full, empty);

    logic [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    localparam PTR_WIDTH = (DEPTH > 1) ? $clog2(DEPTH) : 1;
    logic [PTR_WIDTH-1:0] write_ptr, read_ptr;

    localparam COUNT_WIDTH = $clog2(DEPTH + 1);
    logic [COUNT_WIDTH-1:0] counter;

    function [PTR_WIDTH-1:0] next_ptr;
        input [PTR_WIDTH-1:0] ptr;
        begin
            if (ptr == DEPTH - 1)
                next_ptr = 0;
            else
                next_ptr = ptr + 1;
        end
    endfunction

    assign full = (counter == DEPTH);
    assign empty = (counter == 0);

    logic push_execute, pop_execute;
    assign push_execute = !full && push;
    assign pop_execute = !empty && pop;

    assign out_data = mem[read_ptr];

    always_ff @(posedge clk) begin
        if(!aresetn) begin
            counter <= 0;
            write_ptr <= 0;
            read_ptr <= 0;
        end
        else begin
            case ({push_execute, pop_execute})
                2'b01: begin
                    read_ptr <= next_ptr(read_ptr);
                    counter <= counter - 1;
                end
                2'b10: begin
                    mem[write_ptr] <= in_data;
                    write_ptr <= next_ptr(write_ptr);
                    counter <= counter + 1;
                end
                2'b11: begin
                    mem[write_ptr] <= in_data;
                    read_ptr <= next_ptr(read_ptr);
                    write_ptr <= next_ptr(write_ptr);
                end
            endcase
        end
    end

endmodule
