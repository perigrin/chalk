our $g; my @a = ('xa', 'xb'); for $g (@a) { my $n = () = ($g =~ s/x/y/); print "[$n]" } print "[@a]\n";
