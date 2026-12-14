# GAP 4.16 library bug: TomDataMaxesAlmostSimple can error (IsomorphismGroups(a, fail)). Fall back to "fail" so other methods run.
_origTDM := TomDataMaxesAlmostSimple;
MakeReadWriteGlobal("TomDataMaxesAlmostSimple");
TomDataMaxesAlmostSimple := function(G)
  local r;
  r := CALL_WITH_CATCH(_origTDM, [G]);
  if r[1] = true then return r[2]; fi;
  return fail;
end;
