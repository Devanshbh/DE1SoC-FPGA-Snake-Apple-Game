// This contains the DUT(Design Unit under test)

module snakegame(CLOCK_50, output_x, output_y, generate_food_EN, KEY);

// I will use LFSR (Linear Feedback Shift Register) to generate pseudo-random numbers

    input CLOCK_50;
    input generate_food_EN;
	 input [3:0] KEY;
	 output reg [9:0] output_x;
    output reg [8:0] output_y;
	
	 parameter color=9'b111_000_000;
	 wire [9:0]output_temp_x;
	 wire [9:0]output_temp_y;
	 // A 10 bit LFSR has a valid rande of 1 to 2^10 -1.
	 // I will use 10 bits and just have an if statement to see if it is less that 640 when I am assgining my x and 320 for y
// This is called parameter overriding in Verilog. It's a way to give different values to a module's parameters when you instantiate it
	 LFSR #(.initial_seed_value(10'd1)) coordinate_x(CLOCK_50, output_temp_x); // Syntax: module_name #(.parameter_name(value)) instance_name(inputs, outputs);
	 LFSR #(.initial_seed_value(10'd5)) coordinate_y(CLOCK_50, output_temp_y);
	 always @(posedge CLOCK_50)
	 begin
			 if (!KEY[0])
			 begin
				  output_x <= 300;
				  output_y <= 200;
			 end
			 else if (generate_food_EN && output_temp_x <= 630 && output_temp_y <= 470) // I am keeping a 10 bit margin so it doesn't span at 3 out of 4 corners. The origin is fine tho
			 begin
					output_x <= (output_temp_x / 5) * 5;
					output_y <= (output_temp_y / 5) * 5;
			 end
	 end


endmodule

module LFSR(CLOCK_50,generated_num);// This will be used to generate x,y coordinates for the generate food module
	input CLOCK_50;
	output reg[9:0] generated_num;
	parameter initial_seed_value = 10'd1;
	reg [10:1]shift_reg = initial_seed_value;
	always@(posedge CLOCK_50)
	begin
		// First loading it with 0000000001 sequence as that gives the longest sequence of random numbers
		shift_reg[1] <= shift_reg[10]^shift_reg[7];
		shift_reg[10:2] <= shift_reg[9:1];
		generated_num <= shift_reg;
	end

endmodule

