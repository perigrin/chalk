sub w { wantarray ? "l" : "s" } my $r = w() ? w() : w(); my @l = (w() || 0); my $a = [w() && w()]; print "$r@l$$a[0]\n";
