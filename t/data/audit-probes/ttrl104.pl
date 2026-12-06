sub w { wantarray ? "l" : "s" } my %h = (k => w()); my ($p) = w(); my $q = (w())[0]; if (w() eq "s") { print "c:" } print "$h{k}$p$q\n";
