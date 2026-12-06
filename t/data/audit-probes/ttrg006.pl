sub f1 { 1 } my $n = "f1"; print \&f1 == main->can($n) ? "same" : "diff", "\n";
