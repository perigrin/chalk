my $x = 1; sub c { $x++; "c" } print sprintf("%s|%s", $x, c()), "\n";
