my %h = (k => 'ab'); for my $e ($h{k}) { substr($e, 0, 1) = 'X'; print "$h{k} " } print "$h{k}\n";
