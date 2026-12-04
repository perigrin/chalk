sub f1 { 1 } my $r = main->can("f1"); my $s = main->can("f1"); print $r == $s ? "same" : "diff", $r->() == $s->() ? "eqv" : "nev", "\n";
