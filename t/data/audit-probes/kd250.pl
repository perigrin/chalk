my @a = ('ab', 'cd'); my @o = map { (my $t = $_) =~ tr/a-z/A-Z/; $t } @a; print "@o @a\n";
