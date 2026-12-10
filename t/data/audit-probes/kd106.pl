sub f { wantarray ? 'L' : defined wantarray ? 'S' : 'V' } my @x = (f())[0]; my ($y) = f(); my $z = f(); print "@x $y $z\n";
