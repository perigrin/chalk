sub w { wantarray ? 'L' : 'S' } my @o = map { w() } 1 .. 2; my $n = grep { w() eq 'S' } 1; print "@o $n\n";
