my @a = ('x'); sub w { my $r = \@_; $r->[0] = 'y' } w(@a); print "@a\n";
