my $f = 1; my %h; if ($f) { %h = (a => 1, b => 2) } print join(",", map { "$_$h{$_}" } sort keys %h), "\n";
