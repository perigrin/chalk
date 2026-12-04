my $r = {a => 1}; sub c { $r->{a} = 9; "c" } print sprintf("%s|%s", $r->{a}, c()), "\n";
