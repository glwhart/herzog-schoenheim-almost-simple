LoadPackage("ClassicalMaximals");
Lg := function(arg) AppendTo(OUTFILE, Concatenation(List(arg, String)), "\n"); end;
for nq in [[3,8],[3,32],[3,64],[4,32],[5,8],[6,8],[11,13],[4,8],[3,128]] do
  QS := Size(SU(nq[1], nq[2]));
  f := function() return List(ClassicalMaximalsGeneric("U", nq[1], nq[2]), Size); end;
  r := CALL_WITH_CATCH(f, []);
  if r[1] = true then
    Lg("U", nq, " classes ", Length(r[2]), "  orders not dividing |SU|: ", Filtered(r[2], s -> QS mod s <> 0));
  else
    Lg("U", nq, " construction error");
  fi;
od;
for c in [1..9] do
  f := function() return List(ClassicalMaximalsGeneric("U", 3, 8, [c]), Size); end;
  r := CALL_WITH_CATCH(f, []);
  Lg("U3(8) class C", c, ": ", r);
od;
