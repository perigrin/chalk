my @a = ('p', 'q'); my @o = map { open my $h, '>', \$_ or die; print $h "m"; close $h; $_ } @a; print "[@o][@a]\n";
