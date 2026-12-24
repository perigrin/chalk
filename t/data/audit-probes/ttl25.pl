package main; use builtin qw(blessed reftype); my $o = bless {}, "Foo"; print blessed($o), reftype($o), blessed({}) // "u", blessed("Foo") // "u", reftype([]), "\n";
