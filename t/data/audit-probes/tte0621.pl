my $x = 1; sub c { $x = 9; "c" } print sprintf("%s|%s", ($x += 1), c()), "\n";
