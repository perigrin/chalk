my @a = ('ab', 'cd'); for my $e (@a) { if ($e =~ s/a/A/) { print "y:@a " } else { print "n:@a " } } print "@a\n";
