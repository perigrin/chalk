my %h = (k => 'ab'); my $x; for my $e ($x = $h{k}) { $e .= 'z' } for my $e ($x) { print "$e\n" }
