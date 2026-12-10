my %h = (k => 'ab'); my @o; for my $e (my $x = $h{k}) { $e .= 'z'; push @o, $x } print "@o\n";
