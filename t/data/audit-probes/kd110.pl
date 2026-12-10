sub f { wantarray ? 'L' : 'S' } my @o; for (1) { push @o, f() } if (my $t = f()) { push @o, $t } print "@o\n";
