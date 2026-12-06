sub f1 { 1 } my $c = main->can("zz") || \&f1; print $c == \&f1 ? "same" : "diff", "\n";
