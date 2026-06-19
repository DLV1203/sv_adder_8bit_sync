interface adder_if(input logic clk);
    logic        rst_n;
    logic [7:0]  a_in;
    logic [7:0]  b_in;
    logic [8:0]  sum_out;

    logic [7:0]  a_ff;
    logic [7:0]  b_ff;

    clocking drv_cb @(posedge clk);
        default input #1ns output #1ns;
        output rst_n;
        output a_in;
        output b_in;
        input  sum_out;
    endclocking

    clocking mon_cb @(posedge clk);
        default input #1ns output #1ns;
        input rst_n;
        input a_in;
        input b_in;
        input sum_out;
        input a_ff;
        input b_ff;
    endclocking

    modport DRIVER  (clocking drv_cb, input clk);
    modport MONITOR (clocking mon_cb, input clk);

    property p_reset_check;
        @(posedge clk) (!rst_n) |-> (sum_out == 9'd0 && a_ff == 8'd0 && b_ff == 8'd0);
    endproperty
	
    ASSERT_RESET: assert property (p_reset_check) 
                  else $error("SVA ERROR: Output hoac FF khong ve 0 khi Reset!");

    property p_no_x_check;
        @(posedge clk) (rst_n) |-> !$isunknown({a_ff, b_ff, sum_out});
    endproperty
	
    ASSERT_NO_X: assert property (p_no_x_check) 
                 else $warning("SVA WARNING: Phat hien X/Z trong he thong!");

    property p_ff_check;
        @(posedge clk) disable iff (!rst_n)
        (a_ff == $past(a_in)) && (b_ff == $past(b_in));
    endproperty
	
    ASSERT_FF: assert property (p_ff_check)
                   else $error("SVA ERROR: Input -> FF fail!");


    property p_latency_check;
        logic [8:0] expected_val;
        @(posedge clk) disable iff (!rst_n)
        (1, expected_val = a_in + b_in) ##2 (sum_out == expected_val);
    endproperty
	
    ASSERT_LATENCY_2: assert property (p_latency_check)
                      else $error("SVA ERROR: Sai ket qua toan chặng (Latency 2 fail)!");

endinterface