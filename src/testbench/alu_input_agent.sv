class input_agent extends uvm_agent;
	`uvm_component_utils(input_agent)

  alu_driver dr_h;
  input_monitor mon_h;
  alu_sequencer sqr;

   function new(string name="input_agent",uvm_component parent);
	super.new(name,parent);
   endfunction

  function void build_phase(uvm_phase phase);
	super.build_phase(phase);

    mon_h=input_monitor::type_id::create("mon_h",this);

    if(get_is_active()==UVM_ACTIVE)
    begin
    dr_h=alu_driver::type_id::create("dr_h",this);
    sqr=alu_sequencer::type_id::create("sqr",this);
    end

  endfunction

 function void connect_phase(uvm_phase phase);
	if(get_is_active()==UVM_ACTIVE)
	    begin
		dr_h.seq_item_port.connect(sqr.seq_item_export);
	    end
 endfunction

 endclass

