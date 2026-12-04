my $x = 1; my $cf = sub { $x }; sub c { $x = 9; "c" } print sprintf("%s|%s", $cf->(), c()), "\n";
