my %h; my $k = 'a'; for (1 .. 3) { $h{$k} = $_; $k++ } print join(',', map { "$_$h{$_}" } sort keys %h), "\n";
