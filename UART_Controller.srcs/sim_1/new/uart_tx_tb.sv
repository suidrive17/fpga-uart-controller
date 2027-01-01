`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 30.12.2026 19:26:42
// Design Name: 
// Module Name: uart_tx_tb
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


module uart_tx_tb();

    localparam int CLK_FREQ = 100_000_000;
    localparam int BAUD_RATE = 9600;

    localparam int CLKS_PER_BIT = (CLK_FREQ + BAUD_RATE/2) / BAUD_RATE;

    // Input signals
    logic clk;
    logic rst;
    logic start;
    logic [7:0] data_in;

    // Output signals
    logic tx;
    logic busy;
    logic done;

    // Instantiate DUT
    uart_tx #(.CLK_FREQ(CLK_FREQ), .BAUD_RATE(BAUD_RATE)) dut(
        .clk(clk),
        .rst(rst),
        .start(start),
        .data_in(data_in),
        .tx(tx),
        .busy(busy),
        .done(done)
    );

    // Clock generator
    initial clk = 1'b0;
    always #5 clk = ~clk;

    task send_byte(input logic [7:0] data);
        @(negedge clk);
        data_in = data;
        start = 1'b1;

        @(negedge clk);
        start = 1'b0;
    endtask

    task check_bit(input logic expected_bit);
        if (tx !== expected_bit) begin
            $error("TX = %b, Expected = %b", tx, expected_bit);
        end
        else begin
            $display("PASS: TX = %b", tx);
        end
    endtask

    task check_frame(input logic [7:0] expected_data);
        // Check start bit
        repeat (CLKS_PER_BIT / 2) @(negedge clk);   // Check value in a middle (count CLKS_PER_BIT / 2 falling edges)
        check_bit(1'b0);

        // Check 8 data bits
        for (int i = 0; i < 8; i++) begin
            repeat (CLKS_PER_BIT) @(negedge clk);
            check_bit(expected_data[i]);
        end

        // Check stop bit
        repeat (CLKS_PER_BIT) @(negedge clk);
        check_bit(1'b1);
    endtask

    task test_byte(input logic [7:0] data);
        $display("Testing byte: %h", data);
        
        send_byte(data);
        check_frame(data);

        // Wait until stop bit finishes
        repeat (CLKS_PER_BIT - CLKS_PER_BIT / 2)
            @(negedge clk);

        if (busy !== 1'b0 || done !== 1'b1)
            $error("Transmission failed: Data = %h", data);

        @(negedge clk);

        if (done !== 1'b0)
            $error("Done pulse failed: Data = %h", data); 
    endtask

    task test_exact_timing(input logic [7:0] data);
        logic [9:0] expected_frame;

        expected_frame = {1'b1, data, 1'b0};

        send_byte(data);

        for (int i = 0; i < 10; i++) begin
            for (int j = 0; j < CLKS_PER_BIT; j++) begin
                if (tx !== expected_frame[i] || busy !== 1'b1 || done !== 1'b0)
                    $fatal(1, "Timing failed: Bit %0d, Cycle %0d", i, j);
                @(negedge clk);
            end
        end

        if (busy !== 1'b0 || done !== 1'b1)
            $fatal(1, "Incorrect frame duration");

        @(negedge clk);

        if (done !== 1'b0)
            $fatal(1, "Incorrect done pulse");

        $display("PASS: Exact timing");
    endtask

    // Test sequence
    initial begin
        // Initialize inputs
        rst = 1'b1;
        start = 1'b0;
        data_in = '0;

        // Test 1: Reset test
        @(negedge clk);

        check_bit(1'b1);

        if (busy !== 1'b0 || done !== 1'b0)
            $error("Reset test failed");

        rst = 1'b0;

        // Test 2: Transmission of 'H'
        test_byte(8'd72);

        // Test 3: All zeros
        test_byte(8'h00);

        // Test 4: All ones
        test_byte(8'hFF);

        // Test 5: Alternating bits
        test_byte(8'h55);
        test_byte(8'hAA);

        // Test 6: Data stability during transmission
        $display("Testing data stability");

        send_byte(8'h55);
        data_in = 8'hAA;

        check_frame(8'h55);

        repeat (CLKS_PER_BIT - CLKS_PER_BIT / 2)
            @(negedge clk);

        if (busy !== 1'b0 || done !== 1'b1)
            $error("Data stability failed");

        // Test 7: Transmission request while busy
        $display("Testing busy protection");

        send_byte(8'h55);

        fork
            begin
                check_frame(8'h55);
            end

            begin
                repeat (2 * CLKS_PER_BIT) @(negedge clk);
                send_byte(8'hAA);
            end
        join

        // Wait for the remaining half of the stop bit 
        repeat (CLKS_PER_BIT - CLKS_PER_BIT / 2)
            @(negedge clk);

        if (busy !== 1'b0 || done !== 1'b1)
            $error("Busy protection failed");

        // Verify that no second transmission starts
        repeat (CLKS_PER_BIT) begin
            @(negedge clk);
            if (busy !== 1'b0 || tx !== 1'b1 || done !== 1'b0)
                $fatal(1, "Unexpected transmission");
        end

        // Test 8: Reset during transmission
        $display("Testing reset during transmission");

        send_byte(8'h00);

        repeat (2 * CLKS_PER_BIT) @(negedge clk);

        if (busy !== 1'b1)
            $error("UART should be busy");

        rst = 1'b1;

        @(negedge clk);

        if (tx !== 1'b1 || busy !== 1'b0 || done !== 1'b0)
            $error("Reset during transmission failed");
        else
            $display("PASS: Reset during transmission");

        rst = 1'b0;

        // Verify UART works again after reset
        test_byte(8'h55);

        // Test 9: Exact timing
        test_exact_timing(8'h55);

        $finish;
    end
endmodule
