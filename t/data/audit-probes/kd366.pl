my %h = (k => 'ab'); for my $e (my $x = $h{k}) { $e .= 'z'; print length($x), "\n" }
