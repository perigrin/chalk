my %h = (k => 'ab'); for my $e ($h{k}) { $e .= 'z'; my $t = $h{k}; $e .= 'y'; print "$t $h{k} " } print "$h{k}\n";
