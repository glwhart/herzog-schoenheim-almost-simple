Read("ind.g");
Fr := function(x) return Concatenation(String(NumeratorRat(x)),"/",String(DenominatorRat(x))); end;
out := [["M11",1],["M12",2],["M22",2],["M23",1],["M24",1],["J1",1],["J2",2],["J3",2],["HS",2],["McL",2]];
for t in out do
  tom := TableOfMarks(t[1]); I := IndFromTom(tom); J := JofInd(I);
  Gname := Concatenation(t[1],".2");
  AppendTo("res_spor.tsv","S\t",t[1],"\t",OrdersTom(tom)[Length(OrdersTom(tom))]," \t",Fr(J),"\t",Float(J),"\t",t[2],"\t",Length(I),"\tminindex>1=",Minimum(Difference(I,[1])),"\ttom(S.2)=",Gname in AllLibTomNames(),"\n");
  if t[2]=2 then
    crude := 2*(J-1);
    AppendTo("res_spor.tsv","G\t",t[1],"\t",Gname,"\t2*(J-1)=",Fr(crude),"\t",Float(crude),"\t",crude<1,"\n");
  else
    AppendTo("res_spor.tsv","G\t",t[1],"\t",t[1],"\tcrude=",Fr(J-1),"\t",Float(J-1),"\t",J-1<1,"\n");
  fi;
od;
# cross-check maxes vs tom
for pr in [["M11",MathieuGroup(11)],["M12",MathieuGroup(12)],["M22",MathieuGroup(22)],["M23",MathieuGroup(23)]] do
  AppendTo("res_spor.tsv","CHECK\t",pr[1],"\t",IndByMaxes(pr[2])=IndFromTom(TableOfMarks(pr[1])),"\n");
od;
