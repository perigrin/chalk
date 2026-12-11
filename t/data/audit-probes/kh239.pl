my $s = "\x{e9}"; print length($s); utf8::encode($s); print length($s), "\n";
