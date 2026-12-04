my $x = 1; sub c { $x = 9; "c" } print sprintf("%s|%s", ($x .= "a"), c()), "\n";
