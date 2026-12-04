my $x = 1; my $t; sub c { $t = 9; "c" } print sprintf("%s|%s", ($t = $x), c()), "\n";
