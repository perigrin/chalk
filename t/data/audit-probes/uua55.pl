my $x = "5 apples"; { no warnings; print $x + 0, " ", $x * 2, " ", -$x, " ", $x == 5 ? "e" : "n", "\n"; }
