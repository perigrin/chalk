my @a = ('ab', 'cd'); my $n = grep { $_ ne 'ef' && s/./X/ } @a, 'ef'; print "[$n][@a]\n";
