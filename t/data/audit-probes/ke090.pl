my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { $e .= 'z'; print "$h{a}$h{b} " } print "$h{a}$h{b}\n";
