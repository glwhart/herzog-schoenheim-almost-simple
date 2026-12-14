Read("ind.g");
for t in [["A5",AlternatingGroup(5)],["L2(7)",PSL(2,7)],["A6",AlternatingGroup(6)],["L2(8)",PSL(2,8)],["A7",AlternatingGroup(7)]] do
  a := IndByMaxes(t[2]); b := IndFromTom(TableOfMarks(t[1]));
  AppendTo("val.out",t[1]," ",a=b," J=",JofInd(a),"\n");
od;
AppendTo("val.out",Filtered(AllLibTomNames(),n->n in ["M11","M12","M22","M23","J1","J2","J3","HS","McL","M24"]),"\n");
