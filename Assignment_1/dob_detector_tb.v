`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 17.12.2026 19:50:48
// Design Name: 
// Module Name: dob_detector_tb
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


module dob_detector_tb();
   
    reg clk;
    reg reset;
    reg data_in;
    wire detected;

    
    dob_detector uut (
        .clk(clk),
        .reset(reset),
        .data_in(data_in),
        .detected(detected)
    );

   
    always #5 clk = ~clk;

    initial begin

        
        clk = 0;
        reset = 1;
        data_in = 0;

        
        #10;
        reset = 0;

        // Send 101010110
        
        data_in = 1; #10;
        data_in = 0; #10;
        data_in = 1; #10;
        data_in = 0; #10;
        data_in = 1; #10;
        data_in = 0; #10;
        data_in = 1; #10;
        data_in = 1; #10;
        data_in = 0; #10;

        
        if (detected == 1'b1)
            $display("SUCCESS: Birthday sequence detected!");
        else
            $display("ERROR: Birthday sequence not detected!");

     
        #10;
        $finish;

    end

endmodule
