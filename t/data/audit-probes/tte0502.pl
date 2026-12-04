my $x = 1; sub c { $x = 9; "c" } print sprintf("%s|%s", ($x && $x), c()), "\n";
