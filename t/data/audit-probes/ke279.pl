my @a = ('ab', 'cd'); my $r = \$a[0]; @a = ('x', 'y'); $$r .= 'z'; print "@a $$r\n";
