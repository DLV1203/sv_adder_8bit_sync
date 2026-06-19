class adder_scoreboard;
    mailbox mon2scb;
    
    int expected_queue[$];
    
    int total_count = 0;
    int pass_count  = 0;
    int fail_count  = 0;

    function new(mailbox mon2scb);
        this.mon2scb = mon2scb;
    endfunction

    task main();
        adder_transaction trans;
        logic [8:0] expected_sum;

        $display("[Scoreboard] @%0t: Bat dau kiem tra...", $time);

        forever begin
            mon2scb.get(trans);
            
            expected_sum = trans.a_in + trans.b_in;
            expected_queue.push_back(expected_sum);

            if (expected_queue.size() > 2) begin
                logic [8:0] ref_data;
                ref_data = expected_queue.pop_front();
                
                total_count++;
                
                if (ref_data === trans.sum_out) begin
                    pass_count++;
                    // $display("[Scoreboard] @%0t PASS: Ket qua=%0d", $time, trans.sum_out);
                end else begin
                    fail_count++;
                    $error("[Scoreboard] FAIL! @%0t: Thuc te=%0d, Ky vong=%0d", 
                            $time, trans.sum_out, ref_data);
                end
            end
        end
    endtask

endclass