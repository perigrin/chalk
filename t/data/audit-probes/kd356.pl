my %h = (k => 'ab'); for my $e (my $x = $h{k}) { $x .= 'y'; print "$e " } print "$h{k}\n";
