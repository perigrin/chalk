sub w { wantarray ? 'L' : defined(wantarray) ? 'S' : 'V' } my @o; for my $i (1, 2) { push @o, w(); my $s = w(); push @o, $s } print "@o\n";
