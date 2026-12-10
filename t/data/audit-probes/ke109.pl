my @a = ('ab', 'cd'); my @o = map { my $c = tr/a-z/A-Z/; "$c@a" } @a; print "@o|@a\n";
