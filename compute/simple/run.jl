using GAP
GAP.evalstr("LoadPackage(\"tomlib\");LoadPackage(\"ctbllib\");")
GAP.evalstr("LO:=$(ARGS[2]);HI:=$(ARGS[3]);OUTFILE:=\"$(ARGS[4])\";")
GAP.evalstr("Read(\"$(ARGS[1])\");")
