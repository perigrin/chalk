sub w { wantarray ? "l" : "s" } my $x = w() x 2; my @y = (w()) x 2; print "$x @y\n";
