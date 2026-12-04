my $x = 1; sub c { $x .= "z"; "c" } print sprintf("%s|%s", $x, c()), "\n";
