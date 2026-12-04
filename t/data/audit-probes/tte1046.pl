my $x = 1; my $y = 5; sub c { ($x, $y) = ($y, $x); "c" } print sprintf("%s|%s", $x, c()), "\n";
