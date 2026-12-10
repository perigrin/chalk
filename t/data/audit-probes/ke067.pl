my %h = (k => 'ab'); sub g { for my $e ($h{k}) { $e .= 'z'; return $h{k} } } print g(), " $h{k}\n";
