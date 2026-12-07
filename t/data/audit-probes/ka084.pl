my %g; push $g{$_ % 2 ? 'odd' : 'even'}->@*, $_ for 1 .. 5; print join(" ", map { "$_:@{$g{$_}}" } sort keys %g), "\n";
