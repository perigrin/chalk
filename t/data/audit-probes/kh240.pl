my @a = ("\x{e9}", "\x{e8}"); for my $e (@a) { utf8::encode($e) } print join(",", map { length } @a), "\n";
