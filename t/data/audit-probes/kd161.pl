my @a = (1, 2); my $r = \$a[0]; sub f { local $a[0] = 'L'; print "$a[0] $$r\n" } f(); print "$a[0] $$r\n";
