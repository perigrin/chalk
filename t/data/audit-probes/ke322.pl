sub f { return ('ab') } for my $e (f(), f()) { $e =~ s/a/A/; print "$e " } print "\n";
