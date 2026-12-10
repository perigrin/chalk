sub w { return wantarray ? (1, 2) : 'S' } my %h = (k => w()); my $x = w(); print "$h{k} $x\n";
