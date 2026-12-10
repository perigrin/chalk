my %h = (k => 'ab'); my $x; my $y = 'c'; for my $e ($y, $x = $h{k}) { $e .= 'z'; print "$x $y\n" }
