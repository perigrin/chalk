my %h = (k => 'ab'); my $x; my $y = 'c'; for my $e ($x = $h{k}, $y) { $e .= 'z' } print "$x $y\n";
