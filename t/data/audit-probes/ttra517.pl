my $r = [1, 2]; sub c { $_++ for @$r; "c" } print sprintf("%s-%s-%s", @$r, c(), "z"), "\n";
