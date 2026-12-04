my $x = 1; my $z = 0; sub c { $x = 9; "c" } print sprintf("%s|%s", ($z || $x), c()), "\n";
