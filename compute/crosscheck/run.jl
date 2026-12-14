using GAP
# julia run.jl SCRIPT OUTFILE "GAP assignments;"
GAP.evalstr("OUTFILE := \"$(ARGS[2])\";")
GAP.evalstr(ARGS[3])
GAP.evalstr("Read(\"$(ARGS[1])\");")
