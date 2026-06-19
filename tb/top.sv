`include "adder_if.sv"
`include "adder_transaction.sv"
`include "adder_generator.sv"
`include "adder_driver.sv"
`include "adder_monitor.sv"
`include "adder_scoreboard.sv"
`include "adder_coverage.sv"
`include "adder_env.sv"

module top;
    bit clk;
    always #5 clk = ~clk;

    adder_if inf(clk);

    adder_8bit_sync dut (
        .clk(inf.clk),
        .rst_n(inf.rst_n),
        .a_in(inf.a_in),
        .b_in(inf.b_in),
        .sum_out(inf.sum_out)
    );

    assign inf.a_ff = dut.a_ff;
    assign inf.b_ff = dut.b_ff;

    adder_env env;

    initial begin
        env = new(inf);
        env.gen.loop_count = 500; 
        env.run();
    end

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, top);
    end
endmodule