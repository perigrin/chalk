my @a = ('aab', 'cd'); for my $e (@a) { my $c = ($e =~ s/a/A/g); print "$c:@a " } print "@a\n";
