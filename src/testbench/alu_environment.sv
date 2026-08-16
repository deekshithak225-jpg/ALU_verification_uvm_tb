class alu_environment extends uvm_env;
	`uvm_component_utils(alu_environment)
 
 input_agent in_agt;
 output_agent out_agt;
 alu_scoreboard sb_h;
 alu_subscriber sub_h;

 function new(string name="alu_environment",uvm_component parent);
	super.new(name,parent);
   endfunction

 function void build_phase(uvm_phase phase);
	super.build_phase(phase);
  in_agt=input_agent::type_id::create("in_agt",this);
  out_agt=output_agent::type_id::create("out_agt",this);
  sb_h=alu_scoreboard::type_id::create("sb_h",this);
  sub_h=alu_subscriber::type_id::create("sub_h",this);
 endfunction

 function void connect_phase(uvm_phase phase);
	super.connect_phase(phase);
	in_agt.mon_h.inp_monitor_port.connect(sb_h.input_fifo.analysis_export);
	out_agt.mon_h.out_monitor_port.connect(sb_h.output_fifo.analysis_export);
        in_agt.mon_h.inp_monitor_port.connect(sub_h.analysis_export);
        out_agt.mon_h.out_monitor_port.connect(sub_h.analysis_export);
 endfunction

endclass
  

	
  


