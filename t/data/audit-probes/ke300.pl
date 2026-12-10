my @a = ('ab', 'cd'); for my $e (@a) { $e =~ s/./X/; print sprintf('%s-%s', @a), ' ' } print "\n";
