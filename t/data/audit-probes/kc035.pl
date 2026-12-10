my @a = ('ab', 'cd'); chop(@a); my $r = \$a[0]; chop $$r; print "@a|\n";
