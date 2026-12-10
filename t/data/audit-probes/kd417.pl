my %h = (k => 'ab'); my ($x, $y); for my $e (($x = $h{k}), ($y = $h{k})) { $e .= 'z'; print "$x $y\n" }
