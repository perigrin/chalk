my %h = (k => 'ab'); for my $e ($h{k}) { $e .= 'z'; last } print "$h{k}\n";
