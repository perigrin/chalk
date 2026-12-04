my $f = 1; my %h = (a => 1, b => 2) if $f; print join(",", map { "$_$h{$_}" } sort keys %h), "\n";
