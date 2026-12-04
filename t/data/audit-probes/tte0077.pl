my $x = "ab"; sub c { chop($x); "c" } print sprintf("%s|%s", $x, c()), "\n";
