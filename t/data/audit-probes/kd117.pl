sub g { split /,/, 'a,b,c' } sub h { unpack 'A1 A1', 'ab' } my $x = g(); my $y = h(); print "$x $y\n";
