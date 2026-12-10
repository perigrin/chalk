my %h = (k => 'ab'); for my $e (my $x = $h{k}) { $e .= 'z' if 1; print "$x\n" }
