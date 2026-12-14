#############################################################################
##
##  run_exact.g -- exact Ind(S) and J(S) - 1 for task TASK_INDEX (tasks.g)
##  by recursion over maximal subgroups (lib.g, no TomLib).
##  Expects T3SRC, OUTDIR, TASK_INDEX.
##
#############################################################################
Read(Concatenation(T3SRC, "/lib.g"));
Read(Concatenation(T3SRC, "/tasks.g"));

t := TASKS[TASK_INDEX];
id := TaskId(t);
n := t[4];
out := Concatenation(OUTDIR, "/exact_", String(TASK_INDEX), ".txt");
PrintTo(out, "");
LOG("exact for ", t[1], " order ", n);
t0 := Runtime();
r := SimpleMaxesByType(id, n);
GX := r.group;
chk := DataAboutSimpleGroup(GX).idSimple;
# (GAP names S_2m(q), q even, as B(m,q) = O_2m+1(q); the shortname agrees)
if (chk.series <> id.series or chk.parameter <> id.parameter)
   and chk.shortname <> id.shortname then
  Error("built ", chk, " instead of ", id);
fi;
O := SimpleOrders(GX);
ind := Reversed(List(O, d -> n / d));
J1 := JMinusOne(n, O);
EmitLine(out, "EXACT|", TASK_INDEX, "|", t[1], "|", n, "|", Length(ind), "|",
  J1, "|", Float(J1), "|", JoinStringsWithSeparator(List(ind, String), ","),
  "|", SIMPLE_SOURCE.(SimpleKey(GX)), "|", Runtime() - t0);
for k in RecNames(SIMPLE_SOURCE) do
  EmitLine(out, "SOURCE|", k, "|", SIMPLE_SOURCE.(k));
od;
EmitLine(out, "CALLS|", NCALLS);
LOG("finished ", t[1], "; J-1 = ", J1, " = ", Float(J1));
QUIT;
