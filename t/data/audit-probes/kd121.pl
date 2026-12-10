sub g { return } my $x = g(); my @y = g(); print defined $x ? 'd' : 'u', scalar(@y), "\n";
