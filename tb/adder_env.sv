class adder_env;
    adder_generator  gen;
    adder_driver     drv;
    adder_monitor    mon;
    adder_scoreboard scb;
    adder_coverage   cov;

    mailbox gen2drv;
    mailbox mon2scb;

    virtual adder_if vif;

    function new(virtual adder_if vif);
        this.vif = vif;
        
        gen2drv = new();
        mon2scb = new();

        gen = new(gen2drv, vif);       
        drv = new(vif, gen2drv);
        mon = new(vif, mon2scb);
        scb = new(mon2scb);
        cov = new();
    endfunction

    task run();
        drv.reset();

        fork
            gen.main();
            drv.main();
            mon.main();
            scb.main();
            
            forever begin
                adder_transaction t_cov;
                mon2scb.peek(t_cov); 
                cov.sample(t_cov);
                @(vif.mon_cb); 
            end
        join_any
        
        wait(gen.ended.triggered);       
        wait(scb.total_count >= (gen.loop_count - 2));         
        disable fork;
        
        repeat(5) @(vif.mon_cb);
        
        $display("\n---------------------------------------");
        $display("          VERIFICATION REPORT          ");
        $display("---------------------------------------");
        $display("So luong : %0d", scb.total_count);
        $display("Pass : %0d", scb.pass_count);
        $display("Fail : %0d", scb.fail_count);
        $display("---------------------------------------");
        $display("FUNCTIONAL COVERAGE : %0.2f%%", cov.cg_adder.get_inst_coverage());
        $display("---------------------------------------\n");
        
        $finish;
    endtask
endclass