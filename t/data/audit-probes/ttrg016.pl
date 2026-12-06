sub f1 { 1 } my $a = main->can("f1"); no warnings; *f1 = sub { 2 }; print $a == main->can("f1") ? "same" : "diff", "\n";
