using GAP
GAP.evalstr("LoadPackage(\"tomlib\");LoadPackage(\"ctbllib\");LoadPackage(\"ClassicalMaximals\");")
GAP.evalstr("OUTFILE:=\"$(ARGS[2])\";DEPTH:=$(length(ARGS)>=4 ? ARGS[4] : "2");CASELIST:=SplitString(\"$(ARGS[3])\",\",\");")
GAP.evalstr("Read(\"$(ARGS[1])\");")
