my $x = 1; sub c { do { $_ = 9 for $x; 0 }; "c" } print sprintf("%s|%s", $x, c()), "\n";
