`timescale 1ns / 1ps

module testbench();

    parameter CLOCK_PERIOD = 20;

    // Inputs to DUT
    reg CLOCK_50;
    reg [3:0] KEY;
    reg generate_food_EN;

    // Outputs from DUT
    wire [9:0] output_x;
    wire [8:0] output_y;

    // Clock generation
    initial CLOCK_50 = 0;

    always #(CLOCK_PERIOD / 2)
        CLOCK_50 = ~CLOCK_50;

    // Test inputs
    initial begin
        KEY = 4'b1110;  // KEY[0] = 0: reset active
        generate_food_EN = 0;

        // Hold reset for 40 ns
        #40;
        KEY[0] = 1;     // Release reset

        // Generate food
        #20;
        generate_food_EN = 1;

        // Keep enabled for several clock cycles
        #400;
        generate_food_EN = 0;

        // Finish simulation
        #100;
        $stop;
    end

    // DUT instantiation
    snakegame U1 (
        .CLOCK_50(CLOCK_50),
        .output_x(output_x),
        .output_y(output_y),
        .generate_food_EN(generate_food_EN),
        .KEY(KEY)
    );

endmodule