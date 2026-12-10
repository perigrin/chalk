my @a = ('aab', 'cd'); for (@a) { my $c = s/a/A/g; print "$c:@a " } print "@a\n";
