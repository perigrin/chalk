my @a = ('p', 'q'); for my $e (@a) { open my $o, '>>', \$e or die; print $o "!"; close $o } print "[@a]\n";
