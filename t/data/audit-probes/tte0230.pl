my @x = (1, 2); my $i = 0; sub c { $i = 1; "c" } print sprintf("%s|%s", $x[$i], c()), "\n";
