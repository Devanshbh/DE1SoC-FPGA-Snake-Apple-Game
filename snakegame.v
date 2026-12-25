module draw_block(starting_point_x,starting_point_y, color, draw_EN, CLOCK_50, resetn, pixel_x, pixel_y, pixel_color, pixel_write, draw_done);

    input CLOCK_50;
    input draw_EN;
    input resetn;
	 output [9:0] pixel_x;
	 output [8:0] pixel_y;
	 output [8:0] pixel_color;
	 output pixel_write;
	 output draw_done;

	 input [8:0]color; // 9 bit color value
    parameter IDLE = 2'b00, draw_x = 2'b01, change_y = 2'b10;

    // snake block dimensions --> 25 pixel width and 25 pixel height
    parameter x_max = 25, y_max = 25;

    // starting coordinates	 // Top left starting point
	 input [9:0] starting_point_x;
	 input [8:0] starting_point_y;
	 
    reg [1:0] draw_x_value_Q;
    reg [1:0] prev_draw_state_Y_D;

    reg [9:0] current_x;
    reg [8:0] current_y;

    wire write;

    // Next state assignment
    always @(*)
    begin
        case(draw_x_value_Q)
            IDLE:
                begin
                    if (draw_EN == 1)
                        prev_draw_state_Y_D = draw_x;
                    else
                        prev_draw_state_Y_D = IDLE;
                end

            draw_x:
                begin
                    if (current_x < starting_point_x + x_max - 1)
                        prev_draw_state_Y_D = draw_x;
                    else
                        prev_draw_state_Y_D = change_y;
                end

            change_y:
                begin
                    if (current_y < starting_point_y + y_max - 1)
                        prev_draw_state_Y_D = draw_x;
                    else
                        prev_draw_state_Y_D = IDLE;
                end

            default: prev_draw_state_Y_D = IDLE;
        endcase
    end

    // Current state and coordinate update
    always @(posedge CLOCK_50)
    begin
        if (!resetn) begin
            draw_x_value_Q <= IDLE;
            current_x <= starting_point_x;
            current_y <= starting_point_y;
        end
        else begin
            draw_x_value_Q <= prev_draw_state_Y_D;

            if (draw_x_value_Q == IDLE)
				begin
                current_x <= starting_point_x;
                current_y <= starting_point_y;
            end
            else if (draw_x_value_Q == draw_x)
				begin
                if (current_x < starting_point_x + x_max - 1)
                    current_x <= current_x + 1'b1;
            end
            else if (draw_x_value_Q == change_y)
				begin
                current_x <= starting_point_x;

                if (current_y < starting_point_y + y_max - 1)
                    current_y <= current_y + 1'b1;
            end
        end
    end
    // Draw only in draw_x state
    assign write = (draw_x_value_Q == draw_x);
	 // Sending pixel information to the VGA adapter
	assign pixel_x = current_x;
	assign pixel_y = current_y;
	assign pixel_color = color;
	assign pixel_write = write && resetn;

	// Drawing is finished after the last row
	assign draw_done = (draw_x_value_Q == change_y) && (current_y == starting_point_y + y_max - 1);

endmodule


// -------------------------------------------------------

