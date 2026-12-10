my %h = (k => 'ab'); my $x = 'q'; for my $e ($x ||= $h{k}) { $e .= 'z' } print "$x\n";
