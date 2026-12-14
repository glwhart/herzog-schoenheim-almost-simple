Read("tight.g");
t0:=Runtime();
G:=PSL(3,13);; G:=Image(SmallerDegreePermutationRepresentation(G));;
Print(Size(G),"\n");
Ms:=MaximalSubgroupClassReps(G);;
for M in Ms do Print(Size(M)," ",Size(G)/Size(M),"\n"); od;
Print(Runtime()-t0,"ms\n");
