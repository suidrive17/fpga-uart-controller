`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 29.12.2026 15:17:22
// Design Name: 
// Module Name: uart_tx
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

module uart_tx #(
    parameter int CLK_FREQ = 100_000_000,
    parameter int BAUD_RATE = 9600
)(
    input logic clk,
    input logic rst,
    input logic start,
    input logic [7:0] data_in,
    output logic tx,
    output logic busy,
    output logic done
);

    localparam int CLKS_PER_BIT = (CLK_FREQ + BAUD_RATE/2) / BAUD_RATE;

    logic [$clog2(CLKS_PER_BIT)-1:0] clk_count;
    logic [2:0] bit_index;
    logic [7:0] data_reg;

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
            start <= 1'b0;
            data_in <= '0;
            tx <= 1'b1;     // UART must be idle high
            busy <= 1'b0;
            done <= 1'b0;
        end
    end

endmodule
