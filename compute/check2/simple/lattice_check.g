#############################################################################
##
##  lattice_check.g -- full subgroup lattice of one simple group, given by
##  name in PROBE_NAME, with TomLib not loaded (cyclic extension method);
##  prints the timing and the set of subgroup orders.  Used as an extra check
##  of Task 1 for the large groups whose lattice in task2.g (on the socle of
##  the permutation representation of Aut(S)) was too slow: run as
##  lattice_check.sbatch (jobs 15917453 and 15921104; output in
##  logs/probe3_*.out and logs/probe5_*.out on the cluster).  It also times
##  AutomorphismGroup.
##
#############################################################################
LoadPackage("ClassicalMaximals" : OnlyNeeded);
MakeReadWriteGlobal("TomDataMaxesAlmostSimple");
TomDataMaxesAlmostSimple := function(G) return fail; end;
name := ValueGlobal("PROBE_NAME");
S := SimpleGroup(name);
Print(name, " size ", Size(S), " degree ", NrMovedPoints(S), "\n");
t := Runtime();
A := AutomorphismGroup(S);
Print(name, " AutomorphismGroup time ", Runtime()-t, " ms, |A|/|S| = ", Size(A)/Size(S), "\n");
t := Runtime();
iso := IsomorphismPermGroup(A);
P := Image(iso);
Print(name, " perm rep of Aut time ", Runtime()-t, " ms, degree ", NrMovedPoints(P), "\n");
t := Runtime();
iso2 := SmallerDegreePermutationRepresentation(P);
P2 := Image(iso2);
Print(name, " smaller degree time ", Runtime()-t, " ms, degree ", NrMovedPoints(P2), "\n");
t := Runtime();
c := ConjugacyClassesSubgroups(S);
Print(name, " lattice of S time ", Runtime()-t, " ms, classes ", Length(c), "\n");
Print(name, " orders ", Set(List(c, x -> Size(Representative(x)))), "\n");
QUIT;
