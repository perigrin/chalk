my $f = 1; my %h; @h{qw(a b)} = (7, 8) if $f; print join(",", map { "$_$h{$_}" } sort keys %h), "\n";
