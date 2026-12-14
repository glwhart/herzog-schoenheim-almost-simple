#############################################################################
##
##  run_bound.g -- upper bound on J(S) - 1 for task TASK_INDEX (tasks.g),
##  at depth 0 and depth 1 (see bound.g).  Expects T3SRC, OUTDIR, TASK_INDEX.
##
#############################################################################
Read(Concatenation(T3SRC, "/lib.g"));
Read(Concatenation(T3SRC, "/bound.g"));
Read(Concatenation(T3SRC, "/tasks.g"));

t := TASKS[TASK_INDEX];
id := TaskId(t);
n := t[4];
out := Concatenation(OUTDIR, "/bound_", String(TASK_INDEX), ".txt");
PrintTo(out, "");
LOG("bound for ", t[1], " order ", n);
t0 := Runtime();
r := GetSimpleMaxes(id, n);
# the group built from the maxes must be the group we asked for
chk := DataAboutSimpleGroup(r.group).idSimple;
# (GAP names S_2m(q), q even, as B(m,q) = O_2m+1(q); the shortname agrees)
if (chk.series <> id.series or chk.parameter <> id.parameter)
   and chk.shortname <> id.shortname then
  Error("built ", chk, " instead of ", id);
fi;
EmitLine(out, "GROUP|", TASK_INDEX, "|", t[1], "|", n, "|", Length(r.maxes),
  "|", r.check, "|", Runtime() - t0);
EmitLine(out, "MAXORDERS|", JoinStringsWithSeparator(List(r.maxes,
  M -> String(Size(M))), ","));
for depth in [ 0, 1 ] do
  t1 := Runtime();
  b := TopBound(n, r.maxes, depth);
  for row in b.rows do
    EmitLine(out, "MAX|", depth, "|", row[1], "|",
      ReplacedString(ReplacedString(String(row[2]), " ", ""), "\n", ""),
      "|", row[3], "|", Float(row[4]), "|", row[5]);
  od;
  EmitLine(out, "BOUND|", depth, "|", t[1], "|", b.union, "|", Float(b.union),
    "|", b.sum, "|", Float(b.sum), "|", b.nU, "|", Runtime() - t1);
  LOG(t[1], " depth ", depth, ": union bound ", Float(b.union),
      ", sum bound ", Float(b.sum));
od;
for x in SUPLOG do
  EmitLine(out, "INNER|", JoinStringsWithSeparator(List(x, y ->
    ReplacedString(ReplacedString(String(y), "\n", ""), "|", "/")), "|"));
od;
EmitLine(out, "DONE|", Runtime() - t0);
QUIT;
