my @a = ('p', 'q'); for my $e (@a) { open my $o, '>', \$e or die; print $o "z"; close $o; print "[$e]" } print "[@a]\n";
