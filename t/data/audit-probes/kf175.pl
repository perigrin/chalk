my @a = ('ab', 'cd'); for my $e ('ef', @a) { $e =~ s/./X/ unless $e eq 'ef'; print "[$e]" } print "[@a]\n";
