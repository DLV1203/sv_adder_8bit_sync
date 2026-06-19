class adder_coverage;
    adder_transaction trans;

    covergroup cg_adder;
        option.per_instance = 1;

        cp_a: coverpoint trans.a_in {
            bins min_val = {8'h00};
            bins max_val = {8'hFF};
            bins others  = {[8'h01:8'hFE]};
        }

        cp_b: coverpoint trans.b_in {
            bins min_val = {8'h00};
            bins max_val = {8'hFF};
            bins others  = {[8'h01:8'hFE]};
        }

        cp_carry: coverpoint trans.sum_out[8] {
            bins no_carry = {1'b0};
            bins carry_out = {1'b1};
        }

        cross_a_b: cross cp_a, cp_b {
            ignore_bins others = binsof(cp_a.others) || binsof(cp_b.others);
        }
    endgroup

    function new();
        cg_adder = new();
    endfunction

    function void sample(adder_transaction t);
        this.trans = t;
        cg_adder.sample();
    endfunction

endclass