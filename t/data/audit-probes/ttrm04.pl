my @a = sort { lc($a) cmp lc($b) or $a cmp $b } qw(b A a B c C); print "@a\n";
