class input_monitor extends uvm_monitor;
	`uvm_component_utils(input_monitor)
	uvm_analysis_port#(alu_seq_item) inp_monitor_port;
	virtual alu_if vif;

 function new(string name="input_monitor",uvm_component parent);
	super.new(name,parent);
 endfunction

 function void build_phase(uvm_phase phase);
	super.build_phase(phase);
        if(!uvm_config_db#(virtual alu_if)::get(this,"","vif",vif))
	 `uvm_fatal(get_type_name(),"Obtaining virtual interface for Input_Monitor Getting Failed")
	inp_monitor_port=new("inp_monitor_port",this);
 endfunction

 task run_phase(uvm_phase phase);
  forever begin
  alu_seq_item fseq; 
@(vif.in_mon_cb);
fseq=alu_seq_item::type_id::create("fseq");
fseq.rst=vif.in_mon_cb.rst;
fseq.mode=vif.in_mon_cb.mode;
fseq.ce=vif.in_mon_cb.ce;
fseq.cmd=vif.in_mon_cb.cmd;
fseq.OPA=vif.in_mon_cb.OPA;
fseq.OPB=vif.in_mon_cb.OPB;
fseq.cin=vif.in_mon_cb.cin;
fseq.inp_valid=vif.in_mon_cb.inp_valid;
$display("[INPUT MONITOR] Time=%0t|Sampled Inputs => rst=%0b | mode=%0b | ce=%0b | cmd=4'b%04b | inp_valid=2'b%02b | OPA=0x%0h | OPB=0x%0h | cin=%0b",$time,fseq.rst,fseq.mode,fseq.ce,fseq.cmd,fseq.inp_valid,fseq.OPA,fseq.OPB,fseq.cin);
inp_monitor_port.write(fseq);
end
 endtask
endclass


