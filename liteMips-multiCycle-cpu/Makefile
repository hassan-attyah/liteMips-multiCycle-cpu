test:
	iverilog -o builds/$(MOD)_sim rtl/*.v tb/$(MOD)_tb.v
	vvp builds/$(MOD)_sim

wave:
	gtkwave waves/$(MOD)_wave.vcd

clean:
	rm -f builds/* waves/*
