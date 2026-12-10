my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { $e =~ s/./X/; print "$h{a}$h{b} " } print "\n";
