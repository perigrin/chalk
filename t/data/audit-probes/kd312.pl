my %h = (k => 'ab'); my $y = 'c'; for my $e ((my $x = $h{k}), $y) { $e .= 'z'; print "$x " } print "$y $h{k}\n";
