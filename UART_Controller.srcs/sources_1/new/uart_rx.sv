`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01.01.2027 02:59:27
// Design Name: 
// Module Name: uart_rx
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module uart_rx #(
    parameter int CLK_FREQ = 100_000_000,
    parameter int BAUD_RATE = 9600
)(
    input logic clk,
    input logic rst,
    input logic rx,
    output logic [7:0] data_out,
    output logic busy,
    output logic done,
    output logic framing_error
);

    localparam int CLKS_PER_BIT = (CLK_FREQ + BAUD_RATE/2) / BAUD_RATE;
    localparam int HALF_BIT = CLKS_PER_BIT / 2;
    localparam int COUNT_WIDTH = (CLKS_PER_BIT > 1) ? $clog2(CLKS_PER_BIT) : 1;

    logic [COUNT_WIDTH-1:0] clk_count;
    logic [2:0] bit_index;
    logic [7:0] data_reg;

    (* ASYNC_REG = "TRUE" *) logic rx_meta, rx_sync;

    always_ff @(posedge clk) begin
        if (rst) begin
            rx_meta <= 1'b1;
            rx_sync <= 1'b1;
        end
        else begin
            rx_meta <= rx;
            rx_sync <= rx_meta;
        end
    end

    // States
    typedef enum logic [1:0] {
        IDLE,
        START_BIT,
        DATA_BITS,
        STOP_BIT
    } state_t;

    state_t state;

    always_ff @(posedge clk) begin
        if (rst) begin
            state <= IDLE;
            clk_count <= '0;
            bit_index <= '0;
            data_reg <= '0;
            data_out <= '0;
            busy <= 1'b0;
            done <= 1'b0;
            framing_error <= 1'b0;
        end
        else begin
            done <= 1'b0;
            framing_error <= 1'b0;

            case (state)
                IDLE: begin
                    busy <= 1'b0;
                    clk_count <= '0;
                    bit_index <= '0;

                    if (rx_sync == 1'b0) begin
                        busy <= 1'b1;
                        state <= START_BIT;
                    end
                end

                START_BIT: begin
                    if (clk_count == HALF_BIT - 1) begin
                        clk_count <= '0;

                        if (rx_sync == 1'b0) begin
                            state <= DATA_BITS;
                        end
                        else begin
                            busy <= 1'b0;
                            state <= IDLE;
                        end
                    end
                    else begin
                        clk_count <= clk_count + 1'b1;
                    end
                end

                DATA_BITS: begin
                    if (clk_count == CLKS_PER_BIT - 1) begin
                        clk_count <= '0;
                        data_reg[bit_index] <= rx_sync;

                        if (bit_index == 3'd7) begin
                            state <= STOP_BIT;
                        end
                        else begin
                            bit_index <= bit_index + 1'b1;
                        end
                    end
                    else begin
                        clk_count <= clk_count + 1'b1;
                    end
                end

                STOP_BIT: begin
                    if (clk_count == CLKS_PER_BIT - 1) begin
                        busy <= 1'b0;
                        state <= IDLE;

                        if (rx_sync == 1'b1) begin
                            data_out <= data_reg;
                            done <= 1'b1;
                        end
                        else begin
                            framing_error <= 1'b1;
                        end
                    end
                    else begin
                        clk_count <= clk_count + 1'b1;
                    end
                end
            endcase
        end     
    end
endmodule
