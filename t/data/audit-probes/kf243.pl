my @a = ('ab'); my $c = 1; for my $e (($c ? @a : ()), 'ef') { $e =~ s/./X/ unless $e eq 'ef' } print "[@a]\n";
