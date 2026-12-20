`timescale 1ns/1ps

module tb_ripple_carry_adder_4bit;
    reg  [3:0] a, b;
    reg        cin;
    wire [3:0] sum;
    wire       cout;

    integer i;
    integer errors;
    reg [4:0] expected;

    ripple_carry_adder_4bit dut (
        .a(a),
        .b(b),
        .cin(cin),
        .sum(sum),
        .cout(cout)
    );

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_ripple_carry_adder_4bit);

        errors = 0;

        for (i = 0; i < 512; i = i + 1) begin
            {a, b, cin} = i[8:0];
            #10;
            expected = a + b + cin;

            if ({cout, sum} !== expected) begin
                $display("ERROR at t=%0t: a=%b(%0d) b=%b(%0d) cin=%b | got=%b%b(%0d) exp=%b(%0d)",
                         $time, a, a, b, b, cin, cout, sum, {cout, sum}, expected, expected);
                errors = errors + 1;
            end
        end

        $display("Simulated all 512 input combinations.");
        if (errors == 0)
            $display("PASS: All 512 combinations of 4-bit ripple-carry adder matched.");
        else
            $display("FAIL: %0d mismatch(es) found.", errors);

        $finish;
    end
endmodule