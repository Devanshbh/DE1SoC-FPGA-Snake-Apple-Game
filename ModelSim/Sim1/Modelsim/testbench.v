`timescale 1ns / 1ps // This specifies the time unit and precision of time respectively.

module testbench();

    parameter CLOCK_PERIOD = 20;

    // Inputs to DUT
    reg CLOCK_50;
    reg [1:0] KEY;
    reg [9:0] starting_point_x;
    reg [8:0] starting_point_y;
    reg [8:0] color;
    reg draw_EN;

    // Outputs from DUT
    wire [9:0] pixel_x;
    wire [8:0] pixel_y;
    wire [8:0] pixel_color;
    wire pixel_write;
    wire draw_done;

    // Clock generation
    initial CLOCK_50 = 0;

    always #(CLOCK_PERIOD / 2)
        CLOCK_50 = ~CLOCK_50;

    // Test inputs
    initial begin
        KEY = 2'b01;  // KEY[1] = 0: reset active

        starting_point_x = 100;
        starting_point_y = 50;
        color = 9'b000_111_000;
        draw_EN = 0;

        // Hold reset for 40 ns
        #40;
        KEY[1] = 1;   // Release reset

        // Start drawing
        #20;
        draw_EN = 1;

        // Pulse draw_EN
        #20;
        draw_EN = 0;

        // Allow drawing to finish
        #1000;
        $stop;
    end

    // DUT instantiation
    snakegame U1 (.starting_point_x(starting_point_x), .starting_point_y(starting_point_y), .color(color), .draw_EN(draw_EN), .CLOCK_50(CLOCK_50), .KEY(KEY), .pixel_x(pixel_x), .pixel_y(pixel_y), .pixel_color(pixel_color), .pixel_write(pixel_write), .draw_done(draw_done) ); // (.port(signal))

endmodule