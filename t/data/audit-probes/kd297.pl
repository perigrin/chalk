my %h = (k => 'ab'); for my $e (my $x = $h{k}) { chop $e; print "$x " } print "$h{k}\n";
