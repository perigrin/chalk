sub g { my $f = shift; my @e; if ($f) { @e = (0) x 2 } return @e } print join(",", g(1)), "|", join(",", g(0)), "\n";
