#############################################################################
##
##  task1.g -- Ind(S) and J(S)-1 for one simple group, by recursion over
##  maximal subgroups (see lib.g).  Expects TASK_INDEX (1..102) and OUTDIR
##  to be bound.  Groups 1..97 are AllSmallNonabelianSimpleGroups([1..10^7])
##  in GAP's order; 98..102 are M23, M24, J3, HS, McL (from AtlasRep).
##
#############################################################################
Read(Concatenation(WORKDIR, "/lib.g"));

LIST := AllSmallNonabelianSimpleGroups([1..10^7]);
if Length(LIST) <> 97 then Error("expected 97 simple groups, got ", Length(LIST)); fi;
SPOR := [ "M23", "M24", "J3", "HS", "McL" ];

if TASK_INDEX <= Length(LIST) then
  S := LIST[TASK_INDEX];
else
  S := AtlasGroup(SPOR[TASK_INDEX - Length(LIST)], IsPermGroup, true);
fi;
id := DataAboutSimpleGroup(S).idSimple;
n := Size(S);
LOG("task1 index ", TASK_INDEX, " group ", id.shortname, " order ", n);
t0 := Runtime();
O := SimpleOrders(S);
ind := Reversed(List(O, d -> n / d));
J1 := JMinusOne(n, O);
dt := Runtime() - t0;
out := Concatenation(OUTDIR, "/task1_", String(TASK_INDEX), ".txt");
PrintTo(out, "");
EmitLine(out, "TASK1|", TASK_INDEX, "|", id.shortname, "|", n, "|",
  Length(ind), "|", J1, "|", JoinStringsWithSeparator(List(ind, String), ","),
  "|", SIMPLE_SOURCE.(SimpleKey(S)), "|", dt);
for k in RecNames(SIMPLE_SOURCE) do
  EmitLine(out, "SOURCE|", k, "|", SIMPLE_SOURCE.(k));
od;
EmitLine(out, "CALLS|", NCALLS);
LOG("finished ", id.shortname, " in ", dt, " ms; J-1 = ", J1);
QUIT;
