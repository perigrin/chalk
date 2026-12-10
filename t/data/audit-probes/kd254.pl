my @a = ('ab', 'cd'); my @o = grep { (my $t = $_) =~ s/a/A/ } @a; print "@o @a\n";
