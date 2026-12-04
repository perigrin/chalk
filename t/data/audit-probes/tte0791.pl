my @x = (1, 2); my $r = \@x; sub c { $x[0] = 9; "c" } print sprintf("%s|%s", $$r[0], c()), "\n";