module animate_snake(x_to_draw, y_to_draw, index_to_draw,head_x,head_y,black_block_y,black_block_x, food_eatten, food_x, food_y, game_over, starting_x, starting_y, KEY, snake_total_blocks, CLOCK_50, animate_EN, reset_key, food_position_valid);
    output game_over;
	 input CLOCK_50;
    input animate_EN;
	 input [4:0]snake_total_blocks;
    input reset_key;
    input [3:0] KEY;
	 input [9:0] starting_x;
	 input [8:0] starting_y;
	 wire top_key,bottom_key,left_key,right_key;
	 assign top_key = ~KEY[0];
	 assign bottom_key = ~KEY[1];
	 assign left_key = ~KEY[2];
	 assign right_key = ~KEY[3];
	 input [9:0]food_x;
	 input [8:0]food_y;
	 input [4:0]index_to_draw;
	 output reg food_position_valid;
	 
	 wire [9:0] start_x;
    wire [8:0] start_y;
	 assign start_x = starting_x;
	 assign start_y = starting_y;
	 output reg [9:0]x_to_draw;
	 output reg [8:0]y_to_draw;
	 reg [1:0]y_Q,Y_D;
	 reg [1:0]pending_direction;
	 parameter up = 2'b00, left = 2'b01, down = 2'b10, right = 2'b11;
	 always@(*)
	 begin
		Y_D = pending_direction; // Remember the button pressed between two movements
		case(y_Q)
			up:
				begin
					if(left_key==1)
						Y_D = left;
					else if(right_key == 1)
						Y_D = right;
				end
			left:
				begin
					if(top_key==1)
						Y_D = up;
					else if(bottom_key == 1)
						Y_D = down;
				end
			down:
				begin
					if(left_key==1)
						Y_D = left;
					else if(right_key == 1)
						Y_D = right;
				end
			right:
				begin
					if(top_key==1)
						Y_D = up;
					else if(bottom_key == 1)
						Y_D = down;
				end
			default:
				Y_D = right;
		endcase
	 end
	 parameter block_size = 25;
	 // Signed coordinates so that a negative next position can be detected
	 wire signed [11:0] next_head_x;
	 wire signed [11:0] next_head_y;
	 assign next_head_x = (Y_D == left) ? head_x - block_size : (Y_D == right) ? head_x + block_size : head_x;
	 assign next_head_y = (Y_D == up) ? head_y - block_size : (Y_D == down) ? head_y + block_size : head_y;

	 // Defining an array/vector for snake. Each element stores the x/y position
	 reg [9:0]snake_array_x[0:19]; // The vector/array length is 20 so 20 is the max block size of snake
	 reg [8:0]snake_array_y[0:19];
	 // Implementing self collision. And boundry collision
	 output wire [9:0]head_x;
	 output wire [8:0]head_y;
	 assign head_x = snake_array_x[0];
	 assign head_y = snake_array_y[0];
	 wire boundary_col;
	 output food_eatten;
	 integer j;
	 reg self_col;
	 // Food collision (all blocks and apples are on the same 25 pixel grid)
	 assign food_eatten = (next_head_x == $signed({2'b00,food_x})) && (next_head_y == $signed({3'b000,food_y}));
    // The self-collision loop compares the next head position against the active body
	 always @(*)
		begin
			 self_col = 0;
			 for (j = 1; j < 20; j = j + 1)
			 begin
				  if ((j < snake_total_blocks) && ((j < snake_total_blocks-1) || (food_eatten && snake_total_blocks < 20)))
				  begin
						if (snake_array_x[j] == next_head_x && snake_array_y[j] == next_head_y)
							 self_col = 1;
				  end
			 end
	 end
	 // Change these limits if the MIF has a yellow border around the screen
	 parameter play_left = 0, play_right = 639, play_top = 0, play_bottom = 479;
	 assign boundary_col = (next_head_x < play_left) || (next_head_x + block_size - 1 > play_right) || (next_head_y < play_top) || (next_head_y + block_size - 1 > play_bottom);
	 wire obstacle_collision;

	 // block 1: top-left, // block 2: top-middle // block 3: bottom-left // block 4: right vertical
	 // Same obstacle logic can also be used to check if the new food position is valid
	 function hits_obstacle;
		input signed [11:0] x;
		input signed [11:0] y;
		begin
			hits_obstacle = ((x <= 119) && (x + block_size > 100) && (y <= 119) && (y + block_size > 100)) || ((x <= 389) && (x + block_size > 280) && (y <= 139) && (y + block_size > 110)) || ((x <= 269) && (x + block_size > 170) && (y <= 369) && (y + block_size > 350)) || ((x <= 539) && (x + block_size > 500) && (y <= 359) && (y + block_size > 300));
		end
	 endfunction
	 assign obstacle_collision = hits_obstacle(next_head_x,next_head_y);
	 assign game_over = boundary_col || self_col || obstacle_collision;
	 
	 // Checking if the food is outside the screen, on an obstacle or on the snake
	 integer k;
	 always@(*)
	 begin
		 food_position_valid = 1;
		 if ((food_x < play_left) || (food_x + block_size - 1 > play_right) || (food_y < play_top) || (food_y + block_size - 1 > play_bottom) || hits_obstacle($signed({2'b00,food_x}),$signed({3'b000,food_y})))
			 food_position_valid = 0;
		 for(k=0;k<20;k=k+1)
		 begin
			 if ((k < snake_total_blocks) && (snake_array_x[k] == food_x) && (snake_array_y[k] == food_y))
				 food_position_valid = 0;
		 end
	 end
	 
	 output reg [9:0] black_block_x;
	 output reg [8:0] black_block_y;
	 integer i;
	 always@(posedge CLOCK_50)
	 begin
		if (reset_key == 0)
		begin
			  // Initializing the first 4 blocks of the snake
			 y_Q <= right;
			 pending_direction <= right;
			 black_block_x <= 0;
			 black_block_y <= 0;
			for(i=0;i<20;i=i+1)
			begin
				if(i<4)
				begin
					snake_array_x[i] <= start_x - i*block_size;
					snake_array_y[i] <= start_y;
				end
				else
				begin
					snake_array_x[i] <= 0;
					snake_array_y[i] <= 0;
				end
			end
		end
		else
		begin
		  pending_direction <= Y_D;
		  if(animate_EN && !game_over)
		  begin
				y_Q <= Y_D;
			   black_block_x <= snake_array_x[snake_total_blocks-1];
				black_block_y <= snake_array_y[snake_total_blocks-1];
				for (i = 1; i < 20; i = i + 1)
				begin
					 if ((i < snake_total_blocks) || (food_eatten && i == snake_total_blocks))
					 begin
						  snake_array_x[i] <= snake_array_x[i-1];
						  snake_array_y[i] <= snake_array_y[i-1];
					 end
				end
				// Update the head using the same position used in the collision checks
				snake_array_x[0] <= next_head_x[9:0];
				snake_array_y[0] <= next_head_y[8:0];
		  end
		end
	 end
	 
	 // Coordinates of the block to be drawn
	 always@(*)
	 begin
	     x_to_draw = 0;
	     y_to_draw = 0;
	     if((index_to_draw < snake_total_blocks) && (index_to_draw < 20))
		  begin
	         x_to_draw = snake_array_x[index_to_draw];
	         y_to_draw = snake_array_y[index_to_draw];
		  end
	 end

