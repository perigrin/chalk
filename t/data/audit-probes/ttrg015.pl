sub f1 { 1 } my $a = \&f1; no warnings; *f1 = sub { 2 }; print $a == \&f1 ? "same" : "diff", f1(), $a->(), "\n";
