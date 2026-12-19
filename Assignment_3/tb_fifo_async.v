`timescale 1ns / 1ps

module tb_fifo_async;

    reg clkA1 = 0, clkB1 = 0, rst1 = 1;
    reg clkA2 = 0, clkB2 = 0, rst2 = 1;
    reg clkA3 = 0, clkB3 = 0, rst3 = 1;

    wire full1, empty1, wr_en1, rd_en1, err1;
    wire full2, empty2, wr_en2, rd_en2, err2;
    wire full3, empty3, wr_en3, rd_en3, err3;
    wire [7:0] wd1, rd1, rc1, wd2, rd2, rc2, wd3, rd3, rc3;

    always #5 clkA1 = ~clkA1;
    always #5 clkB1 = ~clkB1;

    always #5 clkA2 = ~clkA2;
    always #6.667 clkB2 = ~clkB2;

    always #6.667 clkA3 = ~clkA3;
    always #5 clkB3 = ~clkB3;

    fifo_async DUT1 (clkA1, clkB1, rst1, full1, empty1, wr_en1, rd_en1, wd1, rd1, rc1, err1);
    fifo_async DUT2 (clkA2, clkB2, rst2, full2, empty2, wr_en2, rd_en2, wd2, rd2, rc2, err2);
    fifo_async DUT3 (clkA3, clkB3, rst3, full3, empty3, wr_en3, rd_en3, wd3, rd3, rc3, err3);

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_fifo_async);

        #20 rst1 = 0; rst2 = 0; rst3 = 0;
        #20000;

        $display("CASE 1: data_error = %b", err1);
        $display("CASE 2: data_error = %b", err2);
        $display("CASE 3: data_error = %b", err3);
        $finish;
    end

endmodule