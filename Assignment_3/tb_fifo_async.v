`timescale 1ns / 1ps

module tb_fifo_async;

    // CASE 1: 100 MHz / 100 MHz (period = 10 ns -> half = 5 ns)
    reg clkA1 = 0, clkB1 = 0, rst1 = 1;
    wire full1, empty1, wr_en1, rd_en1, data_error1;
    wire [7:0] wr_data1, rd_data1, received_data1;

    // CASE 2: 100 MHz / 75 MHz (75 MHz period = 13.333 ns -> half = 6.667 ns)
    reg clkA2 = 0, clkB2 = 0, rst2 = 1;
    wire full2, empty2, wr_en2, rd_en2, data_error2;
    wire [7:0] wr_data2, rd_data2, received_data2;

    // CASE 3: 75 MHz / 100 MHz
    reg clkA3 = 0, clkB3 = 0, rst3 = 1;
    wire full3, empty3, wr_en3, rd_en3, data_error3;
    wire [7:0] wr_data3, rd_data3, received_data3;

    // Skewed clocks (0.7 ns offset preserves CDC phase testing)
    always #5.000 clkA1 = ~clkA1;
    initial begin #0.7; forever #5.000 clkB1 = ~clkB1; end

    always #5.000 clkA2 = ~clkA2;
    initial begin #0.7; forever #6.667 clkB2 = ~clkB2; end

    always #6.667 clkA3 = ~clkA3;
    initial begin #0.7; forever #5.000 clkB3 = ~clkB3; end

    fifo_async DUT1 (
        .clkA(clkA1), .clkB(clkB1), .rst(rst1),
        .full(full1), .empty(empty1),
        .wr_en(wr_en1), .rd_en(rd_en1),
        .wr_data(wr_data1), .rd_data(rd_data1),
        .received_data(received_data1), .data_error(data_error1)
    );

    fifo_async DUT2 (
        .clkA(clkA2), .clkB(clkB2), .rst(rst2),
        .full(full2), .empty(empty2),
        .wr_en(wr_en2), .rd_en(rd_en2),
        .wr_data(wr_data2), .rd_data(rd_data2),
        .received_data(received_data2), .data_error(data_error2)
    );

    fifo_async DUT3 (
        .clkA(clkA3), .clkB(clkB3), .rst(rst3),
        .full(full3), .empty(empty3),
        .wr_en(wr_en3), .rd_en(rd_en3),
        .wr_data(wr_data3), .rd_data(rd_data3),
        .received_data(received_data3), .data_error(data_error3)
    );

    integer wr1 = 0, rd1 = 0, f1 = 0, e1 = 0, v1 = 0;
    integer wr2 = 0, rd2 = 0, f2 = 0, e2 = 0, v2 = 0;
    integer wr3 = 0, rd3 = 0, f3 = 0, e3 = 0, v3 = 0;

    // Detect Z/X outputs early so binding bugs are obvious
    initial begin
        #100;
        if ((full1 === 1'bz) || (empty1 === 1'bz) || (^rd_data1 === 1'bx)) begin
            $display("FATAL: DUT1 outputs are Z/X at %0t. Check fifo_async compilation/binding.", $time);
        end
    end

    // CASE 1 counters & rule checks
    always @(posedge clkA1) if (!rst1) begin
        if (wr_en1 === 1'b1) wr1 = wr1 + 1;
        if (full1  === 1'b1) f1  = f1 + 1;
        if ((wr_en1 === 1'b1) && (full1 === 1'b1)) begin
            v1 = v1 + 1;
            $display("VIOLATION DUT1: write while FULL at %0t", $time);
        end
    end
    always @(posedge clkB1) if (!rst1) begin
        if (rd_en1 === 1'b1) rd1 = rd1 + 1;
        if (empty1 === 1'b1) e1  = e1 + 1;
        if ((rd_en1 === 1'b1) && (empty1 === 1'b1)) begin
            v1 = v1 + 1;
            $display("VIOLATION DUT1: read while EMPTY at %0t", $time);
        end
    end

    // CASE 2 counters & rule checks
    always @(posedge clkA2) if (!rst2) begin
        if (wr_en2 === 1'b1) wr2 = wr2 + 1;
        if (full2  === 1'b1) f2  = f2 + 1;
        if ((wr_en2 === 1'b1) && (full2 === 1'b1)) begin
            v2 = v2 + 1;
            $display("VIOLATION DUT2: write while FULL at %0t", $time);
        end
    end
    always @(posedge clkB2) if (!rst2) begin
        if (rd_en2 === 1'b1) rd2 = rd2 + 1;
        if (empty2 === 1'b1) e2  = e2 + 1;
        if ((rd_en2 === 1'b1) && (empty2 === 1'b1)) begin
            v2 = v2 + 1;
            $display("VIOLATION DUT2: read while EMPTY at %0t", $time);
        end
    end

    // CASE 3 counters & rule checks
    always @(posedge clkA3) if (!rst3) begin
        if (wr_en3 === 1'b1) wr3 = wr3 + 1;
        if (full3  === 1'b1) f3  = f3 + 1;
        if ((wr_en3 === 1'b1) && (full3 === 1'b1)) begin
            v3 = v3 + 1;
            $display("VIOLATION DUT3: write while FULL at %0t", $time);
        end
    end
    always @(posedge clkB3) if (!rst3) begin
        if (rd_en3 === 1'b1) rd3 = rd3 + 1;
        if (empty3 === 1'b1) e3  = e3 + 1;
        if ((rd_en3 === 1'b1) && (empty3 === 1'b1)) begin
            v3 = v3 + 1;
            $display("VIOLATION DUT3: read while EMPTY at %0t", $time);
        end
    end

    initial begin
        #25;
        rst1 = 0; rst2 = 0; rst3 = 0;

        #20000;

        $display("CASE 1 (100/100): writes=%0d reads=%0d full_cycles=%0d empty_cycles=%0d error=%b violations=%0d",
                 wr1, rd1, f1, e1, data_error1, v1);
        $display("CASE 2 (100/75) : writes=%0d reads=%0d full_cycles=%0d empty_cycles=%0d error=%b violations=%0d",
                 wr2, rd2, f2, e2, data_error2, v2);
        $display("CASE 3 (75/100) : writes=%0d reads=%0d full_cycles=%0d empty_cycles=%0d error=%b violations=%0d",
                 wr3, rd3, f3, e3, data_error3, v3);

        if ((data_error1 !== 1'b0) || (data_error2 !== 1'b0) || (data_error3 !== 1'b0) ||
            (v1 != 0) || (v2 != 0) || (v3 != 0) ||
            (wr1 == 0) || (rd1 == 0))
            $display("VERIFICATION RESULT: FAIL");
        else
            $display("VERIFICATION RESULT: PASS");

        $stop;
    end

endmodule
