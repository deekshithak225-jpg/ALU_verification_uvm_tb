class alu_seq_item extends uvm_sequence_item;
      `uvm_object_utils(alu_seq_item)
rand bit[7:0]OPA;
rand bit[7:0]OPB;
rand bit[1:0]inp_valid;
rand bit[3:0]cmd;
rand bit mode,cin,ce;
logic [8:0]res;
logic rst,err,oflow,cout,G,E,L;
 
constraint c0{ce dist{1:=90};}
constraint c1{OPA inside {[1:255]};}
constraint c2{OPB inside {[1:255]};}
constraint c3{inp_valid dist {2'b00 :=5, 2'b01 :=5, 2'b10 :=5, 2'b11 :=500};}
constraint c4{mode dist{1'b1:=5,1'b0:=5};}
constraint c5{if(mode==1)
	           cmd<11;
	      else
		   cmd<14;}
 constraint c6{cin dist{1:=5,0:=5};}
 function new(string name="alu_seq_item");
	super.new(name);
 endfunction

/*`uvm_object_utils_begin(alu_seq_item)
`uvm_field_int(OPA,UVM_ALL_ON)
`uvm_field_int(OPB,UVM_ALL_ON)
`uvm_field_int(ce,UVM_ALL_ON)
`uvm_field_int(mode,UVM_ALL_ON)
`uvm_field_int(cmd,UVM_ALL_ON)
`uvm_field_int(inp_valid,UVM_ALL_ON)
`uvm_object_utils_end*/
 endclass 

