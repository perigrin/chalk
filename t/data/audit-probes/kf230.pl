my @a = ('ab', 'cd'); my $r = [@a]; $_ .= '!' for @$r; print "[@a][@$r]\n";
