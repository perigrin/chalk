sub f { return ('ab', 'cd') } for my $e (f()) { $e =~ tr/a-z/A-Z/; print "$e " } print "\n";
