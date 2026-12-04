sub f1 { 1 } my $r = main->can("f1"); print "$r" eq "" . \&f1 ? "same" : "diff", $r eq \&f1 ? "same" : "diff", "\n";
