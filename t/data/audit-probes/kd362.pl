my %h = (k => 'ab'); for my $e (my $x = $h{k}) { substr($e, 0, 1) = 'Z'; print "$x " } print "\n";
