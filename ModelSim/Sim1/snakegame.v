// This contains the DUT(Design Unit under test)

module snakegame(starting_point_x,starting_point_y, color, draw_EN, CLOCK_50, KEY, pixel_x, pixel_y, pixel_color, pixel_write, draw_done);

    input CLOCK_50;
    input draw_EN;
    input [3:0] KEY;
	 output [9:0] pixel_x;
	 output [8:0] pixel_y;
	 output [8:0] pixel_color;
	 output pixel_write;
	 output draw_done;

	 input [8:0]color; // 9 bit color value 
	 // wire [8:0]starting_point_x,starting_point_y;

    // parameter color = 9'b000_111_000; // set color to green
    parameter IDLE = 2'b00, draw_x = 2'b01, change_y = 2'b10;

    wire resetn = KEY[1];

    // snake block dimensions --> 5 pixel width and 5 pixel height
    parameter x_max = 5, y_max = 5;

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
    assign write = (draw_x_value_Q == draw_x); // It makes it so that it will not keep drawing when the FSM is in IDLE.
	 // Sending pixel information to the VGA adapter
	assign pixel_x = current_x;
	assign pixel_y = current_y;
	assign pixel_color = color;
	assign pixel_write = write;

	// Drawing is finished after the last row
	assign draw_done = (draw_x_value_Q == change_y) && (current_y == starting_point_y + y_max - 1); // draw_done is useful because the
//	drawing controller can know when it is safe to draw the next block. Like if it is set to true then in my top module I will stop drawing
		  

endmodule
