my @rows = ([1, -2], [-3, 4]); for my $r (@rows) { for (@$r) { $_ = 0 if $_ < 0 } } print join(';', map { "@$_" } @rows), "\n";
