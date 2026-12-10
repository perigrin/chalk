my %h = (k => 'ab'); OUTER: for my $i (1, 2) { for my $e ($h{k}) { $e .= $i; next OUTER } } print "$h{k}\n";
