my @a = ('hello', 'world'); my $r = \$a[1]; substr($a[1], 0, 1, 'W'); substr($$r, 1, 1) =~ s/o/0/; print "@a\n";
