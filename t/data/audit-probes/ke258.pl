sub f { return ('ab', 'cd') } for my $e (f()) { $e =~ s/./X/; } for my $e (f()) { print $e } print "\n";
