sub ctx { return wantarray ? "L" : "S" } my @r = (ctx(), scalar(ctx())); my %h = (a => ctx()); print "@r$h{a}", ctx() . "", "\n";
