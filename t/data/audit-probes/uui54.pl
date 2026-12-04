my $x = 7; sub g { $x } my @o; for $x (1..2) { push @o, g(); last } print "@o$x\n";
