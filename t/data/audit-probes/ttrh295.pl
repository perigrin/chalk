my $x = "0x10"; sub f { join ",", map { $_ // "u" } @_ } print f($x--, $x--), "\n";
