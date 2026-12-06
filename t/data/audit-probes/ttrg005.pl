sub f1 { 1 } my $n = "f1"; print \&f1 == \&$n ? "same" : "diff", "\n";
