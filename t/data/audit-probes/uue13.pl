my $n = 0; my $last; for my $i (1..5) { next if $i % 2; $last = $i; $n++ } print "$n$last\n";
