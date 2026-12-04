my $x = 1; my $r = \$x; sub c { $$r = 9; "c" } print sprintf("%s|%s", $x, c()), "\n";
