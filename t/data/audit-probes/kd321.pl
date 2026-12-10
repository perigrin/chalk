my %h = (k => 'ab'); my $x; for my $e ($x = $h{k}) { last if $e .= 'z' } print "$x\n";