endmodule


// -------------------------------------------------------

module generate_food(CLOCK_50, output_x, output_y, generate_food_EN, resetn);

// I will use LFSR (Linear Feedback Shift Register) to generate pseudo-random numbers

    input CLOCK_50;
    input generate_food_EN;
	 input resetn;
	 output reg [9:0] output_x;
    output reg [8:0] output_y;
	
	 parameter color=9'b111_000_000;
	 parameter block_size = 25;
	 wire [9:0]output_temp_x;
	 wire [9:0]output_temp_y;

	 LFSR #(.initial_seed_value(10'd1)) coordinate_x(CLOCK_50, output_temp_x);
	 LFSR #(.initial_seed_value(10'd5)) coordinate_y(CLOCK_50, output_temp_y);
	 always @(posedge CLOCK_50)
	 begin
			 if (!resetn)
			 begin
				  output_x <= 300;
				  output_y <= 200;
			 end
			 else if (generate_food_EN)
			 begin
					if (output_temp_x <= 624 && output_temp_y <= 474)
					begin
						output_x <= (output_temp_x / block_size) * block_size;
						output_y <= (output_temp_y / block_size) * block_size;
					end
					else
					begin
						// Invalid coordinates so the top module will generate food again
						output_x <= 1023;
						output_y <= 511;
					end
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
		shift_reg[1] <= shift_reg[10]^shift_reg[7];
		shift_reg[10:2] <= shift_reg[9:1];
		generated_num <= shift_reg;
	end

