`timescale 1ns/1ps

module tb_full_adder_1bit;
    reg  a, b, cin;
    wire sum, cout;

    integer i;
    integer errors;
    reg [1:0] expected;

    full_adder_1bit dut (
        .a(a),
        .b(b),
        .cin(cin),
        .sum(sum),
        .cout(cout)
    );

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_full_adder_1bit);

        errors = 0;
        $display("Time | a b cin | sum cout | Expected");
        $display("-----+---------+----------+---------");

        for (i = 0; i < 8; i = i + 1) begin
            {a, b, cin} = i[2:0];
            #10;
            expected = a + b + cin;
            $display("%4t | %b %b  %b  |  %b   %b   | %b (%0d)",
                     $time, a, b, cin, sum, cout, expected, expected);

            if ({cout, sum} !== expected) begin
                $display("  ERROR at a=%b b=%b cin=%b", a, b, cin);
                errors = errors + 1;
            end
        end

        if (errors == 0)
            $display("\nPASS: All 8 combinations of 1-bit full adder matched.");
        else
            $display("\nFAIL: %0d mismatch(es) found.", errors);

        $finish;
    end
endmodule