
class alu_test extends uvm_test;
	`uvm_component_utils(alu_test)

 alu_environment env;

 function new(string name="test",uvm_component parent);
	super.new(name,parent);
 endfunction

 function void build_phase(uvm_phase phase);
	super.build_phase(phase);
  uvm_config_db#(uvm_active_passive_enum)::set(this,"in_agt","is_Active",UVM_ACTIVE);
  uvm_config_db#(uvm_active_passive_enum)::set(this,"out_agt","is_passive",UVM_PASSIVE);
  env=alu_environment::type_id::create("env",this);
 endfunction

 function void end_of_elaboration_phase(uvm_phase phase);
  super.end_of_elaboration_phase(phase);
   uvm_top.print_topology();
endfunction
endclass


class test1 extends alu_test;
	`uvm_component_utils(test1)
       alu_arith_seq s1;
       alu_logic_seq s2;
       in_val iv;

 function new(string name="test1",uvm_component parent);
	super.new(name,parent);
 endfunction


 function void build_phase(uvm_phase phase);
	super.build_phase(phase);
 endfunction


 task run_phase(uvm_phase phase);
	phase.raise_objection(this);
	s1=alu_arith_seq::type_id::create("s1");
        s1.start(env.in_agt.sqr);
	s2=alu_logic_seq::type_id::create("s2");
        s2.start(env.in_agt.sqr);
      iv=in_val::type_id::create("iv");
        iv.start(env.in_agt.sqr);
         #10;	 
	phase.drop_objection(this);
 endtask
endclass
 


