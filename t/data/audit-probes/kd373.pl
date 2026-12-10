my %h = (k => 'ab'); for my $e (my $x = $h{k}) { for my $f ($e) { $f .= 'z' } print "$x\n" }
