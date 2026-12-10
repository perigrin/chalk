my %h = (k => 'ab'); for my $e ($h{k}) { $e .= 'z'; print "$h{k} " } print "$h{k}\n";
