my $r = {}; @$r{qw(a b)} = (1, 2); $r->@{qw(c d)} = (3, 4); print join(',', map { "$_$r->{$_}" } sort keys %$r), "\n";
