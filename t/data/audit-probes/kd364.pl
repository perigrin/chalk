my %h = (k => 'ab'); for my $e (my $x = $h{k}) { chomp $e; $e .= 'z'; print "$x " } print "\n";
