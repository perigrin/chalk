my @a = ('a', 'b'); sub f { @a } $_ .= 'z' for f(); print "@a\n";
