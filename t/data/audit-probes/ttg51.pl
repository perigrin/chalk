my $x = "5 apples"; { no warnings; print $x + 5, " ", $x * 2, " ", $x . 5, " ", $x == 5 ? "e" : "n", " ", $x eq "5" ? "e" : "n", "\n"; }