endmodule


//
module display_score(score, HEX0, HEX1);

    input [6:0] score;
    output reg [6:0] HEX0, HEX1;

    wire [3:0] ones;
    wire [3:0] tens;

    assign ones = score % 10;
    assign tens = score / 10; // Integer division so decimal part is removed

    always @(*) begin
        case (ones)
            4'd0: HEX0 = 7'b1000000;
            4'd1: HEX0 = 7'b1111001;
            4'd2: HEX0 = 7'b0100100;
            4'd3: HEX0 = 7'b0110000;
            4'd4: HEX0 = 7'b0011001;
            4'd5: HEX0 = 7'b0010010;
            4'd6: HEX0 = 7'b0000010;
            4'd7: HEX0 = 7'b1111000;
            4'd8: HEX0 = 7'b0000000;
            4'd9: HEX0 = 7'b0010000;
            default: HEX0 = 7'b1111111;
        endcase
    end
    always @(*) begin
        case (tens)
            4'd0: HEX1 = 7'b1000000;
            4'd1: HEX1 = 7'b1111001;
            4'd2: HEX1 = 7'b0100100;
            4'd3: HEX1 = 7'b0110000;
            4'd4: HEX1 = 7'b0011001;
            4'd5: HEX1 = 7'b0010010;
            4'd6: HEX1 = 7'b0000010;
            4'd7: HEX1 = 7'b1111000;
            4'd8: HEX1 = 7'b0000000;
            4'd9: HEX1 = 7'b0010000;
            default: HEX1 = 7'b1111111;
        endcase
    end
endmodule

