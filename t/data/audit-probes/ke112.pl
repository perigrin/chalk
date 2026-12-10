my @a = ('ab', 'cd'); for (@a) { my $c = tr/a-z//; print "$c:@a " } print "@a\n";
