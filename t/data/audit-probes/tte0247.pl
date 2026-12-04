my @x = (1, 2); my $i = 0; sub c { $x[0] = 9; "c" } print sprintf("%s|%s", $x[$i], c()), "\n";
