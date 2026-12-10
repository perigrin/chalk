my %h = (k => 'ab'); for my $e (my $x = $h{k}) { $e .= 'z'; $x .= 'y'; print "$e $x " } print "$h{k}\n";
