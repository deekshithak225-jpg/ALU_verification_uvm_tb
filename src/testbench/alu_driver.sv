class alu_driver extends uvm_driver#(alu_seq_item);
	`uvm_component_utils(alu_driver)

virtual alu_if vif;
 function new(string name="alu_driver",uvm_component parent);
	super.new(name,parent);
 endfunction

 function void build_phase(uvm_phase phase);
	super.build_phase(phase);
   if(!uvm_config_db#(virtual alu_if)::get(this,"","vif",vif))
	`uvm_fatal(get_type_name(),"Obtaining Virtual Interface for Driver Failed")
 endfunction

 function void connect_phase(uvm_phase phase);
	super.connect_phase(phase);
 endfunction

task run_phase(uvm_phase phase);
alu_seq_item req;
vif.drv_cb.rst<=1;
vif.drv_cb.mode<=0;
vif.drv_cb.cmd<=0;
vif.drv_cb.OPA<=0;
vif.drv_cb.OPB<=0;
vif.drv_cb.inp_valid<=0;
vif.drv_cb.ce<=0;
vif.drv_cb.cin<=0;
@(vif.drv_cb);
vif.drv_cb.rst<=0;
@(vif.drv_cb);
forever begin
seq_item_port.get_next_item(req);
`uvm_info("DRIVER",$sformatf("Time=%0t ce=%0b mode=%0b cmd=4'b%04b OPA=%0h OPB=%0h cin=%0b  inp_valid='%0b ",$time,req.ce,req.mode,req.cmd,req.OPA,req.OPB,req.cin,req.inp_valid),UVM_MEDIUM)
vif.drv_cb.mode<=req.mode;
vif.drv_cb.cmd<=req.cmd;
vif.drv_cb.OPA<=req.OPA;
vif.drv_cb.OPB<=req.OPB;
vif.drv_cb.inp_valid<=req.inp_valid;
vif.drv_cb.ce<=req.ce;
vif.drv_cb.cin<=req.cin;
@( vif.drv_cb);
seq_item_port.item_done();
end
endtask
endclass


