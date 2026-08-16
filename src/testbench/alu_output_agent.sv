class output_agent extends uvm_agent;
        `uvm_component_utils(output_agent)

  output_monitor mon_h;

   function new(string name="input_agent",uvm_component parent);
        super.new(name,parent);
   endfunction

  function void build_phase(uvm_phase phase);
        super.build_phase(phase);
    mon_h=output_monitor::type_id::create("mon_h",this);
  endfunction
 endclass

