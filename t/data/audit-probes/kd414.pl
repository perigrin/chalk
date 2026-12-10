my %h = (k => 'ab'); my $x; for my $e ($x = $h{k}) { $e .= 'z'; last } print "$x\n";
