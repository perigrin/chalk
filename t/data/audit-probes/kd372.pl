my %h = (k => 'ab'); my $n = 0; for my $e (my $x = $h{k}) { $n++; $e .= $n; print "$x\n" }
