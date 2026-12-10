my %h = (k => 'ab'); OUTER: for my $i (1, 2) { for my $e ($h{k}) { $e .= $i; last OUTER } } print "$h{k}\n";
