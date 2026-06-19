class adder_transaction;
    rand logic [7:0] a_in;
    rand logic [7:0] b_in;
    
    logic [8:0] sum_out;

    constraint c_corner {
        a_in dist {8'hFF :/ 10, [8'h01:8'hFE] :/ 80, 8'h00 :/ 10};
        b_in dist {8'hFF :/ 10, [8'h01:8'hFE] :/ 80, 8'h00 :/ 10};
    }

    function adder_transaction copy();
        adder_transaction tmp = new();
        tmp.a_in    = this.a_in;
        tmp.b_in    = this.b_in;
        tmp.sum_out = this.sum_out;
        return tmp;
    endfunction
endclass
