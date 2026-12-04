my $x = 0; sub c { $x ||= 5; "c" } print sprintf("%s|%s", $x, c()), "\n";
