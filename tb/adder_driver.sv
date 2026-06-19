	class adder_driver;
		virtual adder_if vif;

		mailbox gen2drv;

		adder_transaction trans;

		function new(virtual adder_if vif, mailbox gen2drv);
			this.vif = vif;
			this.gen2drv = gen2drv;
		endfunction

		task reset();
			$display("[Driver] @%0t: Bat dau Reset...", $time);
			vif.rst_n <= 1'b0;
			vif.drv_cb.a_in  <= 8'h0;
			vif.drv_cb.b_in  <= 8'h0;
			repeat(3) @(vif.drv_cb);
			vif.drv_cb.rst_n <= 1'b1;
			$display("[Driver] @%0t: Reset xong.", $time);
		endtask

		task main();
			forever begin

				gen2drv.get(trans);
				
				@(vif.drv_cb);
				
				vif.drv_cb.a_in <= trans.a_in;
				vif.drv_cb.b_in <= trans.b_in;
				
				//$display("[Driver] @%0t: A=%0d, B=%0d", $time, trans.a_in, trans.b_in);
				
			end
		endtask

	endclass
