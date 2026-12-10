my @a = ('ab', 'cd'); my @o = grep { s/a/A/; $a[0] eq 'Ab' } @a; print "@o|@a\n";
