my @a = ('ab', 'cd'); for my $e (@a) { my $c = ($e =~ tr/a-z//); print "$c:@a " } print "@a\n";
