module axi_read_engine #(
    parameter CTRL_ADDR_WIDTH = 5, parameter CTRL_DATA_WIDTH = 32, 
    parameter MEM_ADDR_WIDTH = 32, parameter MEM_DATA_WIDTH = 32)
(
    input logic clk, aresetn,
    input logic start, // One cycle pulse, accepted only when IDLE
    input logic fifo_full,

    input logic [MEM_ADDR_WIDTH-1:0] src_addr_reg, 
    input logic [CTRL_DATA_WIDTH-1:0] length, 

    output logic fifo_push,

    output logic busy,
    output logic read_done, read_error, // Mutually exclusive sticky flags. Only cleared on reset or a new read operation

    output logic [MEM_ADDR_WIDTH-1:0] m_axi_araddr,
    output logic [7:0] m_axi_arlen,
    output logic [2:0] m_axi_arsize,
    output logic [1:0] m_axi_arburst,
    output logic m_axi_arvalid,
    input logic m_axi_arready,

    input logic [MEM_DATA_WIDTH-1:0] m_axi_rdata,
    input logic [1:0] m_axi_rresp,
    input logic m_axi_rlast,
    input logic m_axi_rvalid,
    output logic m_axi_rready

    );
    
    typedef enum logic [1:0] {
        IDLE,
        SEND_AR,
        WAIT_R
    } state_t;

    localparam logic [1:0] OKAY = 2'b00;
    localparam logic [1:0] EXOKAY = 2'b01;
    localparam logic [1:0] SLVERR = 2'b10;  
    localparam logic [1:0] DECERR = 2'b11;

    state_t current_state, next_state;

    logic [MEM_ADDR_WIDTH-1:0] current_address;
    logic [CTRL_DATA_WIDTH-1:0] remaining_bytes;

    logic ar_handshake, r_handshake;
    assign ar_handshake = m_axi_arvalid && m_axi_arready;
    assign r_handshake = m_axi_rvalid && m_axi_rready;

    always_comb begin
        next_state = current_state;

        case (current_state)
            IDLE:
                if (start)
                    next_state = SEND_AR;
            SEND_AR:
                if (ar_handshake)
                    next_state = WAIT_R;
            WAIT_R:
                if (r_handshake) begin
                    if (m_axi_rresp != OKAY || remaining_bytes == MEM_DATA_WIDTH/8)
                        next_state = IDLE;
                    else
                        next_state = SEND_AR;
                end
            default:
                next_state = IDLE;
        endcase
    end

    always_ff @(posedge clk) begin
        if (!aresetn) begin
            current_state <= IDLE;
        end
        else
            current_state <= next_state;
    end

    always_ff @(posedge clk) begin
        if (!aresetn) begin
            // Reset datapath registers
            current_address <= 0;
            remaining_bytes <= 0;
            read_error <= 0;
            read_done <= 0;
        end
        else begin
            if (current_state == IDLE && start) begin
                read_error <= 0;
                read_done <= 0;

                current_address <= src_addr_reg;
                remaining_bytes <= length;
            end
            else if (r_handshake) begin
                if (m_axi_rresp != OKAY) begin
                    read_error <= 1;
                end
                else begin
                    current_address <= current_address + MEM_DATA_WIDTH/8;
                    remaining_bytes <= remaining_bytes - MEM_DATA_WIDTH/8;
                    if (remaining_bytes == MEM_DATA_WIDTH/8)
                        read_done <= 1;
                end
            end
        end
    end

    assign busy = current_state == SEND_AR || current_state == WAIT_R;
    assign fifo_push = r_handshake && m_axi_rresp == OKAY;
    assign m_axi_arvalid = (current_state == SEND_AR);
    assign m_axi_rready = (current_state == WAIT_R && !fifo_full);
    assign m_axi_araddr = current_address;

endmodule