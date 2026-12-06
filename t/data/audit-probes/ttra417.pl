my $x = 1; sub c { $x = 9; "c" } print sprintf("%s-%s-%s", $x, c(), "z"), "\n";
