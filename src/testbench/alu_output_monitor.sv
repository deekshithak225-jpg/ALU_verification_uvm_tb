class output_monitor extends uvm_monitor;
	`uvm_component_utils(output_monitor)
	uvm_analysis_port#(alu_seq_item) out_monitor_port;

	virtual alu_if vif;
         alu_seq_item fseq;

 function new(string name="output_monitor",uvm_component parent);
	super.new(name,parent);
 endfunction

 function void build_phase(uvm_phase phase);
	super.build_phase(phase);
   if(!uvm_config_db#(virtual alu_if)::get(this,"","vif",vif))
	`uvm_fatal(get_type_name(),"Obtaining virtual interface for Output_Monitor is Failed")
	out_monitor_port=new("out_monitor_port",this);
 endfunction

 function void connect_phase(uvm_phase phase);
	super.connect_phase(phase);

 endfunction

 task run_phase(uvm_phase phase);
	forever begin	 
	@(vif.out_mon_cb);
	fseq=alu_seq_item::type_id::create("fseq");
	  fseq.res=vif.out_mon_cb.res;
	  fseq.err=vif.out_mon_cb.err;
	  fseq.cout=vif.out_mon_cb.cout;
	  fseq.oflow=vif.out_mon_cb.oflow;
	  fseq.G = vif.out_mon_cb.G;
	  fseq.L = vif.out_mon_cb.L;
          fseq.E=vif.out_mon_cb.E;
        $display("[OUTPUT MONITOR]Time=%0t|Sampled DUT Outputs=>res=0x%0h |err=%0b|cout=%0b|oflow=%0b|G=%0b|L=%0b|E=%0b",$time,fseq.res,fseq.err, fseq.cout, fseq.oflow, fseq.G, fseq.L, fseq.E);
	out_monitor_port.write(fseq);
    end
 endtask

 endclass


