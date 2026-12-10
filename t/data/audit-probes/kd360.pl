my %h = (a => 'p', b => 'q'); for my $e (my @l = ($h{a}, $h{b})) { $e .= 'z'; print "@l " } print "\n";
