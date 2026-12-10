my %h = (k => 'ab'); our $X; for my $e ($X = $h{k}) { $e .= 'z' } print "$X $h{k}\n";
