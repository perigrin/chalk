my @a = ('ab'); sub f { return @a } for my $e (f()) { $e =~ s/a/A/; print "$e $a[0]\n" }
