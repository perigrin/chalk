sub g { my $f = shift; my @e; @e = (7, 8) if $f; "@e" } print g(1), "|", g(0), "\n";
