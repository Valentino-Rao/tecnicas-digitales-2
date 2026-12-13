# Makefile - TP8 Tecnicas Digitales II
# Simulacion con Icarus Verilog (iverilog/vvp) y formas de onda para GTKWave.
#
#   make            ensambla los programas y corre todas las simulaciones
#   make programas  solo ensambla los .asm (necesita arm-none-eabi-as)
#   make sim        solo simula (los .dat ya estan generados)
#   make clean      borra los resultados
#
# Resultados en resultados/: un .log y un .vcd por simulacion.

IVERILOG = iverilog -g2012
VVP      = vvp -n
AS       = arm-none-eabi-as -march=armv4 -mlittle-endian
OBJCOPY  = arm-none-eabi-objcopy
OBJDUMP  = arm-none-eabi-objdump

P1   = parte1_original
P2   = parte2_modificado
PRG  = $(P2)/programas
RES  = resultados

SRC1 = $(P1)/arm_single.sv $(P1)/alu.sv $(P1)/tb_parte1.sv
SRC2 = $(P2)/arm_single_tp8.sv $(P2)/alu_tp8.sv $(P2)/shifter.sv $(P2)/tb_tp8.sv

.PHONY: all programas sim clean

all: programas sim

# ---------------------------------------------------------------- programas
programas: $(PRG)/memfile2.dat $(PRG)/memfile3.dat

$(PRG)/%.dat: $(PRG)/%.asm
	$(AS) -o $(PRG)/$*.o $<
	$(OBJCOPY) -O binary $(PRG)/$*.o $(PRG)/$*.bin
	od -An -tx4 -v -w4 $(PRG)/$*.bin | tr -d ' ' | tr a-f A-F > $@
	$(OBJDUMP) -d $(PRG)/$*.o > $(PRG)/$*.lst
	rm -f $(PRG)/$*.o $(PRG)/$*.bin

# ---------------------------------------------------------------- simulacion
sim: $(RES)/parte1_original.log $(RES)/shifter.log $(RES)/tp8_memfile.log \
     $(RES)/tp8_memfile2.log $(RES)/tp8_memfile3.log

$(RES):
	mkdir -p $(RES)

# Puntos 1 y 2: procesador original con el programa original
$(RES)/parte1_original.log: $(SRC1) $(P1)/memfile.dat | $(RES)
	$(IVERILOG) -s tb_parte1 -o $(RES)/parte1.vvp $(SRC1)
	cd $(P1) && $(VVP) ../$(RES)/parte1.vvp | tee ../$@
	mv $(P1)/tp8_parte1.vcd $(RES)/

# Punto 4: procesador modificado con los tres programas
$(RES)/tp8_%.log: $(SRC2) $(PRG)/%.dat $(PRG)/%.exp | $(RES)
	$(IVERILOG) -s tb_tp8 \
	  -Ptb_tp8.MEMFILE=\"$(PRG)/$*.dat\" \
	  -Ptb_tp8.EXPFILE=\"$(PRG)/$*.exp\" \
	  -Ptb_tp8.VCDFILE=\"$(RES)/tp8_$*.vcd\" \
	  -o $(RES)/tp8_$*.vvp $(SRC2)
	$(VVP) $(RES)/tp8_$*.vvp | tee $@

clean:
	rm -rf $(RES)

# Prueba exhaustiva del shifter solo
$(RES)/shifter.log: $(P2)/shifter.sv $(P2)/tb_shifter.sv | $(RES)
	$(IVERILOG) -s tb_shifter -o $(RES)/shifter.vvp $(P2)/shifter.sv $(P2)/tb_shifter.sv
	$(VVP) $(RES)/shifter.vvp | tee $@
