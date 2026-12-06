my $r = [1, 2]; sub c { $r->[1] = 9; "c" } print sprintf("%s-%s-%s", @$r, c(), "z"), "\n";
