my %h = (k => 'ab'); my $x; for my $e (my $y = $x = $h{k}) { $e .= 'z'; print "$x $y\n" }
