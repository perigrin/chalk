sub f1 { 1 } my $c = \&f1; *f2 = $c; print $c == \&f2 ? "same" : "diff", f2(), "\n";
