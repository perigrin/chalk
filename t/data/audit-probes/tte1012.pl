my $x = 1; sub c { undef($x); "c" } print sprintf("%s|%s", $x, c()), "\n";
