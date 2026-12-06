my $r = [1, 2]; sub c { push @$r, 9; "c" } print sprintf("%s-%s-%s", @$r, c(), "z"), "\n";
