my @a = ('ab', 'cd'); my $r = \$a[1]; for (@a) { $_ .= 'z'; print "$$r " } print "\n";
