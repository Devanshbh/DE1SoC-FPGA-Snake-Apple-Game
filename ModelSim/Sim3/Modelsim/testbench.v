
`timescale 1ns / 1ps

module testbench();

    parameter CLOCK_PERIOD = 20;

    // Inputs
    reg CLOCK_50;
    reg [3:0] KEY;
    reg [9:0] SW;

    // Outputs
    wire [6:0] HEX0, HEX1;
    wire [9:0] LEDR;
    wire [7:0] VGA_R, VGA_G, VGA_B;
    wire VGA_HS, VGA_VS;
    wire VGA_BLANK_N, VGA_SYNC_N, VGA_CLK;

    // Clock generation
    initial CLOCK_50 = 0;

    always #(CLOCK_PERIOD / 2)
        CLOCK_50 = ~CLOCK_50;

    // Test inputs
    initial begin
        KEY = 4'b1110;   // Reset active
        SW = 10'b0;

        #40;
        KEY[0] = 1;      // Release reset

        #40;
        KEY[1] = 0;      // Press start button

        #40;
        KEY[1] = 1;      // Release start button
    end

    // DUT
    snakegame U1 (
        .HEX0(HEX0),
        .HEX1(HEX1),
        .CLOCK_50(CLOCK_50),
        .SW(SW),
        .KEY(KEY),
        .LEDR(LEDR),
        .VGA_R(VGA_R),
        .VGA_G(VGA_G),
        .VGA_B(VGA_B),
        .VGA_HS(VGA_HS),
        .VGA_VS(VGA_VS),
        .VGA_BLANK_N(VGA_BLANK_N),
        .VGA_SYNC_N(VGA_SYNC_N),
        .VGA_CLK(VGA_CLK)
    );

endmodule