module keyboard_extract(CLOCK_50, resetn, PS2_CLK, PS2_DAT, ps2_key_pressed, data_keyboard, keyRead);
	input CLOCK_50;
	input resetn;
	inout PS2_CLK;
	inout PS2_DAT;
	wire [7:0] ps2_key_data;
	output ps2_key_pressed;
	output reg [7:0] data_keyboard;
	input keyRead;

	PS2_Controller PS2 (
		.CLOCK_50(CLOCK_50), // INPUTS
		.reset(~resetn),
		.PS2_CLK(PS2_CLK), // BIDIRECTIONALS
		.PS2_DAT(PS2_DAT),
		.received_data(ps2_key_data), // OUTPUTS
		.received_data_en(ps2_key_pressed)
	);

	always @(posedge CLOCK_50)
	begin
		if (keyRead == 1'b0)
			data_keyboard <= 8'h00;
		else if (ps2_key_pressed == 1'b1)
			data_keyboard <= ps2_key_data;
	end
endmodule

module snakegame(HEX0, HEX1, HEX4, HEX5, CLOCK_50, SW,KEY, LEDR, VGA_R, VGA_G, VGA_B, VGA_HS, VGA_VS, VGA_BLANK_N, VGA_SYNC_N, VGA_CLK, PS2_CLK, PS2_DAT);// Game logic

	input [9:0] SW;
	input [3:0] KEY;
	wire start;
	wire reset;
	assign start = keyboard_start;
	output [6:0] HEX0, HEX1, HEX4, HEX5;
	reg [6:0]score;
	reg [6:0] highscore = 0;
	// SW0 for reset, SW1 for start and SW2 for erase
	// KEY0 for up, KEY1 for down, KEY2 for left and KEY3 for right
	input CLOCK_50;
	output [7:0] VGA_R;
	output [7:0] VGA_G;
	output [7:0] VGA_B;
	output VGA_HS;
	output VGA_VS;
	output VGA_BLANK_N;
	output VGA_SYNC_N;
	output VGA_CLK;
	wire food_eatten;
	wire [9:0]starting_x;
	wire [8:0]starting_y;
	assign starting_x = 300;
	assign starting_y = 200;
	wire [9:0]output_x_food;
	wire [8:0]output_y_food;
	output [9:0] LEDR;
   reg game_over;
   wire collision;
   wire generate_food_EN;
   wire food_position_valid;
   reg apple_eatten;
	// For drawing snake using only one VGA instantiation
	// Pixel information for the VGA adapter
	wire [9:0] pixel_x;
	wire [8:0] pixel_y;
	wire [8:0] pixel_color;
	wire pixel_write;
	wire draw_done;
	vga_adapter VGA (
    .resetn(reset),
    .clock(CLOCK_50),
    .color(pixel_color),
    .x(pixel_x),
    .y(pixel_y),
    .write(pixel_write),
    .VGA_R(VGA_R),
    .VGA_G(VGA_G),
    .VGA_B(VGA_B),
    .VGA_HS(VGA_HS),
    .VGA_VS(VGA_VS),
    .VGA_BLANK_N(VGA_BLANK_N),
    .VGA_SYNC_N(VGA_SYNC_N),
    .VGA_CLK(VGA_CLK));

	// For the Keyboard
	inout PS2_CLK;
	inout PS2_DAT;
	wire ps2_key_pressed;
	wire [7:0] data_keyboard;
	wire keyRead;
	assign keyRead = reset;
	keyboard_extract kb1(CLOCK_50, reset, PS2_CLK, PS2_DAT, ps2_key_pressed, data_keyboard, keyRead);

	// Control logic for the keyboard
	reg keyboard_up, keyboard_down, keyboard_left, keyboard_right, keyboard_start, keyboard_clear, keyboard_end;
	reg released_key, extended_key, delayed_key;
	always @(posedge CLOCK_50) begin
		if (!reset) begin
			keyboard_up <= 0;
			keyboard_down <= 0;
			keyboard_left <= 0;
			keyboard_right <= 0; 
			keyboard_start <= 0;
			keyboard_clear <= 0;
			keyboard_end <= 0;
			released_key <= 0;
			extended_key <= 0;
			delayed_key <= 0;
		end
		else begin
			delayed_key <= ps2_key_pressed;
			if (delayed_key) begin
				// E0 is for special keys like arrows is coming, F0 break key reset
				if (data_keyboard == 8'hF0) released_key <= 1;
				else if (data_keyboard == 8'hE0) extended_key <= 1;
				else if (data_keyboard == 8'h1A && !released_key) keyboard_start <= ~released_key;
				else if (data_keyboard == 8'h22) keyboard_clear <= ~released_key;
				else if (data_keyboard == 8'h21) keyboard_end <= ~released_key;
				else begin
					if (extended_key) begin
						case (data_keyboard)
							// If not released, it is 1
							8'h75: keyboard_up <= ~released_key;
							8'h72: keyboard_down <= ~released_key;
							8'h6B: keyboard_left <= ~released_key;
							8'h74: keyboard_right <= ~released_key;
						endcase
					end
					// Reset those back
					extended_key <= 0;
					released_key <= 0;
				end
			end

			if (erasing_finished) keyboard_start <= 1'b0;
		end
	end

	wire [3:0] directions;
	assign directions = {~keyboard_right&KEY[3], ~keyboard_left&KEY[2], ~keyboard_down&KEY[1], ~keyboard_up&KEY[0]}; // ACTIVE LOW
	

	// choose background image
	defparam VGA.BACKGROUND_IMAGE = "./MIF/snake_obstacles_background.mif";
	assign LEDR[0] = game_over;
	assign LEDR[1] = extended_key;
	assign LEDR[2] = delayed_key;
	assign LEDR[3] = keyboard_start;
	assign LEDR[4] = keyboard_up;
	assign LEDR[5] = keyboard_down;
	assign LEDR[6] = keyboard_left;
	assign LEDR[7] = keyboard_right;
	assign LEDR[8] = keyboard_clear;
    assign LEDR[9] = keyboard_end;
	
	// Coordinates from animate_snake
	wire [9:0] x_to_draw, head_x, black_block_x;
	wire [8:0] y_to_draw, head_y, black_block_y;

	reg [4:0] index_to_draw;
	reg [4:0] snake_total_blocks;

	// Inputs to draw_block
	reg [9:0] block_x;
	reg [8:0] block_y;
	reg [8:0] block_color;
	reg block_draw_EN;

	// Animation control
	wire animate_EN;
	// Fast counter+slow counter
	reg [25:0] fast_counter;
	reg slow_enable;

	// For Erasing Purposes
	reg erase_enable;
	wire erasing_mode;
	assign erasing_mode = reset && erase_enable;

	wire erase_key;
	assign erase_key = keyboard_end; // Reset also erases the old snake before resetting the coordinates

	// FSM for the control of the states, covering motion, head/tail, food logic, and erase logic
	parameter wait_start = 4'd0, draw_body = 4'd1, wait_body = 4'd2 , wait_move = 4'd3;
	parameter draw_tail = 4'd4, wait_tail = 4'd5, draw_head = 4'd6, wait_head = 4'd7;	
	parameter draw_food = 4'd8, wait_food = 4'd9, erase_all = 4'd10;
	parameter generate_new_food = 4'd11, check_food = 4'd12, wait_restart = 4'd13;
	reg [3:0] y_Q = wait_start;
	reg [3:0] Y_D;

	// Don't reset the coordinates until the old snake and food are erased
	assign reset = ~((keyboard_clear) && ((y_Q == wait_start) || (y_Q == wait_restart)));
	wire erasing_finished;
	assign erasing_finished = erasing_mode && (y_Q == wait_food) && draw_done;
	wire snake_reset;
	assign snake_reset = reset && ~erasing_finished;

	// Move the snake once per slow_enable signal only if the next position is safe
	assign animate_EN = (y_Q == wait_move) && slow_enable && start && !game_over && !collision && !erase_key;
	assign generate_food_EN = (y_Q == generate_new_food);

	always@(*)
	begin
	 Y_D = y_Q;
		case(y_Q)
			wait_start:
			begin
				if (start && !erase_key)
					Y_D = draw_body;
			end
			draw_body: Y_D = wait_body;
			wait_body: begin
				 if (draw_done) begin
					// Draws the food once draw entire body
					  if (index_to_draw < snake_total_blocks - 1)
							Y_D = draw_body;
					  else if (erasing_mode)
							Y_D = draw_food;
					  else
							Y_D = generate_new_food;
				 end
			end
			wait_move:
			begin
				if (erase_key)
					Y_D = erase_all;
				else if (animate_EN) begin
					  if (food_eatten && snake_total_blocks < 20)
							Y_D = draw_head;
					  else
							Y_D = draw_tail;
				 end
			end
			draw_tail:
					 Y_D = wait_tail;
			wait_tail:
			begin
					if(draw_done)
					 Y_D = draw_head;
			end
			draw_head:
			begin
					 Y_D = wait_head;
			end
			wait_head:
			begin
				if (draw_done) begin
					if (apple_eatten)
						Y_D = generate_new_food;
					else
						Y_D = wait_move;
				end
			end
			erase_all:
			begin
				Y_D = draw_body;
			end
			generate_new_food:
			begin
				Y_D = check_food;
			end
			check_food:
			begin
				if (food_position_valid)
					Y_D = draw_food;
				else
					Y_D = generate_new_food;
			end
			draw_food:
			begin
				Y_D = wait_food;
			end
			wait_food:
			begin
				if (draw_done) begin
					if (erasing_mode)
						Y_D = wait_restart;
					else
						Y_D = wait_move;
				end
			end
			wait_restart:
			begin
				if (!start && !erase_key)
					Y_D = wait_start;
			end
			default: Y_D = wait_start;
		endcase
	end
	
	always @(*) begin
		 block_x = 0;
		 block_y = 0;
		 block_color = 0;
		 block_draw_EN = 0; // These are added so that verilog doesn't infer a latch

		 case (y_Q)

			  draw_body, wait_body: begin
					block_x = x_to_draw;
					block_y = y_to_draw;
					block_color = erase_enable ? 9'b000_000_011 : 9'b000_111_000;
					block_draw_EN = (y_Q == draw_body);
			  end

			  draw_food, wait_food: begin
					block_x = output_x_food;
					block_y = output_y_food;
					block_color = erase_enable ? 9'b000_000_011 : SW[9:1];
					block_draw_EN = (y_Q == draw_food);
			  end

			  draw_tail, wait_tail: begin
					block_x = black_block_x;
					block_y = black_block_y;
					block_color = 9'b000_000_011;
					block_draw_EN = (y_Q == draw_tail);
			  end

			  draw_head, wait_head: begin
					block_x = head_x;
					block_y = head_y;
					block_color = 9'd56 + (score * 9'd19); // gradual random colour changes
					block_draw_EN = (y_Q == draw_head);
			  end

		 endcase
	end
	always@(posedge CLOCK_50)
	begin
		if (start == 0 || reset ==0 || erase_key || game_over || y_Q != wait_move)
		begin
			fast_counter <= 0;
			slow_enable <=0;
		end
		else
		begin
			if (fast_counter< 26'd12_500_000 - (26'd6103*SW[9:0])) // You can make game double fast with switches
			begin
				fast_counter <= fast_counter + 1;
				slow_enable <=0;
			end
			else
			begin
				fast_counter <= 0;
			   slow_enable <=1;
			end
		end
	end
	always @(posedge CLOCK_50) begin
		 if (!reset) begin
			  y_Q <= wait_restart;
			  index_to_draw <= 0;
			  snake_total_blocks <= 4;
			  score <= 0;
			  apple_eatten <= 0;
			  game_over <= 0;
			  erase_enable <= 0;
		 end
		 else begin
			  y_Q <= Y_D;
				// Check for collision only when the snake is supposed to move
				if ((y_Q == wait_move) && slow_enable && start && !erase_key && collision)
					game_over <= 1;

				// Modified to add Erase
				if (y_Q == erase_all) begin
					erase_enable <= 1;
					index_to_draw <= 0;
				end

				if (erasing_finished) begin
					erase_enable <= 0;
					index_to_draw <= 0;
					snake_total_blocks <= 4;
					score <= 0;
					game_over <= 0;
				end

			  // Draw initial snake using index
			  if (y_Q == wait_body && draw_done)
			  begin
					if (index_to_draw < snake_total_blocks - 1)
						 index_to_draw <= index_to_draw + 1'b1;
					else
						index_to_draw <= 0; // Bring Back to Zero
			  end
			  // Remember if food was eatten since the head position changes after animate_EN
			  if (animate_EN)
					apple_eatten <= food_eatten;
			  if (y_Q == wait_food && draw_done)
					apple_eatten <= 0;

			  // Handle food eaten during movement
			  if (animate_EN && food_eatten)
			  begin
					if (snake_total_blocks < 20)
						 snake_total_blocks <= snake_total_blocks + 1'b1;
					if (score < 99)
					begin
						score <= score + 1'b1;
						if (score + 1'b1 > highscore)
							highscore <= score + 1'b1;
					end
			  end
		 end
	end

	display_score ds1(score, HEX0, HEX1);
	display_score ds2(highscore, HEX4, HEX5);

	// the drawing code + animate logic
	generate_food f1(CLOCK_50, output_x_food, output_y_food, generate_food_EN, snake_reset);
	animate_snake snake1(x_to_draw, y_to_draw, index_to_draw,head_x,head_y,black_block_y,black_block_x, food_eatten, output_x_food, output_y_food, collision, starting_x, starting_y, directions, snake_total_blocks, CLOCK_50, animate_EN, snake_reset, food_position_valid);
	draw_block B1(block_x, block_y, block_color, block_draw_EN, CLOCK_50, reset, pixel_x, pixel_y, pixel_color, pixel_write, draw_done);
	// For displaying game over

endmodule
