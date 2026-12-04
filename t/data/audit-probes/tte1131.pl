my $x = 1; my $r = \$x; sub c { $$r++; "c" } print sprintf("%s|%s", $x, c()), "\n";
