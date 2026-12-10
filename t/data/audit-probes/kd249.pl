my @a = ('ab', 'cd'); my @o = map { (my $t = $_) .= 'z'; $t } @a; print "@o @a\n";
