class adder_generator;
    mailbox gen2drv;
    virtual adder_if vif;
    
    int loop_count;
    event ended;
    adder_transaction trans;

    function new(mailbox gen2drv, virtual adder_if vif);
        this.gen2drv = gen2drv;
        this.vif     = vif;
    endfunction

    task max_min();
        $display("[Generator] @%0t: Kich ban 1: Gia tri max min <<<", $time);
        
        trans = new(); trans.a_in = 8'hFF; trans.b_in = 8'hFF;
        gen2drv.put(trans.copy()); @(vif.drv_cb);

        trans = new(); trans.a_in = 8'hFF; trans.b_in = 8'h00;
        gen2drv.put(trans.copy()); @(vif.drv_cb);

        trans = new(); trans.a_in = 8'h00; trans.b_in = 8'h00;
        gen2drv.put(trans.copy()); @(vif.drv_cb);

        trans = new(); trans.a_in = 8'h00; trans.b_in = 8'hFF;
        gen2drv.put(trans.copy()); @(vif.drv_cb);
    endtask

    task dao_bit();
        $display("[Generator] @%0t: Kich ban 2: Dao bit (55/AA) <<<", $time);
        trans = new(); trans.a_in = 8'h55; trans.b_in = 8'hAA;
        gen2drv.put(trans.copy()); @(vif.drv_cb);
        
        trans = new(); trans.a_in = 8'hAA; trans.b_in = 8'h55;
        gen2drv.put(trans.copy()); @(vif.drv_cb);
    endtask

    task nhieu();
        $display("[Generator] @%0t: Kich ban 3: Nhieu (Glitch) <<<", $time);
        vif.a_in <= 8'h00;
        #2ns; 
        vif.a_in <= 8'hFF; 
        @(vif.drv_cb);
    endtask

    task reset_mid();
        $display("[Generator] @%0t: Kich ban 4: RESET MID-STREAM <<<", $time);
        trans = new(); trans.randomize();
        gen2drv.put(trans.copy());
        vif.drv_cb.rst_n <= 1'b0;
        repeat(2) @(vif.drv_cb);
        vif.drv_cb.rst_n <= 1'b1;
    endtask

    task xz();
        $display("[Generator] @%0t: Kich ban 5: X/Z <<<", $time);
        trans = new();
        trans.a_in = 8'bxxxx_xxxx; 
        trans.b_in = 8'bzzzz_zzzz;
        gen2drv.put(trans.copy());
        @(vif.drv_cb);
    endtask

    task random_test();
        $display("[Generator] @%0t: Kich ban 6: RANDOM (%0d packets) <<<", $time, loop_count);
        repeat(loop_count) begin
            trans = new();
            if(!trans.randomize()) $fatal("Randomize failed");
            gen2drv.put(trans.copy());
            @(vif.drv_cb);
        end
    endtask

    task main();
        $display("[Generator] @%0t: Bat dau thuc thi Test Plan", $time);
        
        max_min();
        dao_bit();
        nhieu();
        reset_mid();
        xz();
        random_test();

        repeat(5) @(vif.drv_cb);
        -> ended;
        $display("[Generator] @%0t: Hoan thanh toan bo kich ban", $time);
    endtask
endclass