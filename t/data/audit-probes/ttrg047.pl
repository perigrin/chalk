package P; sub m { 1 } package main; my $o = bless {}, "P"; my %d = (m => P->can("m")); print $d{m} == \&P::m ? "same" : "diff", $d{m}->($o), "\n";
