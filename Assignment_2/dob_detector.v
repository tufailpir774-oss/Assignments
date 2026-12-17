`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 17.12.2026 19:46:53
// Design Name: 
// Module Name: dob_detector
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


module dob_detector(
    input wire clk,
    input wire reset,
    input wire data_in,
    output wire detected

    );
    
    reg [8:0] shift_reg;         // 9-bit shift register 

    always @(posedge clk) begin
        if (reset)
            shift_reg <= 9'b000000000;
        else
            shift_reg <= (shift_reg << 1) | data_in;
     //  shift_reg <= {shift_reg[7:0], data_in};  //Shift existing bits left and insert new input bit

    end

    assign detected = (shift_reg == 9'b101010110);

endmodule
