class adder_monitor;
    virtual adder_if vif;

    mailbox mon2scb;

    adder_transaction trans;

    function new(virtual adder_if vif, mailbox mon2scb);
        this.vif = vif;
        this.mon2scb = mon2scb;
    endfunction

    task main();
        $display("[Monitor] @%0t: Bat dau giam sat...", $time);
        
        forever begin
            trans = new();

            @(vif.mon_cb);
            
            if (vif.mon_cb.rst_n) begin
                trans.a_in    = vif.mon_cb.a_in;
                trans.b_in    = vif.mon_cb.b_in;
                trans.sum_out = vif.mon_cb.sum_out;
                
                mon2scb.put(trans.copy());
                
                // $display("[Monitor] @%0t: Captured A=%0d, B=%0d, Sum=%0d", $time, trans.a_in, trans.b_in, trans.sum_out);
            end
        end
    endtask

endclass