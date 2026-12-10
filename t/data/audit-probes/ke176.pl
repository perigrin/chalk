sub f { return ('ab', 'cd') } for my $e (f()) { my $c = $e =~ s/./X/; print "$c$e " } print "\n";
